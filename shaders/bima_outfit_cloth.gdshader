shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D roughness_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float normal_scale : hint_range(0.0, 2.0) = 1.05;
uniform float wind_strength : hint_range(0.0, 2.0) = 0.60;
uniform float move_speed : hint_range(0.0, 1.5) = 0.0;
uniform float jolt_impulse : hint_range(0.0, 1.5) = 0.0;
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

	// 1) Tarik masuk seluruh vertex celana/saku/pinggang yang tersembunyi di bawah kaos (UV.y < 0.57, Y > 0.90)
	float is_pants_waist = step(UV.y, 0.57) * smoothstep(0.900, 0.928, VERTEX.y);
	if (is_pants_waist > 0.001) {
		VERTEX -= NORMAL * (0.020 * is_pants_waist);
	}

	// 2) Mask khusus kaos (pinggang bawah & ujung lengan paling lentur; bahu, celana, sepatu terkunci 0%)
	float above_waist = smoothstep(0.76, 0.91, VERTEX.y);
	float is_torso = step(0.012, UV.x) * step(UV.x, 0.658) * step(0.572, UV.y) * step(UV.y, 0.965);
	float torso_w = is_torso * (1.0 - smoothstep(0.585, 0.82, UV.y));
	float is_sleeve = step(0.64, UV.x) * step(UV.x, 0.94) * step(0.66, UV.y) * step(UV.y, 0.92);
	float sleeve_w = is_sleeve * (1.0 - smoothstep(0.675, 0.79, UV.y)) * 0.45;
	float cloth_mask = clamp(torso_w + sleeve_w, 0.0, 1.0) * above_waist;

	if (cloth_mask > 0.001) {
		float freq_boost = 1.0 + move_speed * 1.55 + wind_strength * 0.45;
		float t = TIME * (3.1 * freq_boost);
		float wave1 = sin(t + VERTEX.x * 6.5 + VERTEX.z * 5.0 - VERTEX.y * 4.5);
		float wave2 = cos(t * 1.48 - VERTEX.x * 9.0 + VERTEX.z * 7.5);
		float flutter = wave1 * 0.65 + wave2 * 0.35;

		float amp = (0.0105 * wind_strength + 0.0175 * move_speed + 0.0185 * jolt_impulse) * cloth_mask;
		float base_lift = 0.003 * torso_w * above_waist;
		float out_push = base_lift + (flutter * 0.5 + 0.5) * amp;
		float side_sway = wave1 * amp * 0.65;
		float jolt_y = -jolt_impulse * 0.014 * cloth_mask * (0.65 + 0.35 * wave2);

		VERTEX += NORMAL * out_push + vec3(side_sway, jolt_y, side_sway * 0.45);
	}
}

void fragment() {
	vec3 raw = texture(albedo_tex, UV).rgb;
	float rgh_map = texture(roughness_tex, UV).r;

	// Pisahkan material: sepatu kulit (u >= 0.75, v 0.18..0.62) vs kain katun/celana
	float is_boot = step(0.75, UV.x) * step(0.18, UV.y) * step(UV.y, 0.62);
	float is_fabric = 1.0 - is_boot;

	// Redam warna cerah agar terasa seperti pakaian petugas hutan yang sudah terpakai
	float luma = dot(raw, vec3(0.299, 0.587, 0.114));
	vec3 worn_col = mix(raw, vec3(luma), 0.12 * is_fabric) * mix(0.92, 0.85, is_fabric);

	// Serat tenun mikro & debu tanah halus di ujung celana/sepatu (y < 0.36)
	float grime_n = vnoise(UV * 48.0);
	float hem_dirt = (1.0 - smoothstep(0.04, 0.38, v_local_pos.y)) * smoothstep(0.32, 0.78, grime_n) * 0.32;
	worn_col = mix(worn_col, vec3(0.11, 0.09, 0.07), hem_dirt);

	// Efek kain basah lebih gelap ~18% saat hujan
	float wet_darken = mix(1.0, mix(0.86, 0.80, is_fabric), rain_wetness);

	// Fuzz mikro serat katun sangat halus di sudut miring (bukan rim terang kartun)
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float cotton_fuzz = pow(1.0 - ndotv, 3.6) * 0.042 * is_fabric * (1.0 - rain_wetness * 0.6);

	ALBEDO = worn_col * wet_darken + worn_col * cotton_fuzz;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_scale;

	// Kain katun & celana ultra-matte (0.91-0.97, specular 0.08), sepatu kulit semi-matte (0.54, specular 0.26)
	float fabric_r = clamp(rgh_map + 0.06 - rain_wetness * 0.16, 0.68, 0.97);
	float boot_r = clamp(0.54 - rain_wetness * 0.18, 0.32, 0.68);
	ROUGHNESS = mix(fabric_r, boot_r, is_boot);
	METALLIC = 0.0;
	SPECULAR = mix(mix(0.08, 0.16, rain_wetness), mix(0.26, 0.40, rain_wetness), is_boot);
}
