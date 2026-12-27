shader_type canvas_item;
// Seamless materials for the tiles themselves, in full colour.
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
	} else if (kind == 4) {  // bamboo: straight fibres and one joint
		float strip = floor(UV.x * 7.0);
		float fibre = noise(UV * vec2(90.0, 3.0), vec2(90.0, 3.0));
		c = mix(vec3(0.86, 0.69, 0.40), vec3(0.72, 0.52, 0.26), fibre * 0.75 + 0.25 * hash(vec2(strip, 1.0)));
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
	} else {  // rosewood
		c = mix(vec3(0.42, 0.17, 0.11), vec3(0.22, 0.07, 0.05), grain(UV, 9.0));
		c *= 0.88 + 0.22 * fine;
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
