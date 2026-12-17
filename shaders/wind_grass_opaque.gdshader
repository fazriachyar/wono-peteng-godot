shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

// Ultra-lightweight opaque grass/fern shader for mobile Tile-Based GPUs (Mali/PowerVR/Adreno).
// Zero alpha discard -> preserves Early-Z rejection even with thousands of blades.
uniform vec4 root_color : source_color = vec4(0.09, 0.14, 0.08, 1.0);
uniform vec4 tip_color : source_color = vec4(0.24, 0.36, 0.18, 1.0);
uniform float wind_strength : hint_range(0.0, 0.4) = 0.09;
uniform float wind_speed : hint_range(0.1, 4.0) = 1.9;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.86;

varying float v_height;

void vertex() {
	v_height = clamp(UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float bend = v_height * v_height;
	float phase = TIME * wind_speed + world_origin.x * 0.35 + world_origin.z * 0.27;
	float wave = sin(phase) * 0.72 + sin(phase * 1.85 + world_origin.x * 0.6) * 0.28;
	VERTEX.x += wave * wind_strength * bend;
	VERTEX.z += cos(phase * 0.9) * wind_strength * 0.45 * bend;
}

void fragment() {
	vec3 grad = mix(root_color.rgb, tip_color.rgb, v_height);
	ALBEDO = grad * COLOR.rgb;
	ROUGHNESS = roughness_value;
	SPECULAR = 0.06;
}
