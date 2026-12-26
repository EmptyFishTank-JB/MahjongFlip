shader_type canvas_item;
// Seamless mat materials in grey, tinted by the mat's colour in the game.
uniform int kind = 0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p, float period) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(mod(i, period));
	float b = hash(mod(i + vec2(1, 0), period));
	float c = hash(mod(i + vec2(0, 1), period));
	float d = hash(mod(i + vec2(1, 1), period));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float cloudy(vec2 uv, float period) {
	return noise(uv * period, period) * 0.5 + noise(uv * period * 2.0, period * 2.0) * 0.3 + noise(uv * period * 4.0, period * 4.0) * 0.2;
}

// Over-under threads. `fill` is how much of each space a thread takes up.
float weave(vec2 uv, float count, float fill, float wobble, float gap) {
	vec2 p = uv * count;
	p.x += (noise(uv * vec2(1.0, 1.0) * count * 0.5 + 3.0, count * 0.5) - 0.5) * wobble;
	p.y += (noise(uv.yx * count * 0.5 + 7.0, count * 0.5) - 0.5) * wobble;
	vec2 cell = mod(floor(p), count);
	vec2 f = fract(p) - 0.5;
	vec2 wide = fill * (0.42 + 0.16 * vec2(hash(vec2(cell.x, 1.0)), hash(vec2(2.0, cell.y))));
	float warp = 1.0 - smoothstep(wide.x - 0.07, wide.x + 0.03, abs(f.x));
	float weft = 1.0 - smoothstep(wide.y - 0.07, wide.y + 0.03, abs(f.y));
	bool over = mod(cell.x + cell.y, 2.0) < 0.5;
	float a = (0.62 + 0.38 * cos(f.x / wide.x * 1.3)) * (over ? 1.0 : 0.72) * (0.84 + 0.16 * hash(vec2(cell.x, 5.0)));
	float b = (0.62 + 0.38 * cos(f.y / wide.y * 1.3)) * (over ? 0.72 : 1.0) * (0.84 + 0.16 * hash(vec2(9.0, cell.y)));
	float under = over ? mix(gap, b, weft) : mix(gap, a, warp);
	return over ? mix(under, a, warp) : mix(under, b, weft);
}

float ring(float d, float r, float w) { return 1.0 - smoothstep(w - 0.008, w + 0.008, abs(d - r)); }

void fragment() {
	float v = 1.0;
	if (kind == 0) {
		v = weave(UV, 26.0, 1.0, 0.22, 0.4) * (0.88 + 0.2 * noise(UV * 128.0, 128.0));
	} else if (kind == 1) {
		v = mix(0.72, 1.0, weave(UV, 30.0, 0.6, 0.5, 0.18));
	} else if (kind == 2) {
		v = 0.62 + 0.42 * cloudy(UV, 4.0) + 0.10 * (noise(UV * 256.0, 256.0) - 0.5);
	} else if (kind == 3) {
		// round medallions with four petals, on a small diamond ground
		vec2 g = fract(UV * 16.0) - 0.5;
		float ground = smoothstep(0.30, 0.36, abs(g.x) + abs(g.y)) * 0.10;
		float shine = 0.0;
		for (int i = 0; i < 2; i++) {
			vec2 p = fract(UV * 2.0 + (i == 0 ? vec2(0.0) : vec2(0.5))) - 0.5;
			float d = length(p);
			float around = atan(p.y, p.x);
			float flower = 0.15 + 0.045 * cos(around * 4.0);
			if (d < 0.30) { ground = 0.0; }
			shine = max(shine, ring(d, 0.275, 0.016));
			shine = max(shine, ring(d, 0.235, 0.007));
			shine = max(shine, ring(d, flower, 0.016));
			shine = max(shine, 1.0 - smoothstep(0.055, 0.065, d));
		}
		float thread = 0.96 + 0.04 * sin((UV.x + UV.y) * 6.28318 * 90.0);
		v = (0.66 + ground + 0.34 * shine) * thread;
	} else if (kind == 4) {
		vec2 p = UV * 44.0 + 0.6 * vec2(noise(UV * 16.0, 16.0), noise(UV.yx * 16.0, 16.0));
		float first = 9.0;
		float second = 9.0;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 c = floor(p) + vec2(float(x), float(y));
				vec2 m = mod(c, 44.0);
				float d = length(c + 0.15 + 0.7 * vec2(hash(m), hash(m + 40.0)) - p);
				if (d < first) { second = first; first = d; } else if (d < second) { second = d; }
			}
		}
		v = mix(0.74, 0.90, smoothstep(0.0, 0.45, second - first)) + 0.22 * (cloudy(UV, 3.0) - 0.5);
	} else {
		// rush mat: ribs, pinched by hidden threads
		float ribs = UV.y * 40.0;
		float row = mod(floor(ribs), 40.0);
		float along = UV.x * 6.0;
		float pinch = abs(fract(along) - 0.5) * 2.0;
		float across = abs(fract(ribs) - 0.5) * 2.0;
		v = (0.70 + 0.30 * sqrt(max(0.0, 1.0 - across * across))) * (0.90 + 0.10 * hash(vec2(row, 3.0)));
		v *= mix(1.0, 0.86, smoothstep(0.90, 0.98, pinch));
		v *= 0.95 + 0.10 * noise(vec2(UV.x * 16.0, UV.y * 128.0), 128.0);
	}
	COLOR = vec4(vec3(clamp(v, 0.0, 1.0)), 1.0);
}
