shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled;

// GLES3-safe foliage shader with true RGBA alpha cutout & per-instance color tinting
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(0.88, 0.94, 0.85, 1.0);
uniform float wind_strength : hint_range(0.0, 0.6) = 0.14;
uniform float wind_speed : hint_range(0.1, 5.0) = 1.45;
uniform float wind_turbulence : hint_range(0.05, 1.0) = 0.28;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.88;

void vertex() {
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float sway_weight = clamp((VERTEX.y - 1.8) * 0.11, 0.08, 1.0);
	float phase = TIME * wind_speed + world_origin.x * wind_turbulence + world_origin.z * wind_turbulence * 0.7;
	float gust = sin(phase) * 0.7 + sin(phase * 2.13 + world_origin.z * 0.4 + VERTEX.x * 0.6) * 0.3;
	VERTEX.x += gust * wind_strength * sway_weight;
	VERTEX.z += cos(phase * 0.85 + VERTEX.z * 0.5) * wind_strength * 0.48 * sway_weight;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALBEDO = tex.rgb * tint_color.rgb * COLOR.rgb;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.48;
	ROUGHNESS = roughness_value;
	SPECULAR = 0.06;
}
