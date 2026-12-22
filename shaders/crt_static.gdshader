shader_type canvas_item;

// Authentic CRT TV "No Signal" static snow + scanlines + horizontal glitch tear
// Used for the malfunctioning GPS map inside Hutan Larangan (Chapter 2)
uniform float glitch_intensity : hint_range(0.0, 1.0) = 0.85;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = UV;
	float t = floor(TIME * 28.0);

	// Horizontal tear glitch bands
	float band = floor(uv.y * 22.0);
	float band_noise = hash12(vec2(band, floor(TIME * 9.0)));
	float tear = step(0.86, band_noise) * (band_noise - 0.86) * 0.45 * glitch_intensity;
	vec2 sample_uv = vec2(fract(uv.x + tear), uv.y);

	// Classic CRT static snow ("kresek-kresek")
	vec2 grain_coord = floor(sample_uv * vec2(190.0, 150.0));
	float snow = hash12(grain_coord + vec2(t * 17.3, t * 31.7));
	snow = mix(snow * snow, snow, 0.65);

	// Rolling vertical hum bar
	float roll_bar = smoothstep(0.18, 0.0, abs(fract(uv.y - TIME * 0.24) - 0.5));
	snow += roll_bar * 0.18;

	// CRT scanlines
	float scan = 0.80 + 0.20 * sin(uv.y * 420.0 + TIME * 12.0);

	// Slight cold phosphor tint + periodic red/cyan signal glitch flicker
	vec3 col = vec3(snow * 0.86, snow * 0.94, snow * 0.90) * scan;
	float color_glitch = step(0.92, hash12(vec2(floor(uv.y * 14.0), floor(TIME * 14.0))));
	col = mix(col, vec3(snow * 0.95, snow * 0.28, snow * 0.24), color_glitch * 0.45);

	// Subtle CRT screen curvature vignette
	vec2 vig_uv = (uv - 0.5) * 2.0;
	float vig = clamp(1.0 - dot(vig_uv, vig_uv) * 0.34, 0.22, 1.0);
	col *= vig;

	COLOR = vec4(col, 0.96);
}
