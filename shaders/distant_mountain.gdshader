shader_type spatial;
render_mode diffuse_burley, specular_disabled;

// AAA 3D Distant Mountain & Midground Foothills Shader (Android GLES3):
// - Uses unified global fog & real DirectionalLight3D lighting (NO fog_disabled inversion!)
// - Samples 1024x1024 hydraulic-erosion baked normal map + splat/flow map for crisp ravines on low-poly mesh
// - Supports both Layer 3 Eroded Stratovolcano (use_baked_maps = true) and Layer 2 Midground Hills (false)
uniform bool use_baked_maps = true;
uniform sampler2D normal_map_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D splat_tex : filter_linear_mipmap, repeat_disable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;

uniform float normal_strength : hint_range(0.0, 2.0) = 1.15;
uniform vec3 forest_color : source_color = vec3(0.11, 0.21, 0.10);
uniform vec3 highland_grass_color : source_color = vec3(0.18, 0.25, 0.12);
uniform vec3 rock_color : source_color = vec3(0.24, 0.26, 0.29);
uniform float detail_scale = 22.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 d_uv = UV * detail_scale;
	float r_det = dot(texture(rock_tex, d_uv * 1.15).rgb, vec3(0.333));
	float f_det = dot(texture(forest_tex, d_uv * 1.45).rgb, vec3(0.333));

	vec3 col_for = mix(forest_color, highland_grass_color, smoothstep(0.35, 0.78, f_det)) * (0.78 + 0.44 * f_det);
	vec3 col_rock = rock_color * (0.76 + 0.48 * r_det);

	if (use_baked_maps) {
		vec3 splat = texture(splat_tex, UV).rgb;
		float rock_m = splat.r;
		float gully_ao = splat.b;
		ALBEDO = mix(col_for, col_rock, rock_m) * mix(0.62, 1.0, gully_ao);
		NORMAL_MAP = texture(normal_map_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
		AO = mix(0.45, 1.0, gully_ao);
		AO_LIGHT_AFFECT = 0.60;
	} else {
		float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
		float rock_m = smoothstep(0.32, 0.65, slope);
		float macro_v = 0.86 + 0.14 * sin(v_world_pos.x * 0.032 + cos(v_world_pos.z * 0.028) * 1.5);
		ALBEDO = mix(col_for, col_rock, rock_m) * macro_v;
		AO = 0.85;
	}
	ROUGHNESS = 0.96;
}
