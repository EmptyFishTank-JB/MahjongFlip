shader_type spatial;

const float SEAM = -0.07;  // the ivory is above this, the back below
const float BOTTOM = -0.29;
const float CARD = 0.19;  // how high a card cast in resin lies; any deeper and its picture slides out of sight
const vec3 IVORY = vec3(0.940, 0.896, 0.775);  // the faces' own background, as light

uniform sampler2D faces : source_color, filter_linear_mipmap_anisotropic;
uniform vec2 cell;  // column and row of this face in the sheet
uniform vec2 cells = vec2(8.0, 6.0);  // how many the sheet has
uniform vec2 size;
uniform bool flat_look = false;
uniform sampler2D body : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool veined = false;  // marble: every tile is cut from a different place
uniform bool varied = false;  // the same, but always along the grain
instance uniform vec4 cut = vec4(0.0);  // where from (x, y), which way round, how dark
uniform vec3 back : source_color = vec3(0.10, 0.50, 0.38);
// 0 plain color, 1 same as the body, 2 a material, 3 a picture under clear resin,
// 4 a picture painted on ivory or bone, 5 gold painted on black lacquer, 6 frosted glass
uniform int back_kind = 0;
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flecks : source_color, filter_linear_mipmap, repeat_enable;
uniform bool glitter = false;
uniform sampler2D back_body : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool clear_body = false;  // a card cast in clear resin, in place of the ivory
uniform bool dark = false;  // light paint laid over black lacquer
uniform bool jade = false;  // a band of jade let in all the way round

varying vec3 local;
varying vec3 facing;
varying vec3 ray;  // the way the camera looks, seen from the tile

void vertex() {
	local = VERTEX;
	facing = NORMAL;
	ray = normalize(transpose(mat3(MODEL_MATRIX)) * -INV_VIEW_MATRIX[2].xyz);
}

// Wraps a material around the tile, with its grain along the length.
vec2 wrap(vec3 at, vec3 n) {
	vec3 a = abs(n);
	vec2 uv = a.y > 0.6 ? at.xz : (a.x > a.z ? vec2(at.y + 0.4, at.z) : at.xy);
	return uv / 1.3 + 0.5;
}

// How far that moves for a small step across the tile. Textures are read with steps worked
// out like this, because where the tile bends the graphics chip's own guess can be wildly
// off, and it then reads a tiny blurred copy of the picture: dark dashes round the edge.
vec2 wrap_step(vec3 by, vec3 n) {
	vec3 a = abs(n);
	return (a.y > 0.6 ? by.xz : (a.x > a.z ? by.yz : by.xy)) / 1.3;
}

float cloud(vec2 p) {
	return sin(p.x * 5.1 + 2.0 * sin(p.y * 3.7 + 1.0)) * 0.5 + sin(p.y * 9.3 + p.x * 4.0 + 1.6 * sin(p.x * 11.0)) * 0.3;
}

float grit(vec2 p) {
	return fract(sin(dot(floor(p), vec2(127.1, 311.7))) * 43758.5453);
}

// Glass rubbed dull: light soaks in and glows, strongest near the edges.
vec3 frosted(vec3 n) {
	vec2 in_from = size * 0.5 - abs(local.xz);
	float rim = exp(-min(in_from.x, in_from.y) * 9.0);
	float deep = clamp((SEAM - local.y) / (SEAM - BOTTOM), 0.0, 1.0);
	vec3 pale = mix(back, vec3(1.0), 0.66);
	vec3 glass;
	if (n.y < -0.6) {
		float slant = local.x * 0.8 + local.z * 0.6;
		float sheen = smoothstep(-0.50, -0.22, slant) * (1.0 - smoothstep(-0.16, 0.06, slant));  // a window, blurred by the frost
		glass = mix(back * vec3(0.96, 0.86, 0.90), pale, clamp(0.10 + 0.85 * rim + 0.34 * sheen, 0.0, 1.0));
	} else {
		glass = mix(vec3(1.0, 0.93, 0.95), back, 0.12 + 0.75 * smoothstep(0.0, 0.8, deep));  // ivory shines through by the seam
		glass = mix(glass, pale, 0.55 * smoothstep(0.82, 1.0, deep));
	}
	float edge = smoothstep(0.995, 0.8, abs(n.y)) * smoothstep(0.1, 0.6, abs(n.y));
	glass = mix(glass, vec3(1.0, 0.95, 0.97), 0.55 * edge);
	return glass * (0.985 + 0.03 * grit((local.xz + local.y) * 130.0));
}

