shader_type canvas_item;
render_mode blend_disabled;
// Turns flat art into gold, white and red on black lacquer. Solid paint stands a little
// proud and catches the light; half-clear paint becomes sprinkled dust. Clear where bare.
uniform sampler2D art : filter_linear;
uniform sampler2D marks : filter_linear;  // the corner marks, always solid
uniform vec2 size;
uniform vec2 cell = vec2(95.0, 125.0);
uniform vec2 keep = vec2(39.8, 53.0);
uniform bool corners = true;
uniform float wear = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.3 + noise(p * 4.3 + 3.0) * 0.15; }
float worn(vec2 p) {
	float chips = noise(p / 4.9) * 0.45 + noise(p / 1.9) * 0.35 + noise(p / 0.75) * 0.2;
	chips += (noise(p / 26.0) - 0.5) * 0.35;
	float gone = smoothstep(0.0, 0.07, chips - mix(0.80, 0.54, wear));
	vec2 along = mat2(vec2(0.82, 0.57), vec2(-0.57, 0.82)) * p;
	float scratch = smoothstep(0.88, 0.95, noise(along / vec2(0.8, 34.0)) * 0.8 + noise(along / vec2(3.4, 11.0)) * 0.3);
	return max(gone, scratch * min(wear * 1.4, 1.0));
}
float room(vec2 at) {  // how far inside this tile's own picture
	vec2 here = mod(at, cell) - cell * 0.5;
	vec2 left_over = keep - abs(here);
	float in_x = left_over.x;
	if (corners) {
		float number = floor(at.y / cell.y) * 8.0 + floor(at.x / cell.x);
		vec2 left = number > 37.5 ? vec2(-24.0, -31.0) : vec2(-6.0, -18.0);
		vec2 right = number > 37.5 ? vec2(-4.0, -31.0) : vec2(23.0, -31.0);
		if (number > 33.5) {
			in_x = min(in_x, max(here.x - left.x, here.y - left.y));
			in_x = min(in_x, max(right.x - here.x, here.y - right.y));
		} else {
			in_x = min(in_x, max(here.x + 25.0, here.y + 31.0));
		}
	}
	return smoothstep(0.0, 3.5, min(in_x, left_over.y) + (cloud(at / 4.0) - 0.5) * 3.0);
}
float thick(vec2 at) { return smoothstep(0.80, 0.97, texture(art, at / size).a * room(at)) + texture(marks, at / size).a; }
void fragment() {
	vec2 at = UV * size;
	vec2 pen = at + (vec2(cloud(at / 2.2), cloud(at / 2.2 + 31.0)) - 0.5) * 0.8;
	vec4 paint = texture(art, pen / size);
	vec3 color = paint.rgb / max(paint.a, 0.01);
	float amount = paint.a * room(at);
	vec2 grid = at / 0.62;
	vec2 id = floor(grid);
	vec2 off = vec2(hash(id + 3.0), hash(id + 17.0)) * 0.5 + 0.25;
	float speck = smoothstep(0.52, 0.30, distance(fract(grid), off) / (0.55 + 0.75 * hash(id + 41.0))) * step(hash(id + 9.0), amount * 1.15) * step(0.004, amount);  // none where bare
	float solid = smoothstep(0.80, 0.97, amount);
	float gold = smoothstep(0.12, 0.3, color.g - color.b) ;
	color = mix(color, color * mix(0.74, 1.22, cloud(at / 5.0)), mix(0.35, 1.0, gold));
	color = mix(color, vec3(1.0, 0.94, 0.72), gold * step(0.90, hash(id + 77.0)) * 0.5 * smoothstep(0.5, 0.2, distance(fract(grid), off)));  // brighter grains
	color *= mix(1.0, 0.80 + 0.5 * hash(id + 5.0), (1.0 - solid));
	vec4 sign = texture(marks, UV);
	color = mix(color, sign.rgb / max(sign.a, 0.01), step(0.02, sign.a));
	float cover = max(max(solid, speck * (1.0 - solid)), sign.a);
	vec2 light = vec2(0.32, 0.32);
	float slope = thick(at + light) - thick(at - light);
	color *= 1.0 + clamp(slope, -0.6, 0.6) * 0.75;
	if (wear > 0.0) {
		float red = smoothstep(0.25, 0.5, color.r - max(color.g, color.b));
		float hold = 1.0 - 0.5 * red;
		cover *= 1.0 - worn(at) * 0.93 * hold;
		color *= 1.0 - 0.16 * wear * hold * noise(at / 8.0);
	}
	COLOR = vec4(clamp(color, 0.0, 1.0), cover);
}
