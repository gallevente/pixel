shader_type spatial;
render_mode cull_disabled; // thin parts such as spokes are single sheets
// All car paint. quality 0 = first time with a spray can, 1 = better than factory.
// dirt 0 = washed this morning, 1 = never washed.

uniform vec3 color : source_color = vec3(1.0);
uniform float quality : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
uniform float dirt : hint_range(0.0, 1.0) = 0.0;
uniform float carbon = 0.0; // 1 = the whole panel is bare carbon
uniform vec4 lid = vec4(0.0); // boot lid in carbon: half width and height of its low edge, then of its high edge. 0 = painted
uniform vec3 deck = vec3(0.0); // half width on top, where it starts, 1 = a hatch that takes the window frame along
uniform float nose = 0.0; // where freehand flames start, 0 = none
uniform sampler2D flames : repeat_disable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 facing;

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
	facing = NORMAL;
}

// Is this spot on the boot lid?
bool on_lid(vec3 n) {
	if (lid.x == 0.0 || pos.y < lid.y) {
		return false;
	}
	bool top = n.y > 0.6 && deck.z == 0.0;
	float wide = top ? deck.x : mix(lid.x, lid.z, clamp((pos.y - lid.y) / (lid.w - lid.y), 0.0, 1.0));
	return abs(pos.x) < wide && (top || n.z < -0.25) && pos.z < (deck.z > 0.0 ? deck.y + 0.6 : deck.y);
}

void fragment() {
	vec3 n = normalize(facing);
	float bad = 1.0 - quality;
	vec3 p = pos + vec3(seed * 0.37, 0.0, seed * 0.61);
	float cloud = noise(p * 5.0) - 0.5;
	float peel = noise(p * 30.0) - 0.5;
	vec3 c = color * (1.0 + bad * (cloud * 0.9 + peel * 0.5));
	if (nose > 0.0 && abs(n.x) > 0.45) { // red, orange, yellow
		float heat = texture(flames, vec2((nose - pos.z) / 3.2, 1.0 - (pos.y - 0.2) / 0.8)).r;
		c = heat < 0.04 ? c : heat < 0.34 ? vec3(0.55, 0.03, 0.01) : heat < 0.72 ? vec3(0.90, 0.16, 0.01) : vec3(1.0, 0.55, 0.05);
	}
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
	if (carbon > 0.0 || on_lid(n)) { // twill: threads that go over two and under two
		vec2 cell = floor((abs(n.x) > 0.6 ? pos.zy : abs(n.y) > 0.6 ? pos.xz : pos.xy) / 0.045);
		float over = step(1.5, mod(cell.x + cell.y, 4.0));
		ALBEDO = mix(vec3(0.010, 0.011, 0.014), vec3(0.105, 0.110, 0.130), over);
		ROUGHNESS = mix(0.25, 0.45, over);
		SPECULAR = 0.5;
	}
}
