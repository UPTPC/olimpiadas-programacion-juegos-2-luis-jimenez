shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

uniform float curvature : hint_range(0.0, 0.25) = 0.05;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.002;
uniform float scanline_count : hint_range(100.0, 1000.0) = 320.0;
uniform float scanline_intensity : hint_range(0.0, 0.5) = 0.14;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.35;
uniform float vignette_smoothness : hint_range(0.1, 1.0) = 0.45;
uniform float flicker_intensity : hint_range(0.0, 0.1) = 0.015;
uniform float noise_intensity : hint_range(0.0, 0.1) = 0.02;

vec2 apply_curvature(vec2 uv) {
	vec2 centered_uv = uv * 2.0 - 1.0;
	centered_uv += centered_uv * dot(centered_uv, centered_uv) * curvature;
	return centered_uv * 0.5 + 0.5;
}

float random_noise(vec2 uv) {
	return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	// 1. Curvatura de Pantalla (Barrel Distortion)
	vec2 uv = apply_curvature(SCREEN_UV);

	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		// 2. Aberración Cromática (omite lecturas extra si está desactivada)
		vec3 color;
		if (chromatic_aberration > 0.00001) {
			vec2 centered_uv = uv * 2.0 - 1.0;
			float aberration_offset = chromatic_aberration * dot(centered_uv, centered_uv);
			float r = texture(screen_texture, vec2(uv.x - aberration_offset, uv.y)).r;
			float g = texture(screen_texture, uv).g;
			float b = texture(screen_texture, vec2(uv.x + aberration_offset, uv.y)).b;
			color = vec3(r, g, b);
		} else {
			color = texture(screen_texture, uv).rgb;
		}

		// 3. Scanlines
		float scanline = sin(uv.y * scanline_count * PI * 2.0);
		float scanline_mask = 1.0 - (scanline * 0.5 + 0.5) * scanline_intensity;

		// 4. Viñeta
		float dist = length(uv - vec2(0.5)) * 1.41421356;
		float vignette = smoothstep(1.0, 1.0 - vignette_smoothness, dist);
		vignette = mix(1.0 - vignette_intensity, 1.0, vignette);

		// 5. Parpadeo (Flicker) solo si está activo
		float flicker = 1.0;
		if (flicker_intensity > 0.00001) {
			flicker = 1.0 - flicker_intensity * (0.5 + 0.5 * sin(TIME * 38.0));
		}

		// 6. Ruido / Estática solo si está activo
		float noise = 0.0;
		if (noise_intensity > 0.00001) {
			noise = (random_noise(uv + fract(TIME)) - 0.5) * 2.0 * noise_intensity;
		}

		vec3 final_color = color * scanline_mask * vignette * flicker + noise;
		COLOR = vec4(clamp(final_color, 0.0, 1.0), 1.0);
	}
}
