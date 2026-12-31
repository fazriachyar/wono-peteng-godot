shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 shallow_color : source_color = vec4(0.16, 0.24, 0.20, 1.0);
uniform vec4 deep_color : source_color = vec4(0.08, 0.14, 0.13, 1.0);
uniform vec4 foam_color : source_color = vec4(0.74, 0.80, 0.78, 1.0);
uniform float flow_speed = 1.65;
uniform float river_center_z = -8.0;
uniform float river_half_width = 6.2;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Riak arus sungai mengalir dari kiri (+X) ke kanan (-X) saat menghadap selatan (+Z)
	float w1 = sin(wp.x * 1.15 + TIME * flow_speed * 2.4 + wp.z * 0.45) * 0.035;
	float w2 = cos(wp.x * 2.30 + TIME * flow_speed * 3.5 - wp.z * 0.90) * 0.018;
	VERTEX.y += w1 + w2;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Aliran arus nyata: +TIME pada koordinat X menggeser gelombang ke arah -X (kiri -> kanan)
	float t1 = TIME * flow_speed;
	float t2 = TIME * (flow_speed * 1.48);

	vec2 uv1 = vec2(v_world_pos.x * 0.11 + t1 * 0.18, v_world_pos.z * 0.19 + sin(v_world_pos.x * 0.15 + t1 * 0.3) * 0.03);
	vec2 uv2 = vec2(v_world_pos.x * 0.21 + t2 * 0.26, v_world_pos.z * 0.34 - cos(v_world_pos.x * 0.22 + t1 * 0.4) * 0.025);

	vec3 col1 = texture(water_tex, uv1).rgb;
	vec3 col2 = texture(water_tex, uv2).rgb;
	vec3 n1 = texture(normal_tex, uv1 * 1.35).rgb;
	vec3 n2 = texture(normal_tex, uv2 * 1.65).rgb;

	float dist_bank = clamp(abs(v_world_pos.z - river_center_z) / max(river_half_width, 1.0), 0.0, 1.0);
	vec3 base_tint = mix(deep_color.rgb, shallow_color.rgb, smoothstep(0.25, 0.95, dist_bank));
	vec3 water_col = base_tint * mix(vec3(0.75), (col1 * 0.6 + col2 * 0.4) * 1.45, 0.62);

	// Garis buih arus memanjang searah aliran sungai + buih tepi bebatuan
	float streak_n = vnoise(vec2(v_world_pos.x * 0.35 + t1 * 0.72, v_world_pos.z * 2.15));
	float streak_fine = vnoise(vec2(v_world_pos.x * 0.85 + t2 * 1.15, v_world_pos.z * 4.20));
	float current_foam = smoothstep(0.68, 0.88, streak_n * 0.65 + streak_fine * 0.35) * (1.0 - dist_bank * 0.35) * 0.52;
	float bank_foam = smoothstep(0.62, 0.95, dist_bank) * smoothstep(0.38, 0.76, streak_fine) * 0.65;
	float foam = clamp(current_foam + bank_foam, 0.0, 0.82);

	ALBEDO = mix(water_col, foam_color.rgb, foam);
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = mix(0.62, 0.25, foam);
	// Anti-silau cermin Vulkan: permukaan air basah alami tanpa pantulan putih menyilaukan
	ROUGHNESS = mix(0.32, 0.64, foam);
	METALLIC = 0.0;
	SPECULAR = mix(0.22, 0.08, foam);
	ALPHA = clamp(0.86 + foam * 0.12 - smoothstep(0.88, 1.0, dist_bank) * 0.15, 0.70, 0.96);
}
