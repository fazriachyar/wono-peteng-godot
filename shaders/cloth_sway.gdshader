shader_type spatial;
render_mode cull_disabled, specular_disabled;

// Lightweight hanging cloth sway shader (e.g., Pos Sektor IV clothesline).
// Zero texture fetches; top edge (UV.y == 0.0) stays pinned to the wire while bottom billows in the wind.
uniform vec4 cloth_color : source_color = vec4(0.74, 0.72, 0.66, 1.0);
uniform float wind_strength : hint_range(0.0, 0.35) = 0.085;
uniform float wind_speed : hint_range(0.2, 5.0) = 1.65;

varying float v_fold;
varying float v_pin;

void vertex() {
	// UV.y = 0.0 at top wire, 1.0 at bottom hem
	v_pin = clamp(UV.y, 0.0, 1.0);
	float sway_mask = v_pin * v_pin;
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.65 + 0.35 * sin(TIME * 0.58 + world_pos.x * 0.25);
	float wave = sin(TIME * wind_speed + UV.x * 4.2 + v_pin * 2.4) * 0.65
		+ sin(TIME * wind_speed * 1.85 - UV.x * 2.8 + v_pin * 3.6) * 0.35;
	VERTEX.z += wave * wind_strength * gust * sway_mask;
	VERTEX.x += cos(TIME * wind_speed * 0.8 + v_pin * 2.0) * wind_strength * 0.28 * sway_mask;
	v_fold = wave;
}

void fragment() {
	// Subtle procedural cloth crease & damp bottom hem shading
	float crease = 0.94 + 0.06 * v_fold;
	float bottom_damp = mix(1.0, 0.82, smoothstep(0.62, 1.0, v_pin));
	ALBEDO = cloth_color.rgb * crease * bottom_damp;
	ROUGHNESS = 0.96;
	SPECULAR = 0.0;
}
