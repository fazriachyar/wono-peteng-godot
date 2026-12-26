shader_type spatial;
render_mode diffuse_burley, specular_disabled, fog_disabled;

// Photorealistic Javanese Stratovolcano Shader (Sindoro / Sumbing / Merbabu inspired):
// - Wide majestic cone with radial volcanic erosion gullies radiating from the caldera peak
// - Authentic blue-slate aerial perspective haze (soft atmospheric base -> crisp volcanic summit)
// - Directional side-light gully relief so ridges & ravines read clearly like real photography
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 peak_xz = vec2(12.0, 294.0);
uniform float peak_height = 94.0;
uniform float is_daytime : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 rel = v_world_pos.xz - peak_xz;
	float rad = max(length(rel), 0.001);
	float theta = atan(rel.y, rel.x);
	float height_t = clamp(v_world_pos.y / peak_height, 0.0, 1.0);

	// Multi-octave radial volcanic gullies & ridges descending from the caldera rim
	float g1 = sin(theta * 18.0 + sin(rad * 0.032) * 1.15);
	float g2 = sin(theta * 37.0 - cos(rad * 0.055) * 0.85 + 1.4);
	float g3 = sin(theta * 74.0 + rad * 0.045);
	float gully_val = g1 * 0.52 + g2 * 0.32 + g3 * 0.16;
	// Derivative along theta gives crisp left/right ridge lighting across every volcanic ravine
	float dg1 = cos(theta * 18.0 + sin(rad * 0.032) * 1.15);
	float dg2 = cos(theta * 37.0 - cos(rad * 0.055) * 0.85 + 1.4);
	float dg3 = cos(theta * 74.0 + rad * 0.045);
	float gully_slope = (dg1 * 0.50 + dg2 * 0.34 + dg3 * 0.16) * smoothstep(0.04, 0.22, height_t);

	// Subtle rock & highland forest texture detail (no noisy tiling)
	vec2 uv_rock = v_world_pos.xz * 0.018 + vec2(0.0, v_world_pos.y * 0.024);
	vec2 uv_for = v_world_pos.xz * 0.022;
	float rock_det = dot(texture(rock_tex, uv_rock).rgb, vec3(0.333));
	float for_det = dot(texture(forest_tex, uv_for).rgb, vec3(0.333));

	// Javanese stratovolcano palette (calibrated for ACES daytime sun = 1.44 + ambient = 0.78):
	// Lower foothills: misty blue-teal highland forest -> mid slopes: deep blue-slate -> summit: pale volcanic grey-blue
	vec3 foot_col = vec3(0.14, 0.24, 0.28) * (0.85 + 0.30 * for_det);
	vec3 mid_col = vec3(0.16, 0.27, 0.38) * (0.86 + 0.28 * rock_det);
	vec3 summit_col = vec3(0.34, 0.40, 0.48) * (0.84 + 0.32 * rock_det);

	vec3 base_m = mix(foot_col, mid_col, smoothstep(0.08, 0.52, height_t));
	base_m = mix(base_m, summit_col, smoothstep(0.62, 0.96, height_t));

	// Carve sunlit ridges vs shadowed ravines along radial gullies
	float ridge_shade = clamp(0.84 + gully_slope * 0.26 + gully_val * 0.10, 0.52, 1.24);
	// Broad directional sunlight from upper-left/front-right like the reference photo
	float sun_wrap = clamp(dot(normalize(v_world_normal), normalize(vec3(0.55, 0.62, -0.56))) * 0.5 + 0.5, 0.0, 1.0);
	vec3 shaded = base_m * ridge_shade * mix(0.76, 1.12, sun_wrap);

	// Soft blue-white atmospheric veil strongest at the foothills, clearer at the summit
	vec3 haze_col = vec3(0.30, 0.45, 0.58);
	float base_mist = (1.0 - smoothstep(0.0, 0.42, height_t)) * 0.48;
	float dist_mist = 0.22 * (1.0 - height_t * 0.45);
	float aerial = clamp(base_mist + dist_mist, 0.10, 0.62);

	vec3 day_final = mix(shaded, haze_col, aerial);
	vec3 night_final = mix(shaded * 0.14, vec3(0.04, 0.06, 0.09), 0.55);

	ALBEDO = mix(night_final, day_final, is_daytime);
	ROUGHNESS = 0.98;
}
