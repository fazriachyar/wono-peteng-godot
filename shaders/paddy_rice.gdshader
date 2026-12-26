shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// PBR-calibrated Flooded Paddy Rice Shader (Oryza sativa) for ACES daytime sun & Android GLES3.
// - Natural earthy olive-green desaturation (prevents neon/vibrant green look).
// - Deep root-to-tip self-shadowing & 3D cross-plane normal shading for lush organic depth.
// - Diagonal rolling wind waves across the rice field.
uniform bool low_quality = false;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 fresh_tint : source_color = vec4(0.32, 0.39, 0.23, 1.0);
uniform vec4 golden_tint : source_color = vec4(0.42, 0.40, 0.22, 1.0);
uniform float saturation : hint_range(0.2, 1.2) = 0.68;
uniform float alpha_scissor_threshold : hint_range(0.1, 0.9) = 0.38;
uniform float mip_bias : hint_range(-0.5, 1.5) = 0.15;
uniform float wind_strength : hint_range(0.0, 0.5) = 0.15;
uniform float wind_speed : hint_range(0.1, 4.0) = 1.65;
uniform float backlight_strength : hint_range(0.0, 0.4) = 0.04;
uniform float is_daytime : hint_range(0.0, 1.0) = 1.0;

uniform vec3 field_center = vec3(0.0, 0.0, 166.0);
uniform float fade_start = 115.0;
uniform float fade_end = 155.0;

varying float v_height;
varying float v_patch_mix;
varying float v_gust_light;

void vertex() {
	// UV.y = 1.0 at submerged stem base, 0.0 at arching leaf & panicle tips
	v_height = clamp(1.0 - UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;

	float dist_to_center = length(world_origin.xz - field_center.xz);
	float dist_scale = 1.0 - smoothstep(fade_start, fade_end, dist_to_center);
	VERTEX *= max(dist_scale, 0.001);

	// Diagonal rolling wind wave sweeping across the rice field
	float bend = v_height * v_height;
	float wave_travel = TIME * wind_speed - world_origin.x * 0.16 - world_origin.z * 0.21;
	float rolling_gust = 0.45 + 0.55 * sin(wave_travel * 0.62);
	float primary_sway = sin(wave_travel) * 0.72 + sin(wave_travel * 2.15 + world_origin.x * 0.45) * 0.28;
	float sway_amp = wind_strength * (low_quality ? 0.75 : (0.55 + 0.65 * rolling_gust));

	VERTEX.x += primary_sway * sway_amp * bend;
	VERTEX.z += (primary_sway * 0.62 + cos(wave_travel * 0.85) * 0.35) * sway_amp * bend;
	VERTEX.y -= abs(primary_sway) * sway_amp * 0.20 * bend;

	// Natural color variation across rice field patches (olive-green vs warm ripening straw-green)
	float p1 = sin(world_origin.x * 0.09 + cos(world_origin.z * 0.07) * 1.4);
	float p2 = cos(world_origin.x * 0.23 - world_origin.z * 0.19);
	v_patch_mix = clamp(0.5 + 0.35 * p1 + 0.15 * p2, 0.0, 1.0);
	v_gust_light = rolling_gust;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV, mip_bias);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = low_quality ? max(alpha_scissor_threshold, 0.45) : alpha_scissor_threshold;

	vec3 day_tint = mix(fresh_tint.rgb, golden_tint.rgb, v_patch_mix * 0.42);
	vec3 night_tint = vec3(0.14, 0.20, 0.11);
	vec3 tint = mix(night_tint, day_tint, is_daytime);

	float root_shadow = mix(0.28, 1.0, smoothstep(0.0, 0.64, v_height));
	float wave_bright = mix(0.93, 1.04, v_gust_light * v_height);
	vec3 raw_col = tex.rgb * tint * root_shadow * wave_bright;
	float lum = dot(raw_col, vec3(0.2126, 0.7152, 0.0722));
	vec3 col = mix(vec3(lum), raw_col, saturation);

	ALBEDO = col;
	if (!low_quality) {
		BACKLIGHT = col * backlight_strength * smoothstep(0.35, 1.0, v_height) * is_daytime;
	}

	NORMAL = normalize(mix(vec3(0.0, 1.0, 0.0), FRONT_FACING ? NORMAL : -NORMAL, 0.52));
	AO = mix(0.32, 1.0, smoothstep(0.0, 0.58, v_height));
	AO_LIGHT_AFFECT = 0.68;
	ROUGHNESS = mix(0.48, 0.88, smoothstep(0.0, 0.26, v_height));
	SPECULAR = 0.06;
}
