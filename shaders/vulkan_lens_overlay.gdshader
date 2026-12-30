shader_type canvas_item;

// Zero-copy alpha-blended cinematic lens vignette, horror tension, micro film grain & analytic sun-mist glow for Android Vulkan:
// Uses NO hint_screen_texture so Adreno tile-based GPUs never trigger a fullscreen MSAA resolve or framebuffer copy.
uniform float sharpen_strength : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.28;
uniform float day_grade_mix : hint_range(0.0, 1.0) = 1.0;
uniform float grain_strength : hint_range(0.0, 0.05) = 0.012;
uniform float tension_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sun_screen_uv = vec2(0.5, 0.25);
uniform float sun_flare_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_flare_color : source_color = vec3(1.0, 0.88, 0.68);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist2 = dot(centered, centered);

	// 1) Smooth optical lens vignette + horror tension edge darkening
	float eff_vig = vignette_strength + tension_amount * 0.34;
	float vig_alpha = clamp(dist2 * eff_vig * 1.55, 0.0, 0.58);
	vec3 vig_col = mix(vec3(0.01, 0.012, 0.018), vec3(0.03, 0.05, 0.08), tension_amount * 0.65);

	// 2) Analytic warm atmospheric sun-mist halo (zero texture reads, pure math)
	float sun_a = 0.0;
	if (sun_flare_strength > 0.005) {
		vec2 d_sun = UV - sun_screen_uv;
		d_sun.x *= 1.75; // aspect compensation for wide mobile screen
		float r2 = dot(d_sun, d_sun);
		float core_haze = exp(-r2 * 6.5) * 0.20 + exp(-r2 * 1.8) * 0.10;
		sun_a = clamp(core_haze * sun_flare_strength, 0.0, 0.28);
	}

	// 3) Subtle micro film grain blended softly without reading back framebuffer
	float eff_grain = grain_strength + tension_amount * 0.010;
	float g = (hash12(FRAGCOORD.xy + vec2(fract(TIME) * 137.0, fract(TIME * 0.73) * 291.0)) - 0.5);
	vec3 grain_col = (g >= 0.0) ? vec3(0.92, 0.94, 0.96) : vec3(0.02, 0.025, 0.035);
	float grain_a = abs(g) * eff_grain * 2.2;

	float total_a = clamp(vig_alpha + sun_a + grain_a, 0.0, 0.64);
	float inv_a = 1.0 / max(total_a, 0.0001);
	vec3 out_col = (vig_col * vig_alpha + sun_flare_color * sun_a + grain_col * grain_a) * inv_a;
	COLOR = vec4(out_col, total_a);
}
