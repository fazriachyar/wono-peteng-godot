shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D roughness_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float normal_scale : hint_range(0.0, 2.0) = 0.90;
uniform float wind_strength : hint_range(0.0, 2.0) = 0.60;
uniform float move_speed : hint_range(0.0, 1.5) = 0.0;
uniform float jolt_impulse : hint_range(0.0, 1.5) = 0.0;

void vertex() {
	// Mask khusus kaos (pinggang bawah & ujung lengan paling lentur; bahu, celana, sepatu terkunci 0%)
	float above_waist = smoothstep(0.76, 0.91, VERTEX.y);
	float is_torso = step(0.012, UV.x) * step(UV.x, 0.658) * step(0.572, UV.y) * step(UV.y, 0.965);
	float torso_w = is_torso * (1.0 - smoothstep(0.585, 0.80, UV.y));
	float is_sleeve = step(0.64, UV.x) * step(UV.x, 0.94) * step(0.66, UV.y) * step(UV.y, 0.92);
	float sleeve_w = is_sleeve * (1.0 - smoothstep(0.675, 0.79, UV.y)) * 0.42;
	float cloth_mask = clamp(torso_w + sleeve_w, 0.0, 1.0) * above_waist;

	if (cloth_mask > 0.001) {
		float freq_boost = 1.0 + move_speed * 1.45 + wind_strength * 0.40;
		float t = TIME * (2.6 * freq_boost);
		float wave1 = sin(t + VERTEX.x * 16.0 + VERTEX.z * 11.0 - VERTEX.y * 9.0);
		float wave2 = cos(t * 1.63 - VERTEX.x * 24.0 + VERTEX.z * 18.0);
		float flutter = wave1 * 0.62 + wave2 * 0.38;

		float amp = (0.0045 * wind_strength + 0.0078 * move_speed + 0.0095 * jolt_impulse) * cloth_mask;
		// Dorongan condong keluar mengikuti normal agar kain berkibar alami tanpa menembus celana
		float out_push = max(flutter, -0.15) * amp;
		float side_sway = wave1 * amp * 0.52;
		float jolt_y = -jolt_impulse * 0.012 * cloth_mask * (0.65 + 0.35 * wave2);

		VERTEX += NORMAL * out_push + vec3(side_sway, jolt_y, side_sway * 0.40);
	}
}

void fragment() {
	ALBEDO = texture(albedo_tex, UV).rgb;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = texture(roughness_tex, UV).r;
	METALLIC = 0.0;
	SPECULAR = 0.30;
}
