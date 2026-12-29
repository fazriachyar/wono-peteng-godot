shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

// Ultra-light PBR-calibrated alpha-tested foliage card shader for mode HEMAT (low-end Android).
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint_color : source_color = vec4(0.28, 0.36, 0.22, 1.0);
uniform vec4 dry_tint_color : source_color = vec4(0.38, 0.35, 0.20, 1.0);
uniform float alpha_scissor_threshold : hint_range(0.1, 0.9) = 0.42;
uniform float mip_bias : hint_range(-0.5, 2.5) = 0.35;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.10;
uniform float wind_speed : hint_range(0.1, 4.0) = 1.85;

uniform vec3 player_pos = vec3(0.0, 0.0, 0.0);
uniform float fade_start : hint_range(4.0, 160.0) = 8.0;
uniform float fade_end : hint_range(8.0, 180.0) = 12.0;

varying vec3 v_tint;
varying float v_dist_mip;

void vertex() {
	float h = clamp(1.0 - UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;

	float dist_to_player = length(world_origin.xz - player_pos.xz);
	v_dist_mip = smoothstep(4.5, 12.0, dist_to_player) * 0.75;
	float dist_scale = 1.0 - smoothstep(fade_start, fade_end, dist_to_player);
	VERTEX *= max(dist_scale, 0.001);

	float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
	VERTEX.x += sin(phase) * wind_strength * 0.65 * (h * h);

	float dry_mix = 0.5 + 0.5 * sin(world_origin.x * 0.15 + world_origin.z * 0.12);
	v_tint = mix(tint_color.rgb, dry_tint_color.rgb, dry_mix * 0.36) * COLOR.rgb * mix(0.36, 1.0, h);
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV, mip_bias + v_dist_mip);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
	vec3 raw_col = tex.rgb * v_tint;
	float lum = dot(raw_col, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(lum), raw_col, 0.86);
}
