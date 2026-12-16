shader_type spatial;
// Wet ground: mirrors what is on the screen, most of all in the puddles.

uniform vec4 color : source_color = vec4(0.1, 0.1, 0.12, 1.0);
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
uniform float grain_size = 7.0; // metres
uniform vec4 sky : source_color = vec4(0.2, 0.23, 0.3, 1.0);
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;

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
	float rough = texture(grain, world.xz / grain_size).r;
	float puddle = smoothstep(0.52, 0.66, noise(world.xz * vec2(0.45, 1.1)) * 0.75 + noise(world.xz * 2.3) * 0.25);

	// Follow the mirrored line of sight until it runs into something that was already drawn
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 wobble = (vec3(noise(world.xz * 5.0), 0.5, noise(world.xz * 5.0 + 9.0)) - 0.5) * mix(0.05, 0.008, puddle);
	vec3 ray = reflect(normalize(VERTEX), normalize(up + wobble));
	vec3 mirror = sky.rgb;
	float step_size = 0.18;
	float walked = 0.10;
	for (int i = 0; i < 28; i++) {
		walked += step_size;
		step_size *= 1.16;
		vec3 p = VERTEX + ray * walked;
		vec4 clip = PROJECTION_MATRIX * vec4(p, 1.0);
		vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
			break;
		}
		vec4 seen = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, texture(depth, uv).r, 1.0);
		float behind = seen.z / seen.w - p.z;
		if (behind > 0.0 && behind < step_size * 1.6 + 0.4) {
			mirror = textureLod(screen, uv, 0.0).rgb;
			break;
		}
	}
	float facing = clamp(dot(normalize(VIEW), up), 0.0, 1.0);
	float shine = mix(0.16, 0.62, puddle) + 0.35 * pow(1.0 - facing, 3.0);
	ALBEDO = color.rgb * rough * mix(0.95, 0.55, puddle);
	EMISSION = mirror * clamp(shine, 0.0, 0.85) * mix(0.8, 1.0, rough);
	ROUGHNESS = mix(0.35, 0.08, puddle);
	SPECULAR = 0.5;
}
