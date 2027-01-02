shader_type canvas_item;
// Makes flat paint look cut deep into the tile: the light comes from the top left, so that side of
// each groove is in shade and the opposite side catches the light.

uniform vec3 ivory : source_color;
uniform sampler2D art : filter_linear;
uniform vec2 step_size;  // one finished pixel
uniform float wear = 0.0;  // paint rubbed off by years of play, 0 to 1
uniform float cut = 1.0;  // how deep it's cut: 0 is only painted on
uniform float keep_red = 0.0;  // how much less red paint wears, so it can still be seen
uniform vec4 windows[4];  // left, top, right, bottom of places painted all over, even where they're as pale as the tile
uniform float wet = 0.0;  // how uneven the paint is, like thin watercolor, 0 to 1

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(grain(i), grain(i + vec2(1.0, 0.0)), f.x), mix(grain(i + vec2(0.0, 1.0)), grain(i + 1.0), f.x), f.y);
}

// How much paint is gone here: chips, thicker in some areas, plus fine scratches.
float worn(vec2 p) {
	float chips = noise(p / 13.0) * 0.45 + noise(p / 5.0) * 0.35 + noise(p / 2.0) * 0.2;
	chips += (noise(p / 70.0) - 0.5) * 0.35;
	float gone = smoothstep(0.0, 0.07, chips - mix(0.80, 0.52, wear));
	vec2 along = mat2(vec2(0.82, 0.57), vec2(-0.57, 0.82)) * p;
	float scratch = smoothstep(0.88, 0.95, noise(along / vec2(2.2, 90.0)) * 0.8 + noise(along / vec2(9.0, 30.0)) * 0.3);
	return max(gone, scratch * min(wear * 1.4, 1.0));
}

float paint(vec2 uv) {
	for (int i = 0; i < 4; i++) {
		if (uv.x > windows[i].x && uv.y > windows[i].y && uv.x < windows[i].z && uv.y < windows[i].w) {
			return 1.0;
		}
	}
	return smoothstep(0.02, 0.35, distance(texture(art, uv).rgb, ivory));
}

// How bare the tile is a little way off, averaged over a few distances in pixels.
float bare(vec2 uv, vec2 way, float reach) {
	float sum = 0.0;
	for (int i = 1; i <= 4; i++) {
		sum += 1.0 - paint(uv + way * step_size * reach * float(i) / 4.0);
	}
	return sum / 4.0;
}

void fragment() {
	vec3 color = texture(art, UV).rgb;
	float here = paint(UV);
	if (wet > 0.0) {  // pools dark in some places, and is almost dry in others
		vec2 w = UV / step_size;
		float pool = noise(w / 26.0) * 0.6 + noise(w / 9.0) * 0.3 + noise(w / 2.5) * 0.1;
		color = mix(color, ivory * 0.97, here * wet * smoothstep(0.45, 0.85, pool) * 0.75);
		color *= 1.0 - here * wet * 0.35 * smoothstep(0.55, 0.2, pool);
	}
	if (wear > 0.0) {
		vec2 p = UV / step_size;
		float red = smoothstep(0.25, 0.5, color.r - max(color.g, color.b));
		color = mix(color, ivory * 0.94, here * (0.10 + 0.16 * noise(p / 22.0)) * wear * (1.0 - keep_red * red));  // faded
		color = mix(color, ivory * 0.95, here * worn(p) * 0.93 * (1.0 - keep_red * red));
	}
	vec2 light = vec2(-0.7, -0.7);  // toward it
	float wall = bare(UV, light, 7.0);  // the near wall throws its shadow across the groove
	float far_wall = bare(UV, -light, 3.5);  // and the far one catches the light
	color *= 1.0 - here * (0.66 * wall + 0.01) * cut;
	color = mix(color, vec3(1.0), here * far_wall * (1.0 - wall) * 0.38 * cut);
	float lip = (1.0 - here) * (1.0 - bare(UV, light, 4.0));  // the rim beyond the far wall
	float brow = (1.0 - here) * (1.0 - bare(UV, -light, 3.0));  // the rim before the near one
	color = mix(color, vec3(1.0), clamp(lip * 1.1, 0.0, 0.9) * cut);
	color *= 1.0 - brow * 0.16 * cut;
	COLOR = vec4(color, 1.0);
}
