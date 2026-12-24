shader_type spatial;
render_mode cull_disabled;

// Soft photorealistic alpha-tested foliage card shader for Android GLES3.
// - Positive mipmap bias (mip_bias) softens 1px grass tips to eliminate grainy/sandy aliasing without TAA.
// - Calibrated dark muted-olive albedo + desaturation keeps night scenes genuinely dark & horror-realistic.
// - Strong upward terrain-normal blending hides crossed-card seams for a soft meadow look.
uniform bool low_quality = false;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint_color : source_color = vec4(0.46, 0.50, 0.39, 1.0);
uniform vec4 dry_tint_color : source_color = vec4(0.56, 0.52, 0.36, 1.0);
uniform float alpha_scissor_threshold : hint_range(0.1, 0.9) = 0.44;
uniform float mip_bias : hint_range(0.0, 2.5) = 1.15;
uniform float saturation : hint_range(0.2, 1.2) = 0.68;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.10;
uniform float wind_speed : hint_range(0.1, 4.0) = 1.85;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.94;
uniform float backlight_strength : hint_range(0.0, 0.6) = 0.07;

uniform vec3 player_pos = vec3(0.0, 0.0, 0.0);
uniform float fade_start : hint_range(4.0, 60.0) = 14.0;
uniform float fade_end : hint_range(8.0, 70.0) = 16.5;

uniform sampler2D cloud_shadow_tex : filter_linear_mipmap, repeat_enable;
uniform float cloud_shadow_strength : hint_range(0.0, 0.75) = 0.42;
uniform float cloud_shadow_scale : hint_range(0.002, 0.05) = 0.011;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;

varying float v_height;
varying vec3 v_world_pos;
varying float v_dry_mix;

void vertex() {
	// Texture UV.y = 1.0 at bottom (roots), 0.0 at top (tips)
	v_height = clamp(1.0 - UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;

	float dist_to_player = length(world_origin.xz - player_pos.xz);
	float dist_scale = 1.0 - smoothstep(fade_start, fade_end, dist_to_player);
	VERTEX *= max(dist_scale, 0.001);

	float bend = v_height * v_height;
	if (low_quality) {
		float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
		VERTEX.x += sin(phase) * wind_strength * 0.70 * bend;
		v_world_pos = world_origin;
	} else {
		float gust = 0.55 + 0.45 * sin(TIME * 0.62 + world_origin.x * 0.08 + world_origin.z * 0.06);
		float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
		float wave = sin(phase) * 0.68 + sin(phase * 1.85 + world_origin.x * 0.52) * 0.32;
		VERTEX.x += wave * wind_strength * gust * bend;
		VERTEX.z += cos(phase * 0.85) * wind_strength * 0.46 * gust * bend;
		VERTEX.y -= abs(wave) * wind_strength * 0.14 * bend;
		v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}

	v_dry_mix = 0.5 + 0.5 * sin(world_origin.x * 0.15 + cos(world_origin.z * 0.12));
}

void fragment() {
	// Positive mipmap bias softens razor-sharp 1px blades so alpha-scissor looks soft instead of sandy
	vec4 tex = texture(albedo_texture, UV, mip_bias);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = low_quality ? max(alpha_scissor_threshold, 0.50) : alpha_scissor_threshold;

	vec3 tint = mix(tint_color.rgb, dry_tint_color.rgb, v_dry_mix * 0.42);
	float root_ground = mix(0.50, 1.0, smoothstep(0.0, 0.48, v_height));
	vec3 raw_col = tex.rgb * tint * COLOR.rgb * root_ground;
	float lum = dot(raw_col, vec3(0.2126, 0.7152, 0.0722));
	vec3 base_col = mix(vec3(lum), raw_col, saturation);

	if (low_quality) {
		ALBEDO = base_col;
	} else {
		float cloud_shade = 1.0;
		if (cloud_shadow_strength > 0.001) {
			vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
			float cloud_sample = texture(cloud_shadow_tex, cloud_uv).r;
			cloud_shade = 1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength;
		}
		ALBEDO = base_col * cloud_shade;
		BACKLIGHT = base_col * backlight_strength * smoothstep(0.25, 1.0, v_height) * cloud_shade;
	}

	NORMAL = normalize(mix(vec3(0.0, 1.0, 0.0), FRONT_FACING ? NORMAL : -NORMAL, 0.22));
	AO = mix(0.42, 1.0, smoothstep(0.0, 0.55, v_height));
	AO_LIGHT_AFFECT = 0.58;
	ROUGHNESS = roughness_value;
	SPECULAR = 0.04;
}
