shader_type spatial;
render_mode blend_mix, diffuse_burley, specular_schlick_ggx;

// Water shader ringan GLES3 untuk Rawa Kabut (Bab 2) & Rawa Paku Bumi (Bab 6):
// - Dual-scroll normal map untuk riak angin alami
// - Cincin riak langkah kaki pemain berbasis uniform player_pos (0 draw call tambahan)
// - Refleksi PBR memanfaatkan ReflectionProbe statis (tanpa refraksi screen_texture berat)
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 water_tint : source_color = vec4(0.16, 0.22, 0.20, 0.86);
uniform float uv_scale = 20.0;
uniform float normal_depth : hint_range(0.0, 1.5) = 0.48;
uniform float flow_speed = 0.018;

uniform vec3 player_pos = vec3(0.0, -100.0, 0.0);
uniform float ripple_age = 10.0;
uniform float ripple_strength : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_a = UV * uv_scale + vec2(TIME * flow_speed, TIME * flow_speed * 0.62);
	vec2 uv_b = UV * (uv_scale * 0.71) + vec2(-TIME * flow_speed * 0.75, TIME * flow_speed * 0.88);

	vec3 alb = texture(albedo_tex, uv_a).rgb * water_tint.rgb;
	vec3 n_a = texture(normal_tex, uv_a).rgb;
	vec3 n_b = texture(normal_tex, uv_b).rgb;
	vec3 n_blend = mix(n_a, n_b, 0.5);

	// Cincin riak langkah pemain (ring wave ringan di fragment shader)
	float r_dist = length(v_world_pos.xz - player_pos.xz);
	float ripple_add = 0.0;
	if (ripple_strength > 0.01 && r_dist < 4.2) {
		float radius = ripple_age * 1.45;
		float ring_dist = r_dist - radius;
		float envelope = exp(-ring_dist * ring_dist * 10.0) * exp(-ripple_age * 1.45) * ripple_strength;
		float wave = sin(ring_dist * 18.0) * envelope;
		vec2 dir = (r_dist > 0.001) ? ((v_world_pos.xz - player_pos.xz) / r_dist) : vec2(0.0, 0.0);
		n_blend.xy = clamp(n_blend.xy + dir * wave * 0.34, 0.0, 1.0);
		ripple_add = abs(wave) * 0.14;
	}

	// Fresnel sederhana untuk pantulan lebih kuat di sudut pandang rendah
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 3.0);

	ALBEDO = alb + vec3(ripple_add * 0.45);
	ALPHA = clamp(water_tint.a + fresnel * 0.12, 0.68, 0.96);
	NORMAL_MAP = n_blend;
	NORMAL_MAP_DEPTH = normal_depth;
	ROUGHNESS = mix(0.20, 0.08, fresnel);
	METALLIC = 0.16;
	SPECULAR = 0.68;
}
