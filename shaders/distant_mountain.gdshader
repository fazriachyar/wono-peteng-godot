shader_type spatial;
render_mode diffuse_burley, specular_disabled, fog_disabled;

// Photorealistic Distant Tropical Mountain Shader (Gunung Sela):
// - fog_disabled prevents global fog from washing the peak into a flat white dome
// - Triplanar cliff rock on steep faces + lush dark highland forest on gentler slopes
// - Controlled atmospheric blue-teal aerial perspective matching real Indonesian mountains
uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 haze_color : source_color = vec3(0.46, 0.58, 0.68);
uniform float haze_strength : hint_range(0.0, 1.0) = 0.44;
uniform float is_daytime : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv_rock = v_world_pos.xz * 0.035 + vec2(0.0, v_world_pos.y * 0.045);
	vec2 uv_for = v_world_pos.xz * 0.045;
	vec3 rock_c = texture(rock_tex, uv_rock).rgb * vec3(0.56, 0.58, 0.60);
	vec3 for_c = texture(forest_tex, uv_for).rgb * vec3(0.32, 0.48, 0.28);

	// Steep ridges & upper crags expose dark volcanic rock; lower slopes stay lush forest green
	float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
	float height_t = clamp(v_world_pos.y / 68.0, 0.0, 1.0);
	float rock_mask = clamp(smoothstep(0.28, 0.62, slope) + smoothstep(0.68, 0.95, height_t) * 0.55, 0.0, 1.0);

	// Subtle macro shadow variation across mountain ridges
	float macro_v = 0.84 + 0.16 * sin(v_world_pos.x * 0.055 + v_world_pos.z * 0.035);
	vec3 surf = mix(for_c, rock_c, rock_mask) * macro_v;

	// Atmospheric aerial perspective (deeper blue-teal haze at distance & base, crisp peak silhouette)
	float dist_t = clamp((v_world_pos.z - 200.0) / 130.0, 0.0, 1.0);
	float aerial = clamp(haze_strength * (0.65 + 0.35 * dist_t) * (1.0 - height_t * 0.22), 0.0, 0.72);
	vec3 day_haze = haze_color * mix(0.18, 1.0, is_daytime);
	vec3 final_col = mix(surf * mix(0.22, 1.0, is_daytime), day_haze, aerial);

	ALBEDO = final_col;
	ROUGHNESS = 0.96;
}
