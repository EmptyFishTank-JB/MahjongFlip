shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, depth_draw_never;
// The light around a picked tile, drawn on a flat sheet lying under it.

uniform int style = 0;
uniform vec2 sheet;  // the sheet's size, in inches
uniform vec2 tile;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.0), f.x), f.y);
}

vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }

void fragment() {
	vec2 p = (UV - 0.5) * sheet;
	vec2 q = abs(p) - tile * 0.5 + 0.08;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.08;  // from the tile's edge
	float turn = atan(p.y / tile.y, p.x / tile.x) / 6.28318 + 0.5;  // once around
	float rim = 1.0 - smoothstep(0.085, 0.10, d);
	float halo = exp(-max(d, 0.0) * 9.0) * (1.0 - smoothstep(0.24, 0.32, d));
	vec3 color = vec3(1.0, 0.647, 0.05);
	float alpha = rim;
	if (style == 1) {  // soft glow, breathing
		color = mix(vec3(1.0, 0.75, 0.25), vec3(1.0, 0.95, 0.7), halo);
		alpha = clamp(halo * (1.5 + 0.35 * sin(TIME * 3.0)), 0.0, 1.0);
	} else if (style == 2) {  // jade
		color = mix(vec3(0.05, 0.55, 0.28), vec3(0.45, 1.0, 0.65), smoothstep(0.3, 0.7, sin((turn * 2.0 - TIME * 0.35) * 6.28318) * 0.5 + 0.5));
		alpha = max(rim, halo * 0.8);
	} else if (style == 3) {  // marching dashes
		float dash = smoothstep(0.42, 0.50, abs(fract(turn * 22.0 - TIME * 1.2) - 0.5) * 2.0);
		color = mix(vec3(0.55, 0.02, 0.02), vec3(1.0, 0.7, 0.12), dash);
	} else if (style == 4) {  // rainbow
		color = mix(hue(turn + TIME * 0.25), vec3(1.0), 0.12);
		alpha = max(rim, halo * 0.8);
	} else if (style == 5) {  // flames
		float lick = noise(vec2(turn * 34.0, d * 7.0 - TIME * 3.2)) * 0.65 + noise(vec2(turn * 70.0, d * 14.0 - TIME * 5.0)) * 0.35;
		float heat = clamp(1.25 - d / 0.24 - lick * 0.95 + 0.25, 0.0, 1.0);
		color = mix(vec3(0.85, 0.05, 0.0), mix(vec3(1.0, 0.35, 0.0), vec3(1.0, 0.9, 0.35), smoothstep(0.5, 1.0, heat)), smoothstep(0.05, 0.5, heat));
		alpha = smoothstep(0.02, 0.30, heat);
	} else if (style == 6) {  // ripples on a pond
		float wave = pow(0.5 + 0.5 * cos((d * 9.0 - TIME * 0.9) * 6.28318), 3.0);
		color = mix(vec3(0.05, 0.38, 0.75), vec3(0.75, 0.95, 1.0), wave);
		alpha = max(1.0 - smoothstep(0.02, 0.035, d), (0.25 + 0.75 * wave) * (1.0 - smoothstep(0.12, 0.31, d)));
	} else if (style == 7) {  // starlight
		vec2 cell = floor(p * 13.0);
		vec2 at = fract(p * 13.0) - 0.5 - 0.5 * (vec2(hash(cell), hash(cell + 9.0)) - 0.5);
		float star = max(0.0, 1.0 - abs(at.x * at.y) * 160.0) * (1.0 - smoothstep(0.15, 0.45, length(at)));
		star *= pow(0.5 + 0.5 * sin(TIME * (2.0 + 3.0 * hash(cell + 3.0)) + hash(cell + 5.0) * 6.28), 2.0);
		color = mix(vec3(0.42, 0.45, 1.0), vec3(1.0), star);
		alpha = clamp(halo * 0.9 + star * (1.0 - smoothstep(0.26, 0.32, d)), 0.0, 1.0);
	}
	ALBEDO = color;
	ALPHA = alpha;
}
