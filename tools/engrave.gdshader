shader_type canvas_item;
// Makes flat paint look carved: the light comes from the top left, so that side of
// each groove is in shade and the opposite side catches the light.

uniform vec3 ivory : source_color;
uniform sampler2D art : filter_linear;
uniform vec2 step_size;  // one finished pixel

float paint(vec2 uv) {
	return smoothstep(0.02, 0.35, distance(texture(art, uv).rgb, ivory));
}

float slope(vec2 uv, float reach) {
	vec2 d = step_size * reach;
	return paint(uv + d) - paint(uv - d);
}

void fragment() {
	vec3 color = texture(art, UV).rgb;
	float here = paint(UV);
	float edge = slope(UV, 1.3) * 0.6 + slope(UV, 2.6) * 0.4;
	float shade = max(edge, 0.0);
	float shine = max(-edge, 0.0);
	color *= 1.0 - shade * mix(0.10, 0.42, here);
	color = mix(color, vec3(1.0), shine * mix(0.55, 0.34, here));
	COLOR = vec4(color, 1.0);
}
