shader_type spatial;
render_mode cull_disabled, specular_disabled;

// Android Vulkan & GLES3 safe two-sided foliage shader for baked CosmoTreeGen canopies.
// Preserves CosmoTreeGen's baked canopy normals & COLOR.r inner AO, plus drifting cloud shadows & gusting wind.
// Sanitizes degenerate/zero/NaN normals in both vertex() and fragment() to prevent pure-black NaN pixels on Vulkan.
uniform bool low_quality = false;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.45;
uniform vec3 backlight : source_color = vec3(0.34, 0.40, 0.18);
uniform float ao_light_affect : hint_range(0.0, 1.0) = 0.38;

uniform vec3 wind_direction = vec3(1.0, 0.0, 0.35);
uniform float wind_strength : hint_range(0.0, 1.0, 0.01) = 0.16;
uniform float wind_speed : hint_range(0.0, 10.0, 0.01) = 1.35;
uniform float wind_phase_scale : hint_range(0.0, 10.0, 0.01) = 1.85;

uniform sampler2D cloud_shadow_tex : filter_linear_mipmap, repeat_enable;
uniform float cloud_shadow_strength : hint_range(0.0, 0.75) = 0.38;
uniform float cloud_shadow_scale : hint_range(0.002, 0.05) = 0.011;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;

varying vec3 v_world_pos;

float wind_wave(float t, float phase) {
	return 0.52 * sin(t + phase) + 0.30 * sin(2.0 * t + 1.3 * phase) + 0.18 * sin(4.6 * t + 1.5 * phase);
}

void vertex() {
	// Sanitize baked canopy vertex normals (catches zero-length & NaN normals before interpolation)
	float vn2 = dot(NORMAL, NORMAL);
	if (!(vn2 > 0.0001)) {
		NORMAL = vec3(0.0, 1.0, 0.0);
	} else {
		NORMAL = NORMAL * inversesqrt(vn2);
	}

	vec3 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (low_quality) {
		float phase = (world_position.x + world_position.z) * 0.45;
		float sway = (1.0 - UV.y * 0.65) * wind_strength * 0.65 * sin(TIME * wind_speed + phase);
		VERTEX.x += sway;
		v_world_pos = world_position;
	} else {
		float macro_gust = 0.65 + 0.45 * sin(TIME * 0.55 + world_position.x * 0.07 + world_position.z * 0.05);
		float phase = dot(world_position, vec3(0.85, 0.65, 1.15)) * wind_phase_scale;
		float height_flex = clamp(VERTEX.y * 0.10, 0.15, 1.45);
		float sway = (1.0 - UV.y * 0.65) * wind_strength * macro_gust * height_flex * wind_wave(TIME * wind_speed, phase);
		vec3 wdir = wind_direction * mat3(MODEL_MATRIX);
		float wlen2 = dot(wdir, wdir);
		if (wlen2 > 0.0001) {
			VERTEX += (wdir * inversesqrt(wlen2)) * sway;
		}
		v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALPHA = clamp(albedo.a * tex.a, 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = low_quality ? max(alpha_scissor_threshold, 0.55) : alpha_scissor_threshold;

	float cloud_shade = 1.0;
	if (!low_quality && cloud_shadow_strength > 0.001) {
		vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
		float cloud_sample = clamp(texture(cloud_shadow_tex, cloud_uv).r, 0.0, 1.0);
		cloud_shade = clamp(1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength, 0.35, 1.0);
	}

	float tint_var = 0.84 + 0.18 * sin(v_world_pos.x * 0.12 + v_world_pos.z * 0.15);

	vec3 leaf_raw = max(albedo.rgb * tex.rgb * tint_var * cloud_shade, vec3(0.0));
	float leaf_lum = dot(leaf_raw, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = clamp(mix(vec3(leaf_lum), leaf_raw, 0.76) * 0.82, vec3(0.0), vec3(1.0));

	// Guard against interpolated zero-length or NaN normals (prevents pure #000000 NaN pixels bypassing fog on Vulkan)
	float fn2 = dot(NORMAL, NORMAL);
	if (!(fn2 > 0.0001)) {
		NORMAL = vec3(0.0, 1.0, 0.0);
	} else {
		NORMAL = NORMAL * inversesqrt(fn2);
	}

	float ao_src = (COLOR.r >= 0.0 && COLOR.r <= 1.0) ? COLOR.r : 0.85;
	AO = mix(0.28, 1.0, ao_src);
	AO_LIGHT_AFFECT = clamp(ao_light_affect, 0.0, 1.0);
	if (!low_quality) {
		BACKLIGHT = clamp(backlight * cloud_shade, vec3(0.0), vec3(1.0));
	}
	ROUGHNESS = 0.78;
	SPECULAR = 0.24;
}
