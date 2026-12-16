shader_type spatial;
render_mode cull_disabled; // thin parts such as spokes are single sheets
// All car paint. quality 0 = first time with a spray can, 1 = better than factory.
// dirt 0 = washed this morning, 1 = never washed.

uniform vec3 color : source_color = vec3(1.0);
uniform float quality : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
uniform float dirt : hint_range(0.0, 1.0) = 0.0;
varying vec3 pos;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	pos = VERTEX;
}

void fragment() {
	float bad = 1.0 - quality;
	vec3 p = pos + vec3(seed * 0.37, 0.0, seed * 0.61);
	float cloud = noise(p * 5.0) - 0.5;
	float peel = noise(p * 30.0) - 0.5;
	vec3 c = color * (1.0 + bad * (cloud * 0.9 + peel * 0.5));
	// Runs: narrow drips that start at a random height
	float column = floor((pos.z + pos.x * 0.5) * 26.0);
	float pick = hash(vec3(column, seed, 3.0));
	float top = 0.45 + 0.5 * hash(vec3(column, seed, 7.0));
	float drip = step(1.0 - bad * 0.30, pick) * step(pos.y, top) * step(top - 0.35 * bad, pos.y);
	c = mix(c, color * 0.55, drip);
	// Spots the can never reached
	float missed = step(1.0 - bad * 0.34, noise(p * 3.2 + 9.0));
	c = mix(c, vec3(0.36, 0.35, 0.34), missed * 0.85);
	// Road dirt: thick along the sills, thin above, in splashes
	float low = smoothstep(0.75, 0.16, pos.y + (noise(p * vec3(6.0, 2.5, 6.0)) - 0.5) * 0.45);
	float dust = dirt * (low * 0.75 + 0.10 * noise(p * 9.0));
	c = mix(c, vec3(0.17, 0.145, 0.12), dust);
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.9, 0.16, quality), 0.95, dust);
	SPECULAR = mix(0.2, 0.75, quality) * (1.0 - dust);
}
