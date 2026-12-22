shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert, specular_disabled;

// Ultra-light Android GLES3 opaque grass/fern shader for mode HEMAT (Mali-G57 / low-end GPUs).
// Zero texture fetches, zero GGX specular, zero BACKLIGHT, zero cloud shadows.
uniform vec4 root_color : source_color = vec4(0.07, 0.12, 0.06, 1.0);
uniform vec4 tip_color : source_color = vec4(0.28, 0.44, 0.19, 1.0);
uniform vec4 dry_tip_color : source_color = vec4(0.42, 0.44, 0.21, 1.0);
uniform float wind_strength : hint_range(0.0, 0.5) = 0.14;
uniform float wind_speed : hint_range(0.1, 4.0) = 2.15;

uniform vec3 player_pos = vec3(0.0, 0.0, 0.0);
uniform float fade_start : hint_range(4.0, 60.0) = 4.5;
uniform float fade_end : hint_range(8.0, 70.0) = 8.5;

varying vec3 v_blade_col;

void vertex() {
	float h = clamp(UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;

	float dist_to_player = length(world_origin.xz - player_pos.xz);
	float dist_scale = 1.0 - smoothstep(fade_start, fade_end, dist_to_player);
	VERTEX *= max(dist_scale, 0.001);

	float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
	VERTEX.x += sin(phase) * wind_strength * 0.70 * (h * h);

	float dry_mix = 0.5 + 0.5 * sin(world_origin.x * 0.17 + world_origin.z * 0.13);
	vec3 chosen_tip = mix(tip_color.rgb, dry_tip_color.rgb, dry_mix * 0.35);
	v_blade_col = mix(root_color.rgb, chosen_tip, h) * COLOR.rgb;
}

void fragment() {
	ALBEDO = v_blade_col;
}
