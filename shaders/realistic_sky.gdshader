shader_type sky;

// Realistic GLES3-friendly dynamic sky with physical moving Sun, physical moving Moon,
// 2-layer drifting volumetric cloud texture (crisp & visible day and moonlit night), and twinkling night stars.
uniform sampler2D cloud_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 sun_dir = vec3(0.25, 0.94, -0.22);
uniform vec3 moon_dir = vec3(-0.25, -0.94, 0.22);
uniform float day_factor : hint_range(0.0, 1.0) = 1.0;
uniform float sunset_factor : hint_range(0.0, 1.0) = 0.0;
uniform float cloud_coverage : hint_range(0.0, 1.0) = 0.56;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;
uniform float rain_darken : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float up = clamp(dir.y, 0.0, 1.0);
	float horizon_curve = pow(1.0 - up, 2.8);

	// 1. Dynamic sky dome gradient (Bright 13:00 tropical blue -> Warm golden sunset -> Deep starry night)
	vec3 day_zenith = vec3(0.13, 0.26, 0.46);
	vec3 day_horizon = vec3(0.44, 0.53, 0.59);

	vec3 sunset_zenith = vec3(0.16, 0.20, 0.36);
	vec3 sunset_horizon = vec3(0.88, 0.44, 0.22);

	vec3 night_zenith = vec3(0.018, 0.032, 0.072);
	vec3 night_horizon = vec3(0.062, 0.095, 0.155);

	vec3 zenith_col = mix(night_zenith, day_zenith, day_factor);
	vec3 horizon_col = mix(night_horizon, day_horizon, day_factor);
	zenith_col = mix(zenith_col, sunset_zenith, sunset_factor * 0.85);
	horizon_col = mix(horizon_col, sunset_horizon, sunset_factor * 0.92);

	vec3 sky_col = mix(zenith_col, horizon_col, horizon_curve);

	// Below-horizon ground bounce so horizon fog transitions cleanly
	if (dir.y < 0.0) {
		sky_col = mix(horizon_col, horizon_col * 0.20, clamp(-dir.y * 3.5, 0.0, 1.0));
	}

	// 2. Physical Moving Sun Disc + Atmospheric Corona
	vec3 s_dir = normalize(sun_dir);
	float sun_dot = max(dot(dir, s_dir), 0.0);
	float sun_visible = smoothstep(-0.06, 0.06, s_dir.y);
	if (sun_visible > 0.001) {
		float sun_disc = smoothstep(0.9987, 0.99945, sun_dot);
		float sun_corona = pow(sun_dot, 96.0) * 0.85 + pow(sun_dot, 10.0) * 0.22;
		vec3 sun_core_col = mix(vec3(1.0, 0.72, 0.40), vec3(1.0, 0.98, 0.92), clamp(s_dir.y * 2.5, 0.0, 1.0));
		vec3 sun_halo_col = mix(vec3(1.0, 0.50, 0.22), vec3(1.0, 0.94, 0.80), clamp(s_dir.y * 2.2, 0.0, 1.0));
		sky_col += sun_halo_col * sun_corona * sun_visible;
		sky_col = mix(sky_col, sun_core_col * 2.2, sun_disc * sun_visible);
	}

	// 3. Physical Moving Moon Disc (with subtle crater texture) + Night Halo
	vec3 m_dir = normalize(moon_dir);
	float moon_dot = max(dot(dir, m_dir), 0.0);
	float moon_visible = smoothstep(-0.06, 0.08, m_dir.y) * (1.0 - day_factor * 0.65);
	if (moon_visible > 0.001) {
		float moon_disc = smoothstep(0.9989, 0.99945, moon_dot);
		float moon_halo = pow(moon_dot, 64.0) * 0.42 + pow(moon_dot, 12.0) * 0.16;
		vec3 m_ref = abs(m_dir.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
		vec3 m_right = normalize(cross(m_dir, m_ref));
		vec3 m_up = cross(m_right, m_dir);
		vec2 m_uv = vec2(dot(dir - m_dir, m_right), dot(dir - m_dir, m_up)) * 22.0;
		float maria = 0.84 + 0.16 * sin(m_uv.x * 3.1 + sin(m_uv.y * 2.4)) * cos(m_uv.y * 2.8 - m_uv.x * 1.3);
		vec3 moon_col = vec3(0.90, 0.94, 1.0) * maria;
		sky_col += vec3(0.48, 0.62, 0.84) * moon_halo * moon_visible;
		sky_col = mix(sky_col, moon_col * 1.45, moon_disc * moon_visible);
	}

	// 4. Twinkling Night Stars (only visible above horizon when night falls)
	float star_vis = (1.0 - day_factor) * (1.0 - sunset_factor) * smoothstep(0.05, 0.28, dir.y);
	if (star_vis > 0.02) {
		vec2 star_grid = floor((dir.xz / (dir.y + 0.35)) * 165.0);
		float h = hash21(star_grid);
		if (h > 0.992) {
			float twinkle = 0.65 + 0.35 * sin(TIME * (2.0 + h * 5.0) + h * 60.0);
			sky_col += vec3(0.84, 0.90, 1.0) * twinkle * star_vis * ((h - 0.992) / 0.008);
		}
	}

	// 5. Realistic Textured Moving Volumetric Clouds (2 rotated drifting layers, high-contrast moonlit detail at night!)
	if (dir.y > 0.012) {
		vec2 dome_uv = dir.xz / (dir.y + 0.22);
		vec2 uv_a = dome_uv * 0.22 + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.38);
		mat2 rot = mat2(vec2(0.798, -0.602), vec2(0.602, 0.798));
		vec2 uv_b = (rot * dome_uv) * 0.36 + vec2(-TIME * cloud_speed * 0.62, TIME * cloud_speed * 0.55);

		float c1 = texture(cloud_texture, uv_a).r;
		float c2 = texture(cloud_texture, uv_b).r;
		float raw_cloud = c1 * 0.68 + c2 * 0.32;

		float thresh = mix(0.62, 0.24, cloud_coverage);
		float density = smoothstep(thresh, thresh + 0.30, raw_cloud);
		float horizon_fade = smoothstep(0.012, 0.18, dir.y);
		density *= horizon_fade;

		// Cloud shading: bright sunlit tops + moonlit silver-blue night clouds with rich dark undersides
		vec3 day_cloud_lit = vec3(0.84, 0.86, 0.87);
		vec3 day_cloud_shadow = vec3(0.28, 0.35, 0.43);

		vec3 sunset_cloud_lit = vec3(1.0, 0.64, 0.34);
		vec3 sunset_cloud_shadow = vec3(0.32, 0.24, 0.32);

		vec3 night_cloud_lit = vec3(0.32, 0.42, 0.58);
		vec3 night_cloud_shadow = vec3(0.038, 0.055, 0.105);

		vec3 c_lit = mix(night_cloud_lit, day_cloud_lit, day_factor);
		vec3 c_shd = mix(night_cloud_shadow, day_cloud_shadow, day_factor);
		c_lit = mix(c_lit, sunset_cloud_lit, sunset_factor * 0.90);
		c_shd = mix(c_shd, sunset_cloud_shadow, sunset_factor * 0.85);

		// Sharpen internal cloud billow detail so wispy edges & thick cores stand out clearly at night
		float billow = smoothstep(0.18, 0.88, c1 * 0.75 + c2 * 0.25);
		vec3 cloud_col = mix(c_shd, c_lit, billow);

		// Strong silver-lining glow around both sun and moon
		float sun_silver = pow(sun_dot, 8.0) * sun_visible * 0.42;
		float moon_silver = (pow(moon_dot, 7.0) * 0.58 + pow(moon_dot, 2.5) * 0.14) * moon_visible;
		cloud_col += vec3(1.0, 0.92, 0.78) * sun_silver * (1.0 - density * 0.45);
		cloud_col += vec3(0.68, 0.80, 0.98) * moon_silver * (1.15 - density * 0.40);

		sky_col = mix(sky_col, cloud_col, density * 0.94);
	}

	// Gelapkan langit mendung pekat saat hujan deras / gerimis badai
	vec3 storm_col = vec3(0.010, 0.016, 0.026);
	sky_col = mix(sky_col, storm_col, rain_darken * 0.78);
	sky_col *= mix(1.0, 0.34, rain_darken);

	COLOR = sky_col;
}