// Looks into the resin to the picture stuck on the back of the ivory.
vec3 resin(vec3 n, vec2 across, vec2 down) {
	// Rounded edges would show slivers of the picture twice, so they bend it less.
	bool top = n.y < -0.25;
	vec3 way = refract(ray, top ? normalize(vec3(n.x * 0.12, n.y, n.z * 0.12)) : n, 0.67);
	vec2 inside = size * 0.5 - 0.012;
	vec3 seen = mix(back, vec3(0.93, 0.97, 0.98), 0.5);  // light through the clear edge
	if (way.y > 0.02) {
		vec2 hit = local.xz + way.xz * (SEAM - local.y) / way.y;
		if (top && abs(hit.x) < inside.x && abs(hit.y) < inside.y) {
			seen = textureGrad(picture, vec2(-hit.x, hit.y) / size + 0.5, across, down).rgb;  // the tile turns over sideways
		} else {
			// past the edge, the wall only catches the picture's colors
			vec2 near = clamp(hit, -inside * 0.9, inside * 0.9);
			seen = mix(textureLod(picture, vec2(-near.x, near.y) / size + 0.5, 5.5).rgb, seen, 0.4);
		}
	}
	if (glitter) {
		for (int i = 0; i < 2; i++) {  // two layers hanging in the resin
			float level = mix(SEAM, BOTTOM, 0.4 + 0.45 * float(i));
			vec2 at = way.y > 0.02 ? local.xz + way.xz * (level - local.y) / way.y : vec2(local.x + local.z, local.y * 1.5);
			vec4 fleck = texture(flecks, at / size * (i == 0 ? 1.0 : 0.8) + vec2(0.37 * float(i)));
			seen = mix(seen, fleck.rgb, fleck.a);
		}
	}
	float rim = 1.0 - clamp(dot(n, -ray), 0.0, 1.0);
	float slant = local.x * 0.8 + local.z * 0.6;
	float sheen = smoothstep(-0.34, -0.30, slant) * (1.0 - smoothstep(-0.20, -0.16, slant)) + 0.6 * smoothstep(-0.13, -0.10, slant) * (1.0 - smoothstep(-0.08, -0.05, slant));
	return mix(seen, vec3(1.0), 0.03 + 0.7 * rim * rim + 0.09 * sheen * step(n.y, -0.9));
}

// Looks down into the resin to the card lying just under the top.
vec3 card(vec3 n, vec2 across, vec2 down) {
	bool top = n.y > 0.25;
	// Rounded edges would show slivers of the card twice, so they bend it less.
	vec3 way = refract(ray, top ? normalize(vec3(n.x * 0.12, n.y, n.z * 0.12)) : n, 0.67);
	vec2 inside = size * 0.5 - 0.012;
	vec3 glass = mix(vec3(0.60, 0.66, 0.68), vec3(0.80, 0.85, 0.86), smoothstep(SEAM, CARD, local.y));  // light through the clear edge
	vec3 seen = glass;
	if (way.y < -0.02 && local.y > CARD) {
		vec2 hit = local.xz + way.xz * (CARD - local.y) / way.y;
		if (top && abs(hit.x) < inside.x && abs(hit.y) < inside.y) {
			seen = textureGrad(faces, (cell + clamp(hit / size + 0.5, 0.01, 0.99)) / cells, across / cells, down / cells).rgb;
		}
	}
	if (!top) {
		seen = mix(vec3(0.95, 0.93, 0.87), seen, smoothstep(0.006, 0.014, abs(local.y - CARD)));  // the card's own edge
	}
	float rim = 1.0 - clamp(dot(n, -ray), 0.0, 1.0);
	float slant = local.x * 0.8 - local.z * 0.6;
	float sheen = smoothstep(-0.34, -0.30, slant) * (1.0 - smoothstep(-0.20, -0.16, slant)) + 0.6 * smoothstep(-0.13, -0.10, slant) * (1.0 - smoothstep(-0.08, -0.05, slant));
	return mix(seen, vec3(1.0), 0.02 + 0.6 * rim * rim + 0.07 * sheen * step(0.9, n.y));
}

