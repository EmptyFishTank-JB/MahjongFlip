shader_type spatial;

uniform sampler2D faces : source_color, filter_linear_mipmap_anisotropic;
uniform vec2 cell;  // column and row of this face in the sheet
uniform vec2 size;
uniform bool flat_look = false;
uniform vec3 ivory : source_color = vec3(0.973, 0.953, 0.894);
uniform vec3 back : source_color = vec3(0.10, 0.50, 0.38);

varying vec3 local;
varying float upward;

void vertex() {
	local = VERTEX;
	upward = NORMAL.y;
}

void fragment() {
	ALBEDO = local.y > -0.07 ? ivory : back;
	if (upward > 0.6) {
		vec2 uv = clamp(local.xz / size + 0.5, 0.01, 0.99);
		ALBEDO = texture(faces, (cell + uv) / vec2(8.0, 6.0)).rgb;
	}
	ROUGHNESS = 0.45;
	SPECULAR = 0.2;
	if (flat_look) {
		if (upward < 0.75) {
			ALBEDO *= 0.7;  // an outline, since there's no shading
		}
		EMISSION = ALBEDO;
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
	}
}
