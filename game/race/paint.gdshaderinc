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
uniform float neat = -1.0; // how well the vinyl sits, 0 to 1. Below 0 there is none
uniform sampler2D vinyl : source_color, repeat_disable, filter_linear_mipmap; // drawn by livery.gd: both sides, and from above
varying vec3 pos;
varying vec3 facing;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
#ifdef LIGHT
	return 0.5;
#else
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
#endif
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

// Where this spot is in the picture of the livery
vec2 on_vinyl(vec3 n) {
	if (abs(n.x) > 0.5) {
		float down = clamp((1.7 - pos.y) * 200.0, 1.0, 319.0);
		return vec2(0.5 - sign(n.x) * pos.z / 5.12, (n.x > 0.0 ? down : 320.0 + down) / 1024.0);
	}
	return vec2(0.5 + pos.z / 5.12, (640.0 + clamp((0.96 - pos.x) * 200.0, 1.0, 383.0)) / 1024.0);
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
	float rough = mix(0.9, 0.16, quality);
	float shine = mix(0.2, 0.75, quality);
	bool weave = carbon > 0.0 || on_lid(n);
	if (weave) { // twill: threads that go over two and under two
		vec2 cell = floor((abs(n.x) > 0.6 ? pos.zy : abs(n.y) > 0.6 ? pos.xz : pos.xy) / 0.045);
		float over = step(1.5, mod(cell.x + cell.y, 4.0));
		c = mix(vec3(0.010, 0.011, 0.014), vec3(0.105, 0.110, 0.130), over);
		rough = mix(0.25, 0.45, over);
		shine = 0.5;
	}
	float film = 0.0;
	if (neat >= 0.0) {
		vec4 v = texture(vinyl, on_vinyl(n));
		film = v.a;
		float messy = 1.0 - neat;
		float air = noise(p * 13.0 + 4.0); // bubbles: a light top, a dark rim
		float edge = 1.0 - messy * 0.42;
		vec3 foil = v.rgb * (1.0 + 0.55 * smoothstep(edge, edge + 0.08, air) - 0.5 * smoothstep(edge - 0.07, edge, air) * (1.0 - smoothstep(edge, edge + 0.04, air)));
		float crease = smoothstep(0.035 * messy, 0.0, abs(noise(p * vec3(3.0, 7.0, 3.0) + 21.0) - 0.5)) * step(0.3, messy);
		c = c * (1.0 - v.a) + foil * (1.0 - 0.45 * crease);
		rough = mix(rough, mix(0.5, 0.24, neat), v.a);
		shine = mix(shine, 0.6, v.a);
	}
	// Road dirt: thick along the sills, thin above, in splashes
	float low = smoothstep(0.75, 0.16, pos.y + (noise(p * vec3(6.0, 2.5, 6.0)) - 0.5) * 0.45);
	float dust = weave ? 0.0 : dirt * (low * 0.75 + 0.10 * noise(p * 9.0)) * (1.0 - 0.5 * film);
	c = mix(c, vec3(0.17, 0.145, 0.12), dust);
	ALBEDO = c;
	ROUGHNESS = mix(rough, 0.95, dust);
	SPECULAR = shine * (1.0 - dust);
}
