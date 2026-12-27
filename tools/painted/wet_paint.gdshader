shader_type canvas_item;
// Lays a wash layer and an ink layer on paper as real paint would dry.
uniform sampler2D wash : filter_linear;
uniform sampler2D ink : filter_linear;
uniform sampler2D ground : filter_linear;  // the paper or silk
uniform vec2 size = vec2(190.0, 250.0);
uniform float salt = 0.0;
uniform vec4 keep = vec4(-1e4, -1e4, 1e4, 1e4);  // beyond this the paint runs out, with a wet edge
uniform vec2 cell = vec2(0.0);  // for sheets of tile faces: every cell has its own soft edge and clear corners
uniform bool corners = true;
uniform float wet = 1.0;  // how unevenly the colour dries
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7)) + salt) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.3 + noise(p * 4.3 + 3.0) * 0.15; }
vec4 soak(vec2 at, float reach) {  // the wash, spread by the water
	vec4 sum = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		float a = float(i) * 2.4;
		vec4 c = texture(wash, (at + vec2(cos(a), sin(a)) * reach * sqrt(float(i) / 15.0)) / size);
		sum += c;  // the view's colours already come multiplied by how much they cover
	}
	return sum / 16.0;
}
void fragment() {
	vec2 at = UV * size;
	vec2 drift = vec2(cloud(at / 7.0) - 0.5, cloud(at / 7.0 + 40.0) - 0.5) * 2.6;
	vec3 paper = texture(ground, UV).rgb;
	vec4 near = soak(at + drift * 0.45, 0.55);
	vec4 wide = soak(at + drift, 3.2);
	vec3 pigment = near.rgb / max(near.a, 0.001);
	float strength = 1.0 - min(min(pigment.r, pigment.g), pigment.b);  // pale paint moves less
	float pool = cloud(at / vec2(13.0, 24.0));
	float amount = near.a * mix(1.0, 0.42 + 0.95 * smoothstep(0.25, 0.75, pool), smoothstep(0.1, 0.5, strength) * wet);
	amount += near.a * strength * 0.55 * smoothstep(0.93, 0.55, wide.a);  // dries darker at its rim
	amount *= 1.0 - 0.16 * noise(at * 3.0) * strength;  // grain of the paper
	vec3 color = paper * pow(max(pigment / max(paper, vec3(0.01)), vec3(0.004)), vec3(amount));
	color = mix(color, min(color, paper), 1.0 - near.a);
	color = mix(paper, color, smoothstep(0.0, 0.5, near.a));
	color *= mix(vec3(1.0), vec3(1.0) - (vec3(1.0) - pigment) * 0.4, wide.a * (1.0 - near.a) * 0.45);  // bleeds a little past the edge
	vec2 pen = at + drift * 0.28;
	vec4 line = texture(ink, pen / size);
	vec4 bled = vec4(0.0);
	float spread = 0.25 + 0.75 * cloud(at / 3.0 + 21.0);
	for (int i = 0; i < 10; i++) {
		float a = float(i) * 2.4;
		bled += texture(ink, (pen + vec2(cos(a), sin(a)) * spread * sqrt(float(i + 1) / 10.0)) / size);
	}
	line = mix(line, bled / 10.0, 0.42);
	vec3 mark = line.rgb + (1.0 - line.a);
	float dark = 1.0 - max(max(mark.r, mark.g), mark.b);
	mark = mix(mark, pigment * 0.5, dark * 0.34 * near.a);
	float dry = smoothstep(0.25, 0.6, cloud(at * vec2(0.55, 0.35) + 9.0) + 0.25);
	color *= mix(vec3(1.0), mark, 0.55 + 0.45 * dry);
	vec2 here = cell.x > 0.0 ? mod(at, cell) - cell * 0.5 : at;
	vec2 room = min(here - keep.xy, keep.zw - here);
	if (cell.x > 0.0 && corners) {
		float number = floor(at.y / cell.y) * 8.0 + floor(at.x / cell.x);
		vec2 left = number > 37.5 ? vec2(-24.0, -32.0) : vec2(-4.0, -17.0);
		vec2 right = number > 37.5 ? vec2(-2.0, -32.0) : vec2(23.0, -32.0);
		if (number > 33.5) {
			room.x = min(room.x, max(here.x - left.x, here.y - left.y));
			room.x = min(room.x, max(right.x - here.x, here.y - right.y));
		} else if (number > 17.5) {
			room.x = min(room.x, max(here.x + 25.0, here.y + 32.0));
		}
	}
	float inside = smoothstep(0.0, 5.0, min(room.x, room.y) + (cloud(at / 5.0) - 0.5) * 7.0);
	COLOR = vec4(mix(paper, color, inside), 1.0);
}
