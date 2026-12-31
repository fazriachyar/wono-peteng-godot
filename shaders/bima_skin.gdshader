shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float is_head : hint_range(0.0, 1.0) = 0.0;
uniform float rain_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_local_pos;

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

void vertex() {
	v_local_pos = VERTEX;
}

void fragment() {
	vec3 raw = texture(albedo_tex, UV).rgb;
	float luma = dot(raw, vec3(0.299, 0.587, 0.114));

	// Deteksi rambut / alis gelap pada Head_map agar matte alami (tidak seperti helm plastik)
	float is_hair = is_head * (1.0 - smoothstep(0.07, 0.21, luma));

	// Redam saturasi oranye-cerah bawaan model agar kulit menyatu dengan atmosfer horor hutan realistis
	vec3 desat = mix(raw, vec3(luma), 0.16);
	vec3 grounded_skin = desat * vec3(0.85, 0.82, 0.79);
	vec3 grounded_hair = raw * vec3(0.72, 0.72, 0.74);

	// Micro-grain pori kulit (2 frekuensi) untuk memecah pantulan licin plastik di lengan & wajah
	float pore1 = vnoise(UV * 240.0);
	float pore2 = vnoise(UV * 520.0);
	float pore = pore1 * 0.62 + pore2 * 0.38;

	// Variasi tipis warna kulit alami (tidak rata seperti cat mainan)
	vec3 skin_col = grounded_skin * (0.96 + pore1 * 0.07);
	// Sedikit gelap saat basah kena hujan
	float wet_darken = mix(1.0, 0.88, rain_wetness);
	ALBEDO = mix(skin_col, grounded_hair, is_hair) * wet_darken;

	// Perturbasi normal halus dari micro-pore / helaian rambut tanpa butuh tekstur tambahan
	float gx = vnoise(UV * 240.0 + vec2(0.015, 0.0)) - pore1;
	float gy = vnoise(UV * 240.0 + vec2(0.0, 0.015)) - pore1;
	float bump_str = mix(0.22, 0.38, is_hair);
	NORMAL_MAP = normalize(vec3(-gx * bump_str, -gy * bump_str, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(0.32, 0.50, is_hair);

	// Roughness tinggi matte untuk kulit (0.78-0.86) & rambut (0.92); sedikit lebih basah hanya saat hujan
	float skin_r = clamp(0.81 + (pore - 0.5) * 0.09 - rain_wetness * 0.22, 0.52, 0.92);
	float hair_r = clamp(0.92 - rain_wetness * 0.16, 0.68, 0.96);
	ROUGHNESS = mix(skin_r, hair_r, is_hair);
	METALLIC = 0.0;
	SPECULAR = mix(mix(0.14, 0.28, rain_wetness), mix(0.05, 0.14, rain_wetness), is_hair);
}

void light() {
	// Soft warm subsurface wrap di batas bayangan kulit agar bayangan lengan/wajah terasa berdaging, bukan plastik abu-abu
	float ndotl = dot(NORMAL, LIGHT);
	float wrap = 0.20 * (1.0 - is_head * (1.0 - smoothstep(0.07, 0.21, dot(ALBEDO, vec3(0.299, 0.587, 0.114)))));
	float diff_wrap = clamp((ndotl + wrap) / (1.0 + wrap), 0.0, 1.0);
	float diff_sharp = max(ndotl, 0.0);
	// Pita merah-hangat tipis tepat di terminator bayangan kulit (fake SSS super ringan mobile)
	float sss_band = clamp(diff_wrap - diff_sharp, 0.0, 1.0);
	vec3 sss_tint = vec3(1.0, 0.42, 0.28) * sss_band * 0.42;

	DIFFUSE_LIGHT += (ALBEDO * diff_sharp + ALBEDO * sss_tint) * LIGHT_COLOR * ATTENUATION;

	// Specular lembut teredam roughness (hilangkan kilap bulat mainan)
	vec3 half_v = normalize(LIGHT + VIEW);
	float ndoth = max(dot(NORMAL, half_v), 0.0);
	float spec_pow = mix(10.0, 42.0, 1.0 - ROUGHNESS);
	float spec = pow(ndoth, spec_pow) * SPECULAR * (1.0 - ROUGHNESS * 0.65) * diff_sharp;
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * spec * 0.45;
}
