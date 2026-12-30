shader_type spatial;
render_mode cull_disabled;

// 100% Android GLES3-safe two-sided foliage shader for baked CosmoTreeGen canopies.
// Preserves CosmoTreeGen's baked canopy normals & COLOR.r inner AO, plus drifting cloud shadows & gusting wind.
// Includes warp-coherent `low_quality` fast path to cut overdraw/ALU cost on Mali-G57 & mobile GPUs.
uniform bool low_quality = false;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.45;
uniform vec3 backlight : source_color = vec3(0.34, 0.40, 0.18);
uniform float ao_light_affect : hint_range(0.0, 1.0) = 0.38;

uniform vec3 wind_direction = vec3(1.0, 0.0, 0.35);
uniform float wind_strength : hint_range(0.0, 1.0, 0.01) = 0.16;
uniform float wind_speed : hint_range(0.0, 10.0, 0.01) = 1.35;
uniform float wind_phase_scale : hint_range(0.0, 10.0, 0.01) = 1.85;

uniform sampler2D cloud_shadow_tex : filter_linear_mipmap, repeat_enable;
uniform float cloud_shadow_strength : hint_range(0.0, 0.75) = 0.38;
uniform float cloud_shadow_scale : hint_range(0.002, 0.05) = 0.011;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;

varying vec3 v_world_pos;

float wind_wave(float t, float phase) {
	return 0.52 * sin(t + phase) + 0.30 * sin(2.0 * t + 1.3 * phase) + 0.18 * sin(4.6 * t + 1.5 * phase);
}

void vertex() {
	vec3 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (low_quality) {
		float phase = (world_position.x + world_position.z) * 0.45;
		float sway = (1.0 - UV.y * 0.65) * wind_strength * 0.65 * sin(TIME * wind_speed + phase);
		VERTEX.x += sway;
		v_world_pos = world_position;
	} else {
		float macro_gust = 0.65 + 0.45 * sin(TIME * 0.55 + world_position.x * 0.07 + world_position.z * 0.05);
		float phase = dot(world_position, vec3(0.85, 0.65, 1.15)) * wind_phase_scale;
		float height_flex = clamp(VERTEX.y * 0.10, 0.15, 1.45);
		float sway = (1.0 - UV.y * 0.65) * wind_strength * macro_gust * height_flex * wind_wave(TIME * wind_speed, phase);
		vec3 wdir = wind_direction * mat3(MODEL_MATRIX);
		float wlen = length(wdir);
		if (wlen > 0.0001) {
			VERTEX += (wdir / wlen) * sway;
		}
		v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALPHA = albedo.a * tex.a;
	ALPHA_SCISSOR_THRESHOLD = low_quality ? max(alpha_scissor_threshold, 0.55) : alpha_scissor_threshold;

	float cloud_shade = 1.0;
	if (!low_quality && cloud_shadow_strength > 0.001) {
		vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
		float cloud_sample = texture(cloud_shadow_tex, cloud_uv).r;
		cloud_shade = 1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength;
	}

	float tint_var = 0.84 + 0.18 * sin(v_world_pos.x * 0.12 + v_world_pos.z * 0.15);

	vec3 leaf_raw = albedo.rgb * tex.rgb * tint_var * cloud_shade;
	float leaf_lum = dot(leaf_raw, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(leaf_lum), leaf_raw, 0.76) * 0.82;
	// Godot 4 cull_disabled sudah membalik NORMAL otomatis untuk sisi belakang; jangan dibalik ganda (bikin daun hitam di Vulkan)
	NORMAL = normalize(NORMAL);
	AO = mix(0.22, 1.0, COLOR.r);
	AO_LIGHT_AFFECT = ao_light_affect;
	if (!low_quality) {
		BACKLIGHT = backlight * cloud_shade;
	}
	ROUGHNESS = 0.78;
	SPECULAR = 0.24;
}
