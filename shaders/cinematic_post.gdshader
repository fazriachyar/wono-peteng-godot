shader_type canvas_item;

// Lightweight single-pass cinematic survival-horror post-process (GLES3 / Android-safe):
// - 4-tap unsharp mask for crisp bark, stone, and foliage micro-detail
// - Filmic split-toning & S-curve contrast (strongest in daytime to eliminate flat look)
// - Subtle optical lens vignette & micro film grain
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float sharpen_strength : hint_range(0.0, 1.0) = 0.34;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.30;
uniform float day_grade_mix : hint_range(0.0, 1.0) = 1.0;
uniform float grain_strength : hint_range(0.0, 0.05) = 0.014;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec3 col = texture(screen_tex, uv).rgb;

	if (sharpen_strength > 0.001) {
		vec3 blur = (
			texture(screen_tex, uv + vec2(px.x, 0.0)).rgb +
			texture(screen_tex, uv - vec2(px.x, 0.0)).rgb +
			texture(screen_tex, uv + vec2(0.0, px.y)).rgb +
			texture(screen_tex, uv - vec2(0.0, px.y)).rgb
		) * 0.25;
		col = clamp(col + (col - blur) * sharpen_strength, 0.0, 1.0);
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
		graded = mix(graded, s_curve, 0.26);
		float g_lum = dot(graded, vec3(0.2126, 0.7152, 0.0722));
		graded = mix(vec3(g_lum), graded, 0.88);
		col = mix(col, graded, day_grade_mix);
	}

	vec2 centered = uv - vec2(0.5);
	float vig = 1.0 - dot(centered, centered) * vignette_strength * 1.45;
	col *= clamp(vig, 0.52, 1.0);

	if (grain_strength > 0.001) {
		float g = (hash12(FRAGCOORD.xy + vec2(fract(TIME) * 137.0, fract(TIME * 0.73) * 291.0)) - 0.5) * grain_strength;
		col = clamp(col + vec3(g), 0.0, 1.0);
	}

	COLOR = vec4(col, 1.0);
}
