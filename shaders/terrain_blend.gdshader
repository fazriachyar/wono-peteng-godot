shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Immersive GLES3-friendly terrain shader:
// - Dual-scale 37-degree rotated anti-tiling sampling (zero visible grid repetition)
// - Slope-based mossy volcanic rock blending on steep hills & cliffs
// - Micro-detail normal mapping for pine needles, moss, pebbles, and rock
// - Real-time drifting cloud shadows synchronized with realistic_sky.gdshader
// - Warp-coherent `low_quality` fast path (3 fetches vs 10 fetches) for Mali-G57 / low-end Android GLES3
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D trail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D trail_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D cloud_shadow_tex : filter_linear_mipmap, repeat_enable;

uniform bool low_quality = false;
uniform float detail_scale : hint_range(0.05, 1.0) = 0.25;
uniform float macro_scale : hint_range(0.02, 0.5) = 0.075;
uniform float roughness_base : hint_range(0.5, 1.0) = 0.92;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.25;
uniform float cloud_shadow_strength : hint_range(0.0, 0.75) = 0.42;
uniform float cloud_shadow_scale : hint_range(0.002, 0.05) = 0.011;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;
uniform float rain_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float macro_blend_weight(vec2 world_xz) {
	float w = 0.5 + 0.5 * sin(world_xz.x * macro_scale * 3.1 + sin(world_xz.y * macro_scale * 2.7))
		* cos(world_xz.y * macro_scale * 2.3 - world_xz.x * macro_scale * 1.4);
	return smoothstep(0.20, 0.80, w);
}

vec3 sample_non_repeating(sampler2D tex, vec2 world_xz, float w) {
	vec2 uv_a = world_xz * detail_scale;
	mat2 rot = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	vec2 uv_b = (rot * world_xz) * (detail_scale * 0.53) + vec2(3.7, 7.1);
	return mix(texture(tex, uv_a).rgb, texture(tex, uv_b).rgb, w);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// COLOR channels: R = trail, G = damp moss, B = road shoulder, A = open-sky factor (darker under canopy)
	float trail_w = clamp(COLOR.r, 0.0, 1.0);
	float moss_w = clamp(COLOR.g, 0.0, 1.0);
	float road_w = clamp(COLOR.b, 0.0, 1.0);
	float canopy_open = clamp(COLOR.a, 0.35, 1.0);

	// Steep slope -> automatic mossy volcanic rock outcrop
	float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
	float rock_w = smoothstep(0.16, 0.42, slope) * (1.0 - road_w) * (1.0 - trail_w * 0.88);

	vec2 base_uv = v_world_pos.xz * detail_scale;
	vec3 forest_col;
	vec3 trail_col;
	vec3 rock_col;

	if (low_quality) {
		// Fast path Android GLES3 LOW: weight-gated fetches (1-3 fetches total, zero normal/cloud fetch)
		forest_col = texture(forest_tex, base_uv).rgb;
		trail_col = (trail_w > 0.005) ? texture(trail_tex, base_uv).rgb : forest_col;
		rock_col = (rock_w > 0.005) ? texture(rock_tex, base_uv * 0.85).rgb : forest_col;
	} else {
		float w = macro_blend_weight(v_world_pos.xz);
		forest_col = sample_non_repeating(forest_tex, v_world_pos.xz, w);
		trail_col = (trail_w > 0.005) ? sample_non_repeating(trail_tex, v_world_pos.xz, w) : forest_col;
		rock_col = (rock_w > 0.005) ? sample_non_repeating(rock_tex, v_world_pos.xz * 0.85, w) : forest_col;
	}

	// Harmonized forest floor palette: soft olive-moss carpet under grass so gaps blend seamlessly
	float macro_wave = 0.5 + 0.5 * sin(v_world_pos.x * 0.085 + cos(v_world_pos.z * 0.07)) * cos(v_world_pos.z * 0.105);
	vec3 moss_tint = vec3(0.56, 0.74, 0.44);
	vec3 litter_tint = vec3(0.76, 0.74, 0.56);
	float moss_mix = clamp(moss_w * 0.65 + macro_wave * 0.28 + 0.18, 0.0, 1.0);
	forest_col *= mix(litter_tint, moss_tint, moss_mix);
	// Subtle olive-grass undercoat outside dirt trails so grass roots melt into the ground
	float grass_bed = (1.0 - trail_w) * (1.0 - road_w) * (1.0 - rock_w);
	vec3 soft_turf = vec3(0.11, 0.155, 0.068) * (0.85 + 0.30 * macro_wave);
	forest_col = mix(forest_col, soft_turf, grass_bed * mix(0.28, 0.50, moss_mix));
	forest_col *= mix(0.54, 1.02, canopy_open);

	// Blend forest floor -> dirt trail -> steep rocky slopes -> asphalt shoulder
	vec3 albedo = mix(forest_col * 0.80, trail_col * 0.70, trail_w);
	albedo = mix(albedo, rock_col * 0.74, rock_w);
	albedo = mix(albedo, vec3(0.13, 0.14, 0.15), road_w * 0.86);

	if (!low_quality) {
		// Real-time drifting cloud shadows (skipped on LOW or when disabled)
		if (cloud_shadow_strength > 0.001) {
			vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
			float cloud_sample = texture(cloud_shadow_tex, cloud_uv).r;
			float cloud_shade = 1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength;
			albedo *= cloud_shade;
		}

		// Blended tangent-space normal map (weight-gated: skip unused trail/rock normal fetches)
		vec3 n_blend = texture(forest_normal, base_uv).rgb;
		if (trail_w > 0.005) {
			n_blend = mix(n_blend, texture(trail_normal, base_uv).rgb, trail_w);
		}
		if (rock_w > 0.005) {
			n_blend = mix(n_blend, texture(rock_normal, base_uv * 0.85).rgb, rock_w);
		}
		NORMAL_MAP = n_blend;
		float damp_n = clamp(moss_w * 0.55 + trail_w * 0.35 + (1.0 - canopy_open) * 0.45 + macro_wave * 0.20, 0.0, 1.0);
		float puddle_n = smoothstep(0.42, 0.86, damp_n) * (1.0 - rock_w * 0.80) * rain_wetness;
		NORMAL_MAP_DEPTH = normal_strength * (1.0 - puddle_n * 0.35);
	}

	float damp_patch = clamp(moss_w * 0.55 + trail_w * 0.35 + (1.0 - canopy_open) * 0.45 + macro_wave * 0.20, 0.0, 1.0);
	float puddle_mask = smoothstep(0.68, 0.94, damp_patch) * (1.0 - rock_w * 0.85) * rain_wetness;
	float macro_tone = mix(0.95, 1.04, macro_wave);
	float wet_darken = mix(1.0, 0.86, rain_wetness * (0.55 + 0.45 * damp_patch));
	float dry_rough = mix(roughness_base, 0.74, damp_patch * 0.65);
	float dry_spec = mix(0.12, 0.22, damp_patch);
	ALBEDO = albedo * macro_tone * mix(1.0, 0.93, damp_patch * 0.30) * wet_darken;
	ROUGHNESS = mix(dry_rough, mix(0.64, 0.42, puddle_mask), rain_wetness);
	SPECULAR = mix(dry_spec, mix(0.32, 0.44, puddle_mask), rain_wetness);
	AO = clamp(mix(0.52, 1.0, canopy_open) * (0.90 + 0.10 * macro_wave) * (1.0 - rock_w * 0.12), 0.46, 1.0);
	AO_LIGHT_AFFECT = 0.40;
}
