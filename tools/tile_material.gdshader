shader_type canvas_item;
// Seamless materials for the tiles themselves, in full color.
uniform int kind = 0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p, vec2 period) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(mod(i, period)), hash(mod(i + vec2(1, 0), period)), f.x),
			mix(hash(mod(i + vec2(0, 1), period)), hash(mod(i + vec2(1, 1), period)), f.x), f.y);
}

float layers(vec2 uv, vec2 period) {
	return noise(uv * period, period) * 0.5 + noise(uv * period * 2.0, period * 2.0) * 0.3 + noise(uv * period * 4.0, period * 4.0) * 0.2;
}

// Long grain running down the tile, bent by slow waves.
float grain(vec2 uv, float rings) {
	float bend = noise(uv * vec2(2.0, 1.0), vec2(2.0, 1.0)) * 0.16 + noise(uv * vec2(4.0, 2.0), vec2(4.0, 2.0)) * 0.03;
	float ring = fract((uv.x + bend) * rings);
	return smoothstep(0.0, 0.75, ring) * (1.0 - smoothstep(0.86, 1.0, ring));
}

// How far it is to the nearest crack, in a net of `many` pieces across.
float cracks(vec2 uv, float many) {
	vec2 p = uv * many;
	vec2 home = floor(p);
	vec2 f = p - home;
	vec2 near_cell = vec2(0.0);
	vec2 near_way = vec2(0.0);
	float least = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 id = mod(home + g, many);
			vec2 way = g + vec2(hash(id), hash(id + 31.0)) - f;
			if (dot(way, way) < least) {
				least = dot(way, way);
				near_way = way;
				near_cell = g;
			}
		}
	}
	float edge = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 g = near_cell + vec2(float(x), float(y));
			vec2 id = mod(home + g, many);
			vec2 way = g + vec2(hash(id), hash(id + 31.0)) - f;
			vec2 apart = way - near_way;
			if (dot(apart, apart) > 0.0001) {
				edge = min(edge, dot(0.5 * (near_way + way), normalize(apart)));
			}
		}
	}
	return edge;
}

