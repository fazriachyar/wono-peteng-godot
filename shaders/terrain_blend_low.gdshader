shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

// Ultra-light Android GLES3 terrain shader for mode HEMAT (Mali-G57 / low-end GPUs).
// 3 albedo fetches only, zero normal maps, zero cloud shadows, zero GGX specular, zero per-fragment trig.
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D trail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_scale : hint_range(0.05, 1.0) = 0.25;
uniform float rain_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec2 v_uv;
varying float v_rock_w;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_uv = wp.xz * detail_scale;
	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	v_rock_w = smoothstep(0.16, 0.42, slope) * (1.0 - clamp(COLOR.b, 0.0, 1.0)) * (1.0 - clamp(COLOR.r, 0.0, 1.0) * 0.88);
}

void fragment() {
	float trail_w = clamp(COLOR.r, 0.0, 1.0);
	float moss_w = clamp(COLOR.g, 0.0, 1.0);
	float road_w = clamp(COLOR.b, 0.0, 1.0);
	float canopy_open = clamp(COLOR.a, 0.35, 1.0);

	vec3 forest_col = texture(forest_tex, v_uv).rgb;
	vec3 trail_col = texture(trail_tex, v_uv).rgb;
	vec3 rock_col = texture(rock_tex, v_uv * 0.85).rgb;

	forest_col *= mix(vec3(1.03, 0.96, 0.88), vec3(0.76, 0.92, 0.68), moss_w * 0.68);
	forest_col *= mix(0.68, 1.04, canopy_open);

	vec3 albedo = mix(forest_col, trail_col * 1.02, trail_w);
	albedo = mix(albedo, rock_col * 0.92, v_rock_w);
	albedo = mix(albedo, vec3(0.15, 0.16, 0.17), road_w * 0.82);

	ALBEDO = albedo * mix(1.0, 0.80, rain_wetness);
}
