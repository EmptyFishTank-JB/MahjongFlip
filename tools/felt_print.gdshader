shader_type canvas_item;
// Felt with a print worked into its fibers, lit softly from above.
uniform sampler2D art : filter_linear;
uniform vec3 cloth : source_color;
uniform vec2 size;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// Short hairs lying every which way.
float hairs(vec2 p) {
	float sum = 0.0;
	for (int i = 0; i < 5; i++) {
		float a = float(i) * 1.27 + 0.4;
		mat2 turn = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		vec2 q = turn * (p + noise(p * 0.5 + float(i) * 9.0) * 0.8);
		sum += noise(q * vec2(1.2, 7.5) + float(i) * 31.0);
	}
	return sum / 5.0;
}
void fragment() {
	vec2 at = UV * size;
	float fuzz = hairs(at);
	float clump = noise(at / 9.0) * 0.6 + noise(at / 3.1 + 7.0) * 0.4;
	vec2 pull = (vec2(noise(at * 2.3), noise(at * 2.3 + 40.0)) - 0.5) * 0.26;  // ink creeps along the hairs
	vec4 print = texture(art, (at + pull) / size);
	vec3 ink = print.rgb / max(print.a, 0.01);
	float hold = print.a * (0.93 - 0.30 * smoothstep(0.55, 0.72, fuzz) - 0.12 * smoothstep(0.55, 0.8, clump));
	vec3 color = mix(cloth, ink, clamp(hold, 0.0, 1.0));
	color *= 0.74 + 0.52 * fuzz;
	color *= 0.94 + 0.12 * clump;
	vec2 away = (UV - 0.5) * vec2(1.0, 1.0);
	color *= 1.12 - 0.62 * dot(away, away);
	COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}
