shader_type canvas_item;
// Paints the seamless table textures and the tray: 0 wood, 1 felt, 2 tray.
// The wood and felt repeat every UV unit, so all their noise wraps around.

uniform int kind;

float hash(vec2 p, vec2 wrap) {
	p = mod(p, wrap);
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p, vec2 wrap) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i, wrap), hash(i + vec2(1, 0), wrap), f.x),
		mix(hash(i + vec2(0, 1), wrap), hash(i + vec2(1, 1), wrap), f.x), f.y);
}

vec3 wood(vec2 uv, vec3 dark, vec3 light, float planks) {
	float plank = floor(uv.y * planks);
	float tone = hash(vec2(plank, 3.0), vec2(planks, 99.0));
	vec2 p = uv + vec2(tone * 7.0, 0.0);
	float bend = noise(p * vec2(4, 12), vec2(4, 12)) * 0.05 + noise(p * vec2(8, 32), vec2(8, 32)) * 0.012;
	float rings = sin((uv.y + bend) * 6.28318 * 34.0 + tone * 30.0) * 0.5 + 0.5;
	float fine = noise(p * vec2(16, 512), vec2(16, 512)) * 0.6 + noise(p * vec2(32, 1024), vec2(32, 1024)) * 0.4;
	float amount = 0.2 + rings * 0.28 + fine * 0.42 + (tone - 0.5) * 0.3;
	vec3 color = mix(dark, light, clamp(amount, 0.0, 1.0));
	float seam = abs(fract(uv.y * planks + 0.5) - 0.5) / planks;
	if (planks > 1.5) {
		color *= mix(0.35, 1.0, smoothstep(0.0006, 0.0028, seam));
	}
	return color;
}

void fragment() {
	if (kind == 0) {
		COLOR = vec4(wood(UV, vec3(0.085, 0.045, 0.026), vec3(0.27, 0.15, 0.085), 4.0), 1.0);
	} else if (kind == 1) {  // grey: the background colour is multiplied in
		float fuzz = noise(UV * 256.0, vec2(256)) * 0.5 + noise(UV * 128.0 + 9.0, vec2(128)) * 0.3 + noise(UV * vec2(300, 60), vec2(300, 60)) * 0.2;
		COLOR = vec4(vec3(0.66 + fuzz * 0.34), 1.0);
	} else {  // 192 px square: rounded wooden rim 16 px wide around an empty well
		vec2 p = (UV - 0.5) * 192.0;
		vec2 q = abs(p) - (96.0 - 18.0);
		float edge = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 18.0;  // below 0 is inside
		float across = -edge / 16.0;  // 0 at the outer edge, 1 at the inner
		bool upright = abs(p.x) > abs(p.y);
		vec2 grain = upright ? UV.yx : UV;
		vec3 color = wood(grain * vec2(0.25, 1.0), vec3(0.22, 0.115, 0.055), vec3(0.56, 0.34, 0.18), 1.0);
		vec2 out_way = upright ? vec2(sign(p.x), 0.0) : vec2(0.0, sign(p.y));
		float lit = dot(out_way, normalize(vec2(-0.5, -1.0)));  // light from the top left
		float bevel = smoothstep(0.35, 0.0, across) - smoothstep(0.65, 1.0, across);
		color *= 1.0 + bevel * lit * 0.55;
		float alpha = smoothstep(0.7, -0.7, edge);
		float shadow = smoothstep(1.7, 1.0, across) * 0.55;  // the rim shades the well
		float inside = smoothstep(0.96, 1.04, across);
		COLOR = vec4(mix(color, vec3(0.0), inside), mix(alpha, shadow, inside));
	}
}
