shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec4 rain_color : source_color = vec4(0.74, 0.84, 0.96, 0.42);
uniform float lightning_boost : hint_range(0.0, 2.0) = 0.0;
uniform float wind_slant : hint_range(-0.35, 0.35) = 0.08;

void vertex() {
	// Billboard Y-axis menghadap kamera + sedikit miring mengikuti arah angin hujan
	vec3 cam_right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 up_dir = normalize(vec3(wind_slant, 1.0, 0.0));
	vec3 forward = normalize(cross(cam_right, up_dir));
	cam_right = normalize(cross(up_dir, forward));

	// Ekstrak skala partikel dari MODEL_MATRIX agar scale_min/max tetap bekerja
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	vec3 world_pos = MODEL_MATRIX[3].xyz + cam_right * (VERTEX.x * sx) + up_dir * (VERTEX.y * sy);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world_pos, 1.0);
}

void fragment() {
	// Taper horizontal halus (inti tipis terang, tepi anti-jagged)
	float hx = 1.0 - abs(UV.x * 2.0 - 1.0);
	float core_x = smoothstep(0.0, 0.85, hx);

	// Taper vertikal realistis: ekor atas memudar panjang, ujung bawah lebih tegas mengilap
	float v_tail = smoothstep(0.0, 0.68, UV.y);
	float v_tip = smoothstep(1.0, 0.82, UV.y);
	float streak = core_x * core_x * v_tail * v_tip;

	// Kilau tipis di ujung bawah tetesan + respons kilatan petir
	float tip_glint = smoothstep(0.55, 0.92, UV.y) * core_x;
	vec3 col = rain_color.rgb * (1.0 + tip_glint * 0.35 + lightning_boost * 0.85);
	float alpha = streak * rain_color.a * (1.0 + lightning_boost * 0.45);
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.82);
}
