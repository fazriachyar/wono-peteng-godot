// Copyright © 2026 CosmonautFrog - MIT License
// Enhanced for Wono Peteng (GLES3): drifting cloud shadows + stronger organic gusting wind sway.

// Two sided leaf cards that keep the CosmoTreeGen canopy normals on both faces.
shader_type spatial;
render_mode cull_disabled;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.48;
uniform vec3 backlight : source_color = vec3(0.45, 0.52, 0.25);
uniform float ao_light_affect : hint_range(0.0, 1.0) = 0.55;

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
	vec3 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Macro gust wave + branch-level flutter (Dying Light 2 inspired organic canopy movement)
	float macro_gust = 0.65 + 0.45 * sin(TIME * 0.55 + world_position.x * 0.07 + world_position.z * 0.05);
	float phase = dot(world_position, vec3(0.85, 0.65, 1.15)) * wind_phase_scale;
	float height_flex = clamp(VERTEX.y * 0.10, 0.15, 1.45);
	float sway = (1.0 - UV.y * 0.65) * wind_strength * macro_gust * height_flex * wind_wave(TIME * wind_speed, phase);
	VERTEX += normalize(wind_direction * mat3(MODEL_MATRIX)) * sway;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(albedo_texture, 0));
	vec2 texel = UV * tex_size;
	float mip = 0.5 * log2(max(dot(dFdx(texel), dFdx(texel)), dot(dFdy(texel), dFdy(texel))));
	vec4 tex = textureLod(albedo_texture, UV, clamp(mip, 0.0, log2(min(tex_size.x, tex_size.y)) - 3.0));

	vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
	float cloud_sample = texture(cloud_shadow_tex, cloud_uv).r;
	float cloud_shade = 1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength;

	// Subtle per-world-position color shift so neighboring canopies never look identical
	float tint_var = 0.92 + 0.16 * sin(v_world_pos.x * 0.12 + v_world_pos.z * 0.15);

	ALBEDO = albedo.rgb * tex.rgb * tint_var * cloud_shade;
	ALPHA = albedo.a * tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	AO = COLOR.r;
	AO_LIGHT_AFFECT = ao_light_affect;
	BACKLIGHT = backlight * cloud_shade;
	ROUGHNESS = 0.94;
	SPECULAR = 0.18;
}
