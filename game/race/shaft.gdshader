shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Sunlight in dusty air, below a skylight. Strongest under the roof.

uniform vec3 color : source_color = vec3(1.0, 0.92, 0.75);
uniform float strength = 0.045;
varying float height;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	ALBEDO = color;
	ALPHA = strength * smoothstep(0.0, 7.5, height);
}
