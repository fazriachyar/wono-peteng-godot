shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled;

// Immersive player-centered opaque grass/fern shader for mobile Tile-Based GPUs (GLES3).
// - Zero alpha discard -> preserves Early-Z rejection even with thousands of dense blades.
// - Smooth distance scale fade at ring edge (zero popping).
// - Synchronized drifting cloud shadows + gusting wind waves + warm sunlit tips.
// - Warp-coherent `low_quality` fast path (0 fragment texture fetches, no BACKLIGHT) for low-end Android GPUs.
uniform bool low_quality = false;
uniform vec4 root_color : source_color = vec4(0.10, 0.11, 0.06, 1.0);
uniform vec4 tip_color : source_color = vec4(0.18, 0.25, 0.11, 1.0);
uniform vec4 dry_tip_color : source_color = vec4(0.29, 0.26, 0.14, 1.0);
uniform float wind_strength : hint_range(0.0, 0.5) = 0.14;
uniform float wind_speed : hint_range(0.1, 4.0) = 2.15;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.92;

uniform vec3 player_pos = vec3(0.0, 0.0, 0.0);
uniform vec3 actor_pos = vec3(0.0, -100.0, 0.0);
uniform float fade_start : hint_range(4.0, 60.0) = 19.0;
uniform float fade_end : hint_range(8.0, 70.0) = 27.5;

uniform sampler2D cloud_shadow_tex : filter_linear_mipmap, repeat_enable;
uniform float cloud_shadow_strength : hint_range(0.0, 0.75) = 0.42;
uniform float cloud_shadow_scale : hint_range(0.002, 0.05) = 0.011;
uniform float cloud_speed : hint_range(0.0, 0.05) = 0.0055;

varying float v_height;
varying vec3 v_world_pos;
varying float v_dry_mix;

void vertex() {
	v_height = clamp(UV.y, 0.0, 1.0);
	vec3 world_origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;

	// Smoothly shrink blades near outer edge of player-centered grass ring (zero pop-in)
	float dist_to_player = length(world_origin.xz - player_pos.xz);
	float dist_scale = 1.0 - smoothstep(fade_start, fade_end, dist_to_player);
	VERTEX *= max(dist_scale, 0.001);

	// Gusting wind wave traveling across the forest
	float bend = v_height * v_height;
	if (low_quality) {
		float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
		VERTEX.x += sin(phase) * wind_strength * 0.75 * bend;
		v_world_pos = world_origin;
	} else {
		float gust = 0.55 + 0.45 * sin(TIME * 0.65 + world_origin.x * 0.08 + world_origin.z * 0.06);
		float phase = TIME * wind_speed + world_origin.x * 0.34 + world_origin.z * 0.26;
		float wave = sin(phase) * 0.68 + sin(phase * 1.9 + world_origin.x * 0.55) * 0.32;
		VERTEX.x += wave * wind_strength * gust * bend;
		VERTEX.z += cos(phase * 0.85) * wind_strength * 0.48 * gust * bend;
		VERTEX.y -= abs(wave) * wind_strength * 0.16 * bend;
		vec2 to_blade = world_origin.xz - actor_pos.xz;
		float ad = length(to_blade);
		if (ad < 1.40 && abs(world_origin.y - actor_pos.y) < 1.75) {
			float push = (1.0 - smoothstep(0.14, 1.40, ad)) * clamp(v_height * 1.15, 0.0, 1.0);
			vec2 push_dir = (ad > 0.001) ? (to_blade / ad) : vec2(1.0, 0.0);
			vec3 world_push = vec3(push_dir.x * 0.60, -0.32, push_dir.y * 0.60) * push;
			VERTEX += transpose(mat3(MODEL_MATRIX)) * world_push;
		}
		v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	}

	v_dry_mix = 0.5 + 0.5 * sin(world_origin.x * 0.17 + cos(world_origin.z * 0.13));
}

void fragment() {
	// Soft muted olive-meadow palette: smooth root-to-tip transition without harsh spiky contrast
	vec3 chosen_tip = mix(tip_color.rgb, dry_tip_color.rgb, v_dry_mix * 0.45);
	vec3 grad = mix(root_color.rgb, chosen_tip, smoothstep(0.0, 0.92, v_height));

	if (low_quality) {
		ALBEDO = grad * COLOR.rgb;
	} else {
		float cloud_shade = 1.0;
		if (cloud_shadow_strength > 0.001) {
			vec2 cloud_uv = v_world_pos.xz * cloud_shadow_scale + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.45);
			float cloud_sample = texture(cloud_shadow_tex, cloud_uv).r;
			cloud_shade = 1.0 - smoothstep(0.42, 0.78, cloud_sample) * cloud_shadow_strength;
		}
		ALBEDO = grad * COLOR.rgb * cloud_shade;
		BACKLIGHT = chosen_tip * 0.24 * smoothstep(0.15, 1.0, v_height) * cloud_shade;
	}
	// Strong upward terrain-normal blend makes dense grass look soft & painterly instead of spiky blades
	NORMAL = normalize(mix(vec3(0.0, 1.0, 0.0), FRONT_FACING ? NORMAL : -NORMAL, 0.18));
	AO = mix(0.62, 1.0, v_height);
	AO_LIGHT_AFFECT = 0.48;
	ROUGHNESS = max(roughness_value, 0.92);
	SPECULAR = 0.0;
}
