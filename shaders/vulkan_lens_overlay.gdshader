shader_type canvas_item;

// Zero-copy alpha-blended cinematic lens vignette, horror tension & micro film grain for Android Vulkan:
// Uses NO hint_screen_texture so Adreno tile-based GPUs never trigger a fullscreen MSAA resolve or framebuffer copy.
uniform float sharpen_strength : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.28;
uniform float day_grade_mix : hint_range(0.0, 1.0) = 1.0;
uniform float grain_strength : hint_range(0.0, 0.05) = 0.012;
uniform float tension_amount : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist2 = dot(centered, centered);

	// Smooth optical lens vignette + horror tension edge darkening
	float eff_vig = vignette_strength + tension_amount * 0.34;
	float vig_alpha = clamp(dist2 * eff_vig * 1.55, 0.0, 0.58);

	// Cool dread tint at screen periphery when horror_tension rises
	vec3 vig_col = mix(vec3(0.01, 0.012, 0.018), vec3(0.03, 0.05, 0.08), tension_amount * 0.65);

	// Subtle micro film grain blended softly without reading back framebuffer
	float eff_grain = grain_strength + tension_amount * 0.010;
	float g = (hash12(FRAGCOORD.xy + vec2(fract(TIME) * 137.0, fract(TIME * 0.73) * 291.0)) - 0.5);
	vec3 grain_col = (g >= 0.0) ? vec3(0.92, 0.94, 0.96) : vec3(0.02, 0.025, 0.035);
	float grain_a = abs(g) * eff_grain * 2.2;

	float out_a = clamp(vig_alpha + grain_a, 0.0, 0.62);
	vec3 out_col = mix(vig_col, grain_col, clamp(grain_a / max(out_a, 0.0001), 0.0, 1.0));
	COLOR = vec4(out_col, out_a);
}
