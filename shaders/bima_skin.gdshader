shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float is_head : hint_range(0.0, 1.0) = 0.0;
uniform float rain_wetness : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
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

void fragment() {
	vec3 raw = texture(albedo_tex, UV).rgb;
	float luma = dot(raw, vec3(0.299, 0.587, 0.114));

	// Deteksi rambut / alis gelap pada Head_map agar tetap hitam matte alami
	float is_hair = is_head * (1.0 - smoothstep(0.07, 0.21, luma));

	// Kurva melanin linear (sawo matang natural orang Indonesia, bukan pucat & bukan oranye mainan)
	vec3 melanin = pow(max(raw, vec3(0.001)), vec3(1.18, 1.32, 1.52));
	vec3 tan_skin = melanin * vec3(0.76, 0.66, 0.56);
	vec3 grounded_hair = raw * vec3(0.68, 0.68, 0.70);

	// Micro-grain pori kulit (2 frekuensi) untuk memecah pantulan licin plastik
	float pore1 = vnoise(UV * 240.0);
	float pore2 = vnoise(UV * 520.0);
	float pore = pore1 * 0.62 + pore2 * 0.38;

	// Variasi tipis tekstur kulit alami + sedikit gelap saat basah hujan
	vec3 skin_col = tan_skin * (0.95 + pore1 * 0.08);
	float wet_darken = mix(1.0, 0.88, rain_wetness);
	ALBEDO = mix(skin_col, grounded_hair, is_hair) * wet_darken;

	// Perturbasi normal halus dari micro-pore / helaian rambut
	float gx = vnoise(UV * 240.0 + vec2(0.015, 0.0)) - pore1;
	float gy = vnoise(UV * 240.0 + vec2(0.0, 0.015)) - pore1;
	float bump_str = mix(0.24, 0.38, is_hair);
	NORMAL_MAP = normalize(vec3(-gx * bump_str, -gy * bump_str, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(0.34, 0.50, is_hair);

	// Roughness matte kulit alami (0.78-0.86) & rambut matte (0.92); sedikit basah hanya saat hujan
	float skin_r = clamp(0.80 + (pore - 0.5) * 0.09 - rain_wetness * 0.22, 0.52, 0.92);
	float hair_r = clamp(0.92 - rain_wetness * 0.16, 0.68, 0.96);
	ROUGHNESS = mix(skin_r, hair_r, is_hair);
	METALLIC = 0.0;
	SPECULAR = mix(mix(0.14, 0.28, rain_wetness), mix(0.05, 0.14, rain_wetness), is_hair);
	// Backlight hangat super halus agar tidak memutihkan bayangan wajah
	BACKLIGHT = vec3(0.05, 0.018, 0.010) * (1.0 - is_hair);
}