void fragment() {
	vec3 c = vec3(1.0);
	float fine = noise(UV * vec2(128.0, 6.0), vec2(128.0, 6.0));
	if (kind == 0) {  // bone: warm, with short dark pores along its length
		float pores = smoothstep(0.78, 0.95, noise(UV * vec2(110.0, 14.0), vec2(110.0, 14.0)));
		c = mix(vec3(0.95, 0.90, 0.78), vec3(0.90, 0.83, 0.68), layers(UV, vec2(4.0, 2.0)));
		c *= 1.0 - 0.13 * pores - 0.05 * fine;
	} else if (kind == 1) {  // maple
		c = mix(vec3(0.93, 0.80, 0.60), vec3(0.84, 0.67, 0.44), grain(UV, 6.0) * 0.8);
		c *= 0.95 + 0.07 * fine;
	} else if (kind == 2) {  // cherry
		c = mix(vec3(0.84, 0.60, 0.42), vec3(0.70, 0.44, 0.28), grain(UV, 5.0) * 0.8);
		c *= 0.94 + 0.09 * fine;
	} else if (kind == 3) {  // marble
		float cloud = layers(UV, vec2(3.0));
		float course = layers(UV + 0.13 * layers(UV.yx, vec2(4.0)), vec2(2.0)) - 0.52;
		float slope = length(vec2(dFdx(course), dFdy(course))) + 0.0004;  // an even width, with no dark pools
		float vein = (1.0 - smoothstep(0.0, 6.0, abs(course) / slope)) * (0.5 + 0.7 * cloud);
		float thin = 1.0 - smoothstep(0.0, 0.02, abs(layers(UV.yx + 0.7, vec2(3.0)) - 0.46));
		c = mix(vec3(0.96, 0.96, 0.95), vec3(0.87, 0.88, 0.89), cloud) - 0.15 * vein - 0.10 * thin;
	} else if (kind == 4) {  // bamboo: straight fibers and one joint
		float strip = floor(UV.x * 7.0);
		float fiber = noise(UV * vec2(90.0, 3.0), vec2(90.0, 3.0));
		c = mix(vec3(0.86, 0.69, 0.40), vec3(0.72, 0.52, 0.26), fiber * 0.75 + 0.25 * hash(vec2(strip, 1.0)));
		c *= 1.0 - 0.18 * smoothstep(0.44, 0.49, abs(fract(UV.x * 7.0) - 0.5));
		float joint = abs(UV.y - 0.30 - 0.01 * hash(vec2(strip, 4.0)));
		c *= 1.0 - 0.30 * (1.0 - smoothstep(0.004, 0.016, joint));
	} else if (kind == 6) {  // bone a century old: stained, with dark pores in patches
		float stain = layers(UV, vec2(5.0, 2.0));
		c = mix(vec3(0.955, 0.915, 0.825), vec3(0.86, 0.75, 0.55), smoothstep(0.42, 0.80, stain));
		float pores = smoothstep(0.80, 0.93, noise(UV * vec2(84.0, 17.0), vec2(84.0, 17.0)));
		float patches = smoothstep(0.40, 0.66, layers(UV + 0.37, vec2(3.0, 2.0)));
		c = mix(c, vec3(0.30, 0.21, 0.13), pores * (0.18 + 0.72 * patches));
		c *= 1.0 - 0.05 * fine;
	} else if (kind == 7) {  // butterscotch resin: soft swirls
		float swirl = layers(UV + 0.10 * layers(UV.yx, vec2(3.0)), vec2(3.0));
		c = mix(vec3(0.955, 0.745, 0.44), vec3(0.885, 0.625, 0.29), smoothstep(0.30, 0.75, swirl));
		c = mix(c, vec3(0.975, 0.82, 0.56), 0.4 * smoothstep(0.55, 0.75, layers(UV.yx + 0.5, vec2(4.0))));
	} else if (kind == 8) {  // rice paper: long pale fibers and flecks of gold leaf
		c = mix(vec3(0.968, 0.940, 0.870), vec3(0.925, 0.880, 0.780), layers(UV, vec2(4.0)));
		float hair = smoothstep(0.80, 0.94, noise(UV * vec2(70.0, 9.0), vec2(70.0, 9.0))) + smoothstep(0.82, 0.95, noise(UV * vec2(8.0, 64.0) + 3.0, vec2(8.0, 64.0)));
		c *= 1.0 - 0.07 * hair;
		for (int k = 0; k < 2; k++) {
			float many = k == 0 ? 13.0 : 29.0;
			vec2 p = UV * many;
			vec2 i = mod(floor(p), many) + float(k) * 50.0;
			vec2 at = fract(p) - 0.3 - 0.4 * vec2(hash(i), hash(i + 9.0));
			float turn = hash(i + 4.0) * 3.14;
			at = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * at * vec2(1.0, 1.0 + hash(i + 7.0));
			float fleck = step(k == 0 ? 0.72 : 0.8, hash(i + 2.0)) * (1.0 - smoothstep(0.10, 0.15, abs(at.x) + abs(at.y)));
			c = mix(c, mix(vec3(0.93, 0.76, 0.38), vec3(0.80, 0.58, 0.20), hash(i + 5.0)), fleck * 0.85);
		}
	} else if (kind == 9) {  // very old ivory: yellowed unevenly, its glaze gone to a fine net of cracks
		float stain = layers(UV, vec2(3.0, 2.0));
		c = mix(vec3(0.965, 0.930, 0.845), vec3(0.900, 0.825, 0.665), smoothstep(0.34, 0.78, stain));
		c *= 1.0 - 0.03 * noise(UV * vec2(6.0, 110.0), vec2(6.0, 110.0));
		vec2 bent = UV + 0.012 * (vec2(layers(UV, vec2(9.0)), layers(UV + 0.4, vec2(9.0))) - 0.5);
		float old = smoothstep(0.30, 0.68, layers(UV + 0.21, vec2(4.0)));  // more in some places than others
		float wide_net = 1.0 - smoothstep(0.012, 0.062, cracks(bent, 17.0));
		float fine_net = 1.0 - smoothstep(0.02, 0.13, cracks(bent + 0.37, 46.0));
		c = mix(c, vec3(0.50, 0.36, 0.21), wide_net * (0.10 + 0.26 * old));
		c = mix(c, vec3(0.56, 0.42, 0.26), fine_net * (0.04 + 0.24 * old));
	} else if (kind == 10) {  // black lacquer: deep, a little warm, with a few grains of gold sunk in it
		c = mix(vec3(0.105, 0.088, 0.090), vec3(0.150, 0.122, 0.120), layers(UV, vec2(3.0, 2.0)));
		vec2 grains = UV * 128.0;
		float grain = step(0.9965, hash(floor(grains))) * smoothstep(0.5, 0.2, distance(fract(grains), vec2(0.5)));
		c = mix(c, vec3(0.62, 0.43, 0.17), grain * 0.55);
	} else if (kind == 11) {  // milk glass: nearly white, with the faintest clouds of pink
		c = mix(vec3(0.995, 0.985, 0.980), vec3(0.985, 0.950, 0.952), smoothstep(0.35, 0.75, layers(UV, vec2(3.0, 2.0))));
	} else if (kind == 12) {  // the same glass with a drop of rose stirred in
		c = mix(vec3(1.0, 0.900, 0.915), vec3(0.990, 0.800, 0.840), smoothstep(0.30, 0.78, layers(UV, vec2(3.0, 2.0))));
	} else if (kind == 13) {  // midnight: deep blue with a breath of violet, and a few far stars
		c = mix(vec3(0.055, 0.062, 0.205), vec3(0.120, 0.085, 0.290), layers(UV, vec2(3.0, 2.0)));
		vec2 stars = UV * 110.0;
		float star = step(0.9955, hash(floor(stars))) * smoothstep(0.45, 0.1, distance(fract(stars), vec2(0.5)));
		c = mix(c, vec3(0.70, 0.74, 0.95), star * 0.6);
	} else if (kind == 14) {  // casino felt: short hairs lying every which way
		float fuzz = 0.0;
		for (int i = 0; i < 4; i++) {
			vec2 way = vec2[](vec2(9.0, 70.0), vec2(70.0, 9.0), vec2(40.0, 52.0), vec2(52.0, 36.0))[i];
			fuzz += layers(UV + float(i) * 0.17, way) * 0.25;
		}
		c = vec3(0.055, 0.370, 0.235) * (0.62 + 0.76 * fuzz);
	} else if (kind == 15) {  // the linen finish of a playing card: fine threads pressed in both ways
		vec2 cross_way = vec2(UV.x + UV.y, UV.x - UV.y) * 40.0;
		vec2 dent = abs(fract(cross_way) - 0.5) * 2.0;  // 1 on the lines
		vec2 lines = smoothstep(vec2(0.50), vec2(0.95), dent);
		vec2 next = smoothstep(vec2(0.50), vec2(0.95), abs(fract(cross_way - 0.16) - 0.5) * 2.0);
		c = vec3(0.990, 0.975, 0.935);
		c *= 1.0 - 0.085 * max(lines.x, lines.y);
		c += 0.05 * max(next.x, next.y) * (1.0 - max(lines.x, lines.y));
		c *= 0.985 + 0.03 * layers(UV, vec2(3.0, 2.0));
	} else {  // rosewood
		c = mix(vec3(0.42, 0.17, 0.11), vec3(0.22, 0.07, 0.05), grain(UV, 9.0));
		c *= 0.88 + 0.22 * fine;
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
