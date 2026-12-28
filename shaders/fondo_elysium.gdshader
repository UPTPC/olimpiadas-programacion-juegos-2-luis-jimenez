shader_type canvas_item;

uniform vec4 color_top : source_color = vec4(0.078, 0.102, 0.133, 1.0);
uniform vec4 color_bottom : source_color = vec4(0.051, 0.067, 0.090, 1.0);
uniform vec4 color_glow : source_color = vec4(0.180, 0.560, 0.820, 1.0);
uniform float glow_strength = 0.14;

void fragment() {
	vec2 uv = UV;
	// Gradiente vertical plano y sedoso (#141a22 -> #0d1117)
	vec3 col = mix(color_top.rgb, color_bottom.rgb, smoothstep(0.0, 1.0, uv.y));
	// Sutil resplandor radial central cian-azul detrás del logo
	float dist = length((uv - vec2(0.5, 0.25)) * vec2(1.0, 1.7));
	float glow = exp(-dist * dist * 3.8) * glow_strength;
	col += color_glow.rgb * glow;
	COLOR = vec4(col, 1.0);
}
