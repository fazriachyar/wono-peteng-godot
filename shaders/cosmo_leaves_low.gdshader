shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

// Ultra-light Android GLES3 foliage shader for mode HEMAT (Mali-G57 / low-end GPUs).
// Strips GGX specular, BACKLIGHT, AO, cloud shadow fetch, and per-fragment trig to maximize fillrate.
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.56;
uniform float wind_strength : hint_range(0.0, 1.0, 0.01) = 0.14;
uniform float wind_speed : hint_range(0.0, 10.0, 0.01) = 1.35;

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = (1.0 - UV.y * 0.65) * wind_strength * 0.60 * sin(TIME * wind_speed + (world_pos.x + world_pos.z) * 0.45);
	VERTEX.x += sway;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALPHA = albedo.a * tex.a;
	ALPHA_SCISSOR_THRESHOLD = max(alpha_scissor_threshold, 0.56);
	ALBEDO = albedo.rgb * tex.rgb * mix(0.65, 1.0, COLOR.r);
}