void fragment() {
	vec3 n = normalize(facing);
	vec3 right_by = dFdx(local);
	vec3 down_by = dFdy(local);
	vec2 across = right_by.xz / size;
	vec2 down = down_by.xz / size;
	vec2 grain = wrap(local, n);
	vec2 grain_x = wrap_step(right_by, n);
	vec2 grain_y = wrap_step(down_by, n);
	if (veined) {
		mat2 turn = mat2(vec2(cos(cut.z), sin(cut.z)), vec2(-sin(cut.z), cos(cut.z)));
		grain = turn * grain + cut.xy;
		grain_x = turn * grain_x;
		grain_y = turn * grain_y;
	}
	if (varied) {
		grain += cut.xy;
	}
	vec3 material = textureGrad(body, grain, grain_x, grain_y).rgb;
	if (veined) {
		material = mix(material, material * material, cut.w);  // deepens the veins most
	}
	bool clear = false;
	bool polished = false;
	ALBEDO = material;
	if (clear_body && local.y >= SEAM) {
		ALBEDO = card(n, across, down);
		clear = true;
	} else if (n.y > 0.6) {
		vec2 uv = clamp(local.xz / size + 0.5, 0.01, 0.99);
		vec4 paint = textureGrad(faces, (cell + uv) / cells, across / cells, down / cells);
		ALBEDO = dark ? mix(material, paint.rgb, paint.a) : min(paint.rgb / IVORY, vec3(1.0)) * material;
		polished = dark;
	} else if (local.y < SEAM) {
		if (back_kind == 0) {
			ALBEDO = back;
		} else if (back_kind == 2) {
			ALBEDO = textureGrad(picture, wrap(local, n), wrap_step(right_by, n), wrap_step(down_by, n)).rgb;
		} else if (back_kind == 3) {
			ALBEDO = resin(n, across, down);
			clear = true;
		} else if (back_kind == 4) {
			ALBEDO = textureGrad(back_body, grain, grain_x, grain_y).rgb;
			if (n.y < -0.6) {
				vec2 uv = clamp(vec2(-local.x, local.z) / size + 0.5, 0.01, 0.99);  // the tile turns over sideways
				ALBEDO *= min(textureGrad(picture, uv, across, down).rgb / IVORY, vec3(1.0));
			}
		} else if (back_kind == 6) {
			ALBEDO = frosted(n);
			polished = true;
		} else if (back_kind == 5) {
			ALBEDO = textureGrad(back_body, grain, grain_x, grain_y).rgb;
			polished = true;
			if (n.y < -0.6) {
				vec4 paint = textureGrad(picture, clamp(vec2(-local.x, local.z) / size + 0.5, 0.01, 0.99), across, down);
				ALBEDO = mix(ALBEDO, paint.rgb, paint.a);
			}
		}
	}
	if (dark && abs(n.y) < 0.6) {  // a gold line where the front meets the back
		ALBEDO = mix(vec3(0.80, 0.53, 0.17), ALBEDO, smoothstep(0.010, 0.016, abs(local.y - SEAM)));
	}
	if (polished) {  // the rounded edges of lacquer catch the light
		ALBEDO += vec3(0.075, 0.062, 0.050) * smoothstep(0.995, 0.85, abs(n.y)) * smoothstep(0.1, 0.6, abs(n.y));
	}
	if (jade) {
		float into = 0.075 - abs(local.y + 0.08);
		if (into > 0.0 && abs(n.y) < 0.6) {
			vec2 along = vec2(local.x + local.z, local.y * 2.0) + cut.xy * 9.0;
			vec3 stone = mix(vec3(0.045, 0.27, 0.16), vec3(0.27, 0.58, 0.40), smoothstep(-0.6, 0.7, cloud(along * 1.7)));
			stone = mix(stone, vec3(0.62, 0.82, 0.68), 0.35 * smoothstep(0.45, 0.8, cloud(along * 3.1 + 5.0)));
			ALBEDO = mix(vec3(0.30, 0.19, 0.07), stone, smoothstep(0.0, 0.012, into));  // a fine line where it meets the ivory
			polished = true;
		}
	}
	ROUGHNESS = clear ? 0.12 : (polished ? 0.25 : 0.45);
	SPECULAR = clear ? 0.5 : 0.2;
	if (flat_look) {
		if (abs(n.y) < 0.75) {
			ALBEDO *= 0.7;  // an outline, since there's no shading
		}
		EMISSION = ALBEDO;
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
	}
}
