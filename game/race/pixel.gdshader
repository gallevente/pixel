shader_type canvas_item;
// Pixel look: hard pixels, few colours, light ordered dithering.

uniform float levels = 26.0;
uniform float dither : hint_range(0.0, 1.0) = 0.3;

float bayer4(ivec2 p) {
	const mat4 m = mat4(
		vec4(0.0, 8.0, 2.0, 10.0),
		vec4(12.0, 4.0, 14.0, 6.0),
		vec4(3.0, 11.0, 1.0, 9.0),
		vec4(15.0, 7.0, 13.0, 5.0));
	return (m[p.x & 3][p.y & 3] + 0.5) / 16.0 - 0.5;
}

void fragment() {
	ivec2 p = ivec2(UV / TEXTURE_PIXEL_SIZE);
	vec3 c = texelFetch(TEXTURE, p, 0).rgb;
	COLOR = vec4(floor(c * levels + 0.5 + bayer4(p) * dither) / levels, 1.0);
}
