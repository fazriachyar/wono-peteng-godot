shader_type spatial;
render_mode diffuse_burley, specular_disabled;

// AAA 3D Distant Mountain & Midground Foothills Shader (Android GLES3):
// - Uses unified global fog & real DirectionalLight3D lighting (NO fog_disabled inversion!)
// - Samples 1024x1024 hydraulic-erosion baked normal map + splat/flow map for crisp ravines on low-poly mesh
// - Supports both Layer 3 Eroded Stratovolcano (use_baked_maps = true) and Layer 2 Midground Hills (false)
// - Layer 2 uses dual-scale world-space tropical jungle floor texture + normal map + canopy shade mottling
uniform bool use_baked_maps = true;
uniform bool use_world_floor_detail = false;
uniform sampler2D normal_map_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D splat_tex : filter_linear_mipmap, repeat_disable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D floor_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D floor_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;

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
		ROUGHNESS = 0.96;
	} else if (use_world_floor_detail) {
		// World-space dual-scale tropical jungle floor (zero UV stretching on 700m x 160m foothill mesh!)
		vec2 w_uv_micro = v_world_pos.xz * 0.145;
		vec2 w_uv_macro = v_world_pos.xz * 0.029 + vec2(0.37, 0.61);
		vec3 fl_micro = texture(floor_tex, w_uv_micro).rgb;
		vec3 fl_macro = texture(floor_tex, w_uv_macro).rgb;
		vec3 floor_col = mix(fl_micro, fl_macro * 1.08, 0.34);

		// Organic canopy shadow mottling + moss/soil variation under the treeline
		float mottle_a = sin(v_world_pos.x * 0.16 + cos(v_world_pos.z * 0.14) * 2.1);
		float mottle_b = cos(v_world_pos.x * 0.055 - v_world_pos.z * 0.062);
		float canopy_shade = mix(0.56, 1.04, clamp(0.5 + 0.32 * mottle_a + 0.24 * mottle_b, 0.0, 1.0));

		// Damp darker riverbank earth right along the sawah edge (z = 190.5..197.5)
		float shore_damp = 1.0 - smoothstep(190.5, 198.0, v_world_pos.z);
		// Distance blend toward deeper forest green on higher midground ridges (z > 245m)
		float ridge_blend = smoothstep(235.0, 315.0, v_world_pos.z);
		vec3 ridge_for = mix(floor_col * vec3(0.86, 1.05, 0.80), col_for * 0.92, ridge_blend * 0.55);

		float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
		float rock_m = smoothstep(0.24, 0.56, slope);
		vec3 w_rock = texture(rock_tex, v_world_pos.xz * 0.095).rgb * 0.58;

		vec3 base_col = mix(ridge_for, w_rock, rock_m) * canopy_shade;
		base_col *= mix(1.0, 0.68, shore_damp);
		ALBEDO = base_col;

		NORMAL_MAP = texture(floor_normal_tex, w_uv_micro).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
		AO = mix(0.58, 0.94, canopy_shade);
		AO_LIGHT_AFFECT = 0.55;
		ROUGHNESS = mix(0.95, 0.78, shore_damp);
	} else {
		float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
		float rock_m = smoothstep(0.32, 0.65, slope);
		float macro_v = 0.86 + 0.14 * sin(v_world_pos.x * 0.032 + cos(v_world_pos.z * 0.028) * 1.5);
		ALBEDO = mix(col_for, col_rock, rock_m) * macro_v;
		AO = 0.85;
		ROUGHNESS = 0.96;
	}
}
