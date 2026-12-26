shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// Photorealistic Panoramic Horizon Backdrop Shader (Gunung Sela & Foothill Village):
// - Displays 2K photographic Javanese stratovolcano matte-painting with crisp alpha-cutout sky
// - Zero depth-sorting artifacts behind alpha-tested Cosmo trees & Fresnel sawah water
// - Smooth daytime atmospheric blending & moody dark-blue night silhouette transition
uniform sampler2D vista_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float is_daytime : hint_range(0.0, 1.0) = 1.0;
uniform float alpha_scissor_threshold : hint_range(0.1, 0.9) = 0.35;
uniform vec3 day_haze_color : source_color = vec3(0.46, 0.62, 0.76);
uniform float day_haze_mix : hint_range(0.0, 0.5) = 0.22;
uniform float exposure_scale : hint_range(0.4, 1.4) = 0.92;

void fragment() {
	vec4 tex = texture(vista_tex, UV);
	// Smoothly fade out far-left and far-right 2% edges so no vertical seam ever appears
	float edge_x = smoothstep(0.0, 0.025, UV.x) * smoothstep(1.0, 0.975, UV.x);
	ALPHA = tex.a * edge_x;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;

	// Subtle aerial perspective tint stronger on upper-mid slopes, keeping foothill trees grounded
	float v_up = clamp(1.0 - UV.y, 0.0, 1.0);
	float haze_w = day_haze_mix * smoothstep(0.12, 0.72, v_up);
	vec3 day_col = mix(tex.rgb * exposure_scale, day_haze_color, haze_w);

	// Moody night mountain silhouette when not daytime
	float lum = dot(tex.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 night_col = mix(vec3(0.03, 0.045, 0.065), vec3(0.09, 0.12, 0.17), lum);

	ALBEDO = mix(night_col, day_col, is_daytime);
}
