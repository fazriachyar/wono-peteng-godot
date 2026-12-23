shader_type canvas_item;

// Lightweight single-pass cinematic survival-horror post-process (GLES3 / Android-safe):
// - 4-tap GLES3 FXAA-lite edge smoothing + AMD FidelityFX CAS (Contrast-Adaptive Sharpening)
//   for crisp 720p/640p texture detail without white halos or jagged shadow edges
// - Filmic split-toning & S-curve contrast (strongest in daytime to eliminate flat look)
// - Dynamic horror tension response: peripheral chromatic aberration, cool desaturation & vignette
// - Subtle optical lens vignette & micro film grain
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float sharpen_strength : hint_range(0.0, 1.0) = 0.42;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.30;
uniform float day_grade_mix : hint_range(0.0, 1.0) = 1.0;
uniform float grain_strength : hint_range(0.0, 0.05) = 0.014;
uniform float tension_amount : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 centered = uv - vec2(0.5);
	vec3 col = texture(screen_tex, uv).rgb;

	if (tension_amount > 0.02) {
		float edge_w = dot(centered, centered) * 2.2;
		vec2 ca_off = centered * (tension_amount * 0.0055 * (0.35 + edge_w));
		float r_ch = texture(screen_tex, clamp(uv + ca_off, vec2(0.001), vec2(0.999))).r;
		float b_ch = texture(screen_tex, clamp(uv - ca_off, vec2(0.001), vec2(0.999))).b;
		col.r = mix(col.r, r_ch, 0.78);
		col.b = mix(col.b, b_ch, 0.78);
	}

	if (sharpen_strength > 0.001) {
		vec3 n = texture(screen_tex, uv + vec2(0.0, -px.y)).rgb;
		vec3 s = texture(screen_tex, uv + vec2(0.0, px.y)).rgb;
		vec3 e = texture(screen_tex, uv + vec2(px.x, 0.0)).rgb;
		vec3 w = texture(screen_tex, uv + vec2(-px.x, 0.0)).rgb;

		vec3 luma_k = vec3(0.299, 0.587, 0.114);
		float lc = dot(col, luma_k);
		float ln = dot(n, luma_k);
		float ls = dot(s, luma_k);
		float le = dot(e, luma_k);
		float lw = dot(w, luma_k);

		float lmin = min(lc, min(min(ln, ls), min(le, lw)));
		float lmax = max(lc, max(max(ln, ls), max(le, lw)));
		float lrange = lmax - lmin;

		// 1) FXAA-lite: soften high-contrast stair-stepped edges (shadows/silhouettes) along dominant edge axis
		vec3 base_col = col;
		if (lrange > max(0.07, lmax * 0.16)) {
			float grad_h = abs(ln - ls);
			float grad_v = abs(le - lw);
			vec3 edge_avg = (grad_h >= grad_v) ? (e + w) * 0.5 : (n + s) * 0.5;
			float aa_mix = clamp((lrange - 0.07) * 1.4, 0.0, 0.34);
			base_col = mix(col, edge_avg, aa_mix);
		}

		// 2) AMD FidelityFX CAS: boost low-to-mid contrast texture detail without ringing or halos
		vec3 mn = min(base_col, min(min(n, s), min(e, w)));
		vec3 mx = max(base_col, max(max(n, s), max(e, w)));
		float amp = clamp(min(lmin, 1.0 - lmax) / max(lmax, 0.0001), 0.0, 1.0);
		float cas_w = -sqrt(amp) * mix(0.06, 0.16, sharpen_strength);
		vec3 cas_col = (base_col + (n + s + e + w) * cas_w) / (1.0 + 4.0 * cas_w);
		col = clamp(cas_col, mn, mx);
	}

	if (day_grade_mix > 0.01) {
		float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
		vec3 shadow_tint = vec3(0.91, 0.97, 1.03);
		vec3 mid_tint = vec3(0.97, 0.99, 0.95);
		vec3 hi_tint = vec3(1.03, 0.97, 0.90);
		vec3 grade_tint = mix(shadow_tint, mid_tint, smoothstep(0.05, 0.45, lum));
		grade_tint = mix(grade_tint, hi_tint, smoothstep(0.50, 0.92, lum));
		vec3 graded = col * grade_tint;
		vec3 s_curve = graded * graded * (3.0 - 2.0 * graded);
		graded = mix(graded, s_curve, 0.10);
		float g_lum = dot(graded, vec3(0.2126, 0.7152, 0.0722));
		graded = mix(vec3(g_lum), graded, 0.88);
		col = mix(col, graded, day_grade_mix);
	}

	if (tension_amount > 0.02) {
		float t_lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
		vec3 dread_col = vec3(t_lum) * vec3(0.95, 0.99, 1.04);
		col = mix(col, dread_col, tension_amount * 0.24);
	}

	float eff_vig = vignette_strength + tension_amount * 0.28;
	float vig = 1.0 - dot(centered, centered) * eff_vig * 1.45;
	col *= clamp(vig, 0.42, 1.0);

	float eff_grain = grain_strength + tension_amount * 0.012;
	if (eff_grain > 0.001) {
		float g = (hash12(FRAGCOORD.xy + vec2(fract(TIME) * 137.0, fract(TIME * 0.73) * 291.0)) - 0.5) * eff_grain;
		col = clamp(col + vec3(g), 0.0, 1.0);
	}

	COLOR = vec4(col, 1.0);
}
