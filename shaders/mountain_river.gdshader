shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 shallow_color : source_color = vec4(0.15, 0.23, 0.19, 1.0);
uniform vec4 deep_color : source_color = vec4(0.07, 0.13, 0.12, 1.0);
uniform vec4 foam_color : source_color = vec4(0.76, 0.82, 0.80, 1.0);
uniform float flow_speed = 2.45;
uniform float river_center_z = -8.0;
uniform float river_half_width = 6.4;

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
	// Riak arus sungai mengalir deras dari kiri (+X) ke kanan (-X) saat menghadap selatan (+Z)
	float w1 = sin(wp.x * 1.05 + TIME * flow_speed * 2.2 + wp.z * 0.45) * 0.04;
	float w2 = cos(wp.x * 2.10 + TIME * flow_speed * 3.1 - wp.z * 0.85) * 0.02;
	VERTEX.y += w1 + w2;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Aliran arus nyata kiri -> kanan (-X) dengan 2 lapis kecepatan
	float t1 = TIME * flow_speed;
	float t2 = TIME * (flow_speed * 1.52);

	vec2 uv1 = vec2(v_world_pos.x * 0.10 + t1 * 0.22, v_world_pos.z * 0.18 + sin(v_world_pos.x * 0.14 + t1 * 0.35) * 0.035);
	vec2 uv2 = vec2(v_world_pos.x * 0.20 + t2 * 0.31, v_world_pos.z * 0.32 - cos(v_world_pos.x * 0.20 + t1 * 0.45) * 0.028);

	vec3 col1 = texture(water_tex, uv1).rgb;
	vec3 col2 = texture(water_tex, uv2).rgb;
	vec3 n1 = texture(normal_tex, uv1 * 1.25).rgb;
	vec3 n2 = texture(normal_tex, uv2 * 1.55).rgb;

	float dist_bank = clamp(abs(v_world_pos.z - river_center_z) / max(river_half_width, 1.0), 0.0, 1.0);
	vec3 base_tint = mix(deep_color.rgb, shallow_color.rgb, smoothstep(0.25, 0.95, dist_bank));
	vec3 water_col = base_tint * mix(vec3(0.76), (col1 * 0.58 + col2 * 0.42) * 1.48, 0.65);

	// Pita buih arus memanjang yang tegas & mudah terbaca bergerak dari kiri ke kanan
	float ribbon1 = vnoise(vec2(v_world_pos.x * 0.26 + t1 * 0.85, v_world_pos.z * 2.45 + sin(v_world_pos.x * 0.3 + t1 * 0.4) * 0.35));
	float ribbon2 = vnoise(vec2(v_world_pos.x * 0.62 + t2 * 1.25, v_world_pos.z * 4.40));
	float current_foam = smoothstep(0.58, 0.82, ribbon1 * 0.62 + ribbon2 * 0.38) * (1.0 - dist_bank * 0.25) * 0.66;
	float bank_foam = smoothstep(0.60, 0.94, dist_bank) * smoothstep(0.32, 0.72, ribbon2) * 0.72;
	float foam = clamp(current_foam + bank_foam, 0.0, 0.86);

	ALBEDO = mix(water_col, foam_color.rgb, foam);
	NORMAL_MAP = normalize(mix(n1, n2, 0.5));
	NORMAL_MAP_DEPTH = mix(0.42, 0.18, foam);
	// Anti-silau Vulkan: hilangkan garis pantulan putih matahari agar warna air & arus tetap bersih
	ROUGHNESS = mix(0.56, 0.80, foam);
	METALLIC = 0.0;
	SPECULAR = mix(0.07, 0.02, foam);
	ALPHA = clamp(0.88 + foam * 0.10 - smoothstep(0.88, 1.0, dist_bank) * 0.14, 0.72, 0.97);
}
