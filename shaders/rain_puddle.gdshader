shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_schlick_ggx;

uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform float rain_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sky_reflect_color : source_color = vec3(0.42, 0.54, 0.68);
uniform float lightning_boost : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float rain_ring(vec2 uv, vec2 center, float phase) {
	float d = length(uv - center);
	float radius = phase * 0.36;
	float ring = smoothstep(0.032, 0.0, abs(d - radius));
	return ring * (1.0 - phase);
}

void fragment() {
	vec2 centered = UV * 2.0 - 1.0;
	float n = vnoise(UV * 3.4) * 0.32 + vnoise(UV * 7.2) * 0.14;
	float dist = length(centered) - (n - 0.22);
	float mask = smoothstep(0.92, 0.56, dist);

	float ripple = 0.0;
	if (rain_strength > 0.04 && mask > 0.05) {
		float p1 = fract(TIME * 1.15);
		float p2 = fract(TIME * 1.32 + 0.37);
		float p3 = fract(TIME * 0.98 + 0.71);
		ripple += rain_ring(UV, vec2(0.36, 0.44), p1);
		ripple += rain_ring(UV, vec2(0.65, 0.58), p2);
		ripple += rain_ring(UV, vec2(0.48, 0.30), p3);
		ripple = clamp(ripple * rain_strength, 0.0, 1.0);
	}

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 3.4);

	vec3 dark_wet = vec3(0.03, 0.034, 0.038);
	vec3 refl_col = sky_reflect_color * (0.48 + lightning_boost * 1.20);
	ALBEDO = mix(dark_wet, refl_col, clamp(fresnel * 0.55 + 0.04, 0.0, 0.62));
	EMISSION = refl_col * (fresnel * 0.06 + ripple * 0.12 + lightning_boost * 0.26) * wetness;
	ROUGHNESS = mix(0.08, 0.22, ripple);
	SPECULAR = 0.55;
	METALLIC = 0.0;
	ALPHA = mask * wetness * mix(0.42, 0.72, fresnel);
}
