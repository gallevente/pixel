shader_type spatial;
render_mode unshaded, shadows_disabled;
// The Danube. Everything behind it stands upside down below the surface (see street.gd), and this blurs that into
// the long streaks that lamps draw on a river. It moves six times a second, so pixels never shimmer.

uniform vec4 color : source_color = vec4(0.055, 0.105, 0.115, 1.0);
uniform vec4 sky : source_color = vec4(0.2, 0.23, 0.3, 1.0);
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float rain = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = floor(TIME * 6.0) / 6.0;
	float away = -VERTEX.z;
	// waves are long along the quay and get finer with the distance
	float wave = noise(world.xz * vec2(0.22, 0.75) + vec2(t * 0.25, t * 0.5)) + 0.5 * noise(world.xz * vec2(0.6, 2.1) - vec2(t * 0.4, t * 0.3)) - 0.75;
	vec2 at = SCREEN_UV + vec2(wave * 0.010, wave * 0.022) * clamp(30.0 / away, 0.25, 1.0) * (1.0 + rain);
	vec3 seen = sky.rgb * 0.01;
	float all = 0.01;
	for (int i = -3; i <= 5; i++) { // bright things pull long lines towards you
		float w = 1.0 - abs(float(i)) * 0.12;
		vec2 uv = at - vec2(0.0, float(i) * 0.011);
		vec4 there = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, textureLod(depth, uv, 0.0).r, 1.0);
		if (-there.z / there.w < away * 0.96) { // somebody stands on the quay, that is not in the water
			continue;
		}
		vec3 c = textureLod(screen, uv, 0.0).rgb;
		w *= 1.0 + 3.0 * max(max(c.r, max(c.g, c.b)) - 0.45, 0.0);
		seen += c * w;
		all += w;
	}
	seen /= all;
	float facing = clamp(dot(normalize(VIEW), normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)), 0.0, 1.0);
	float mirror = mix(0.80, 0.30, clamp(facing * 3.5, 0.0, 1.0)) * (1.0 - 0.35 * rain);
	float crest = smoothstep(0.30, 0.55, wave);
	ALBEDO = mix(color.rgb, seen, mirror) + sky.rgb * (0.05 + 0.10 * crest);
	FOG = vec4(0.0);
}
