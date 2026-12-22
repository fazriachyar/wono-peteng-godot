shader_type canvas_item;

// Smooth Android GLES3-safe frosted-glass screen blur for the PC-style Pause Menu
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 12.0) = 5.5;
uniform vec4 tint_color : source_color = vec4(0.015, 0.020, 0.028, 0.56);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;

	vec3 acc = texture(screen_tex, uv).rgb * 0.20;
	// Inner ring (4 diagonal taps)
	acc += texture(screen_tex, uv + vec2( px.x,  px.y) * 0.65).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2(-px.x,  px.y) * 0.65).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2( px.x, -px.y) * 0.65).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2(-px.x, -px.y) * 0.65).rgb * 0.10;
	// Outer ring (4 cardinal taps)
	acc += texture(screen_tex, uv + vec2( px.x * 1.45, 0.0)).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2(-px.x * 1.45, 0.0)).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2(0.0,  px.y * 1.45)).rgb * 0.10;
	acc += texture(screen_tex, uv + vec2(0.0, -px.y * 1.45)).rgb * 0.10;

	// Subtle radial vignette so centered menu text pops cleanly
	vec2 d = uv - vec2(0.5);
	float vig = clamp(1.0 - dot(d, d) * 0.85, 0.45, 1.0);
	vec3 col = mix(acc * vig, tint_color.rgb, tint_color.a);
	COLOR = vec4(col, 1.0);
}
