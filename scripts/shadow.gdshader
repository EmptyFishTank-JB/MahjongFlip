shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
// A soft-edged rounded rectangle of shadow lying on the table.
uniform vec2 half_size;
uniform float blur;
uniform float dark;

void fragment() {
	vec2 from_middle = abs(UV - 0.5) * 2.0 * half_size;
	vec2 corner = max(from_middle - (half_size - vec2(blur * 2.0)), 0.0);
	ALBEDO = vec3(0.0);
	ALPHA = dark * (1.0 - smoothstep(0.0, blur * 2.0, length(corner)));
}
