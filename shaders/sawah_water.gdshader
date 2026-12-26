shader_type spatial;
render_mode blend_mix, diffuse_burley, specular_schlick_ggx;

// Photorealistic GLES3 Sawah Water Shader:
// - Dual-scroll wind ripples + fine capillary normal detail
// - Realistic Fresnel sky/cloud reflection vs dark muddy paddy floor
// - Concentric splash ripples around bamboo irrigation spout (pancuran air)
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 mud_color : source_color = vec3(0.06, 0.09, 0.05);
uniform vec3 sky_horizon_color : source_color = vec3(0.28, 0.42, 0.56);
uniform vec3 sky_zenith_color : source_color = vec3(0.12, 0.27, 0.46);
uniform float uv_scale = 26.0;
uniform float flow_speed = 0.022;
uniform float normal_depth : hint_range(0.0, 1.5) = 0.42;
uniform float is_daytime : hint_range(0.0, 1.0) = 1.0;
uniform vec3 spout_splash_pos = vec3(10.0, -0.13, 148.5);

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 w_uv = v_world_pos.xz * 0.16;
	vec2 uv_a = w_uv + vec2(TIME * flow_speed, TIME * flow_speed * 0.55);
	vec2 uv_b = w_uv * 1.47 + vec2(-TIME * flow_speed * 0.72, TIME * flow_speed * 0.91);

	vec3 n_a = texture(normal_tex, uv_a).rgb;
	vec3 n_b = texture(normal_tex, uv_b).rgb;
	vec3 n_blend = mix(n_a, n_b, 0.5);

	// Fine procedural capillary ripple so water surface looks crisp up close
	float cap = sin(v_world_pos.x * 7.5 + TIME * 2.1) * cos(v_world_pos.z * 8.2 - TIME * 1.7) * 0.06;
	n_blend.xy = clamp(n_blend.xy + vec2(cap, -cap), 0.0, 1.0);

	// Concentric splash ripples + foam ring under bamboo irrigation spout
	float s_dist = length(v_world_pos.xz - spout_splash_pos.xz);
	float foam = 0.0;
	if (s_dist < 4.5) {
		float ring = sin(s_dist * 16.0 - TIME * 8.5) * exp(-s_dist * 0.85);
		vec2 s_dir = (s_dist > 0.001) ? ((v_world_pos.xz - spout_splash_pos.xz) / s_dist) : vec2(0.0);
		n_blend.xy = clamp(n_blend.xy + s_dir * ring * 0.35, 0.0, 1.0);
		foam = smoothstep(0.65, 0.10, s_dist) * (0.65 + 0.35 * sin(TIME * 11.0 + s_dist * 12.0));
	}

	// Fresnel reflection: steep view -> dark muddy paddy soil; grazing view -> bright sky & clouds
	vec3 n_pert = normalize(vec3((n_blend.x - 0.5) * 0.28, 1.0, (n_blend.y - 0.5) * 0.28));
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 2.4);

	// Subtle moving cloud pattern reflected in the paddy mirror
	float cloud_p = sin(v_world_pos.x * 0.045 + TIME * 0.08 + n_pert.x * 2.5)
		* cos(v_world_pos.z * 0.038 - TIME * 0.06 + n_pert.z * 2.5);
	float cloud_m = smoothstep(0.15, 0.78, cloud_p * 0.5 + 0.5);
	vec3 sky_refl = mix(sky_zenith_color, sky_horizon_color, clamp(fresnel * 1.15, 0.0, 1.0));
	sky_refl = mix(sky_refl, vec3(0.56, 0.62, 0.68), cloud_m * 0.32);
	sky_refl *= mix(0.18, 1.0, is_daytime);

	vec3 base_mud = mud_color * mix(0.28, 1.0, is_daytime);
	vec3 water_col = mix(base_mud, sky_refl, clamp(0.16 + fresnel * 0.80, 0.0, 0.94));
	water_col = mix(water_col, vec3(0.90, 0.94, 0.96) * mix(0.35, 1.0, is_daytime), foam * 0.78);

	ALBEDO = water_col;
	ALPHA = clamp(0.84 + fresnel * 0.14 + foam * 0.15, 0.80, 0.98);
	NORMAL_MAP = n_blend;
	NORMAL_MAP_DEPTH = normal_depth;
	ROUGHNESS = mix(0.11, 0.03, fresnel) + foam * 0.45;
	METALLIC = mix(0.10, 0.26, fresnel) * (1.0 - foam);
	SPECULAR = 0.44;
}
