shader_type spatial;
render_mode cull_disabled;
// Everything that was glued together, see PixelView.weld(). The colour travels with each corner instead of with the
// material, so a building is one piece for the graphics card and not twenty. Looks the same as the materials it replaces.

uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
uniform float metres = 0.0; // how many the texture covers, 0 = no texture
varying flat vec4 paint; // colour, roughness
varying flat vec4 shine; // light of its own, metal
varying vec3 place;
varying vec3 share;

void vertex() {
	paint = CUSTOM0;
	shine = CUSTOM1;
	if (metres > 0.0) { // laid on from three sides, like Godot does it
		share = pow(abs(MODEL_NORMAL_MATRIX * NORMAL), vec3(8.0));
		share /= dot(share, vec3(1.0));
		place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz / metres * vec3(1.0, -1.0, 1.0);
	}
}

void fragment() {
	ALBEDO = paint.rgb;
	if (metres > 0.0) {
		ALBEDO *= (texture(grain, place.xy) * share.z + texture(grain, place.xz) * share.y + texture(grain, place.zy * vec2(-1.0, 1.0)) * share.x).rgb;
	}
	ROUGHNESS = paint.a;
	METALLIC = shine.a;
	EMISSION = shine.rgb;
}
