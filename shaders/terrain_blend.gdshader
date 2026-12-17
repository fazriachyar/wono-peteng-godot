shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Anti-tiling dual-scale rotated terrain shader (GLES3 mobile-friendly).
// Eliminates visible grid repetition by blending two differently scaled & rotated UV layers
// with organic macro variation + smooth splatting between forest floor, muddy trail, and moss.
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D trail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_scale : hint_range(0.05, 1.0) = 0.24;
uniform float macro_scale : hint_range(0.02, 0.5) = 0.075;
uniform float roughness_base : hint_range(0.5, 1.0) = 0.92;

varying vec3 v_world_pos;

vec3 sample_non_repeating(sampler2D tex, vec2 world_xz) {
	vec2 uv_a = world_xz * detail_scale;
	// 37-degree rotated & offset macro layer breaks up any visible tile grid
	mat2 rot = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	vec2 uv_b = (rot * world_xz) * (detail_scale * 0.53) + vec2(3.7, 7.1);

	vec3 col_a = texture(tex, uv_a).rgb;
	vec3 col_b = texture(tex, uv_b).rgb;

	// Smooth low-frequency organic blend mask (zero extra texture fetch)
	float w = 0.5 + 0.5 * sin(world_xz.x * macro_scale * 3.1 + sin(world_xz.y * macro_scale * 2.7)) * cos(world_xz.y * macro_scale * 2.3 - world_xz.x * macro_scale * 1.4);
	return mix(col_a, col_b, smoothstep(0.20, 0.80, w));
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// COLOR channels encode splat weights: R = trail, G = moss/damp variation, B = road shoulder
	float trail_w = clamp(COLOR.r, 0.0, 1.0);
	float moss_w = clamp(COLOR.g, 0.0, 1.0);
	float road_w = clamp(COLOR.b, 0.0, 1.0);

	vec3 forest_col = sample_non_repeating(forest_tex, v_world_pos.xz);
	vec3 trail_col = sample_non_repeating(trail_tex, v_world_pos.xz);

	// Subtle macro color variation across large forest stretches (warm dry leaves vs cool damp moss)
	float macro_wave = 0.5 + 0.5 * sin(v_world_pos.x * 0.09 + cos(v_world_pos.z * 0.07)) * cos(v_world_pos.z * 0.11);
	vec3 moss_tint = vec3(0.72, 0.90, 0.64);
	vec3 dry_tint = vec3(1.04, 0.96, 0.86);
	forest_col *= mix(dry_tint, moss_tint, clamp(moss_w * 0.72 + macro_wave * 0.22, 0.0, 1.0));

	// Blend forest floor -> muddy dirt trail -> dark asphalt road shoulder
	vec3 albedo = mix(forest_col, trail_col * 1.06, trail_w);
	albedo = mix(albedo, vec3(0.16, 0.17, 0.18), road_w * 0.88);

	ALBEDO = albedo;
	ROUGHNESS = mix(roughness_base, 0.82, trail_w * 0.45);
	SPECULAR = 0.10;
}
