// Records the engines out of sim.js into game/sounds/engines, and rebuilds the test page.
//   node art/engines/build.js          everything, a few minutes
//   node art/engines/build.js page     only builds/engine-sound-test.html, to try out changes in sim.js
// Every loop is a whole number of engine cycles and they all start at the same point of the cycle,
// so the game can play them on top of each other and fade from one to the next.
const fs = require("fs"), path = require("path"), {spawn, execFileSync} = require("child_process")
const root = path.join(__dirname, "..", ".."), out = path.join(root, "builds", "engines"), sim = fs.readFileSync(path.join(__dirname, "sim.js"), "utf8")
const read = f => JSON.parse(fs.readFileSync(path.join(root, "game", "data", f), "utf8")), types = read("variants.json"), page = fs.readFileSync(path.join(__dirname, "bench.html"), "utf8").replace("/*CORE*/", () => sim).replace("/*CARS*/{}", () => JSON.stringify(cars(require("./sim.js").ENGINES)))
function cars(all) { // which cars you hear each engine in, for the page. Every engine and every car in the game has to have exactly one sound
  const ids = [...Object.keys(read("engines.json")), ...Object.keys(read("cars.json"))], used = Object.values(all).flatMap(e => e.use.split(" ")), wrong = [...ids.filter(i => used.filter(u => u == i).length != 1), ...used.filter(u => !ids.includes(u))]; if (wrong.length) throw "No sound, or more than one, or unknown: " + wrong.join(" ")
  const names = read("engines.json"), of = {truck: [["Frau Diesel's truck", ""]], hondo15brown: [["Brown's golden Civet", ""]]}; for (const [m, v] of Object.entries(types)) for (const [t, x] of Object.entries(v.types)) if (t != "brown") (of[t ? x.engine || t : m] ??= []).push([v.title, x.label])
  return Object.fromEntries(Object.entries(all).map(([k, e]) => { const by = new Map(); for (const id of e.use.split(" ")) for (const [car, label] of of[id] || [["Engine swaps", names[id].name]]) by.set(car, [...by.get(car) || [], label]); return [k, [...by].map(([c, l]) => c + (l.join("") ? " " + l.join(", ") : "")).join(". ")] }))
}
const core = {exports: {}}; new Function("module", page.split('<script id="core">')[1].split("</script>")[0] + "\nmodule.exports.Player = Player")(core)
const {ENGINES, Sim, Voice, Player, FS} = core.exports
const REF = 10000 // rpm that pitch 1 stands for in the game
const RATE = 22050 // of the recordings. Above 11 kHz there is nothing left to keep, and 162 files have to fit in a phone

function revs(e, k) { // a third of an octave to half an octave apart, and one on each side of a cam switch
  const a = e.idle, z = e.lim * 1.02, steps = (from, to) => { const n = Math.max(Math.round(Math.log(to / from) / Math.log(1.36)), 1); return Array.from({length: n + 1}, (_, i) => from * (to / from) ** (i / n)) }
  return e.vtec ? [...steps(a, e.vtec - 60), ...steps(e.vtec + 60, z)] : steps(a, z)
}

function record(k, sport, rpm, on, idle) {
  const e = ENGINES[k], s = new Sim(e, sport), v = new Voice(s), secs = !on && rpm == e.idle ? 2 : on && rpm > e.idle * 2.2 ? .8 : .5 // you listen to it idling for a while, but it is through the lowest revs in a moment
  let cycle = 120 / (rpm * s.turn) * FS; const n = Math.ceil(secs * FS / cycle), len = Math.round(n * cycle); cycle = len / n
  s.rpm = 120 * FS / (cycle * s.turn); s.thr = on ? 1 : idle.thr
  s.fuel = on ? 1 : rpm > e.idle * 1.6 ? 0 : rpm > e.idle * 1.02 ? .1 : idle.fuel // let go of the gas and the fuel stops, down to just above idle
  for (let i = 0; i < (rpm < e.idle * 2.2 ? 2.5 : 1.2) * FS; i++) v.next() // until the level has settled, and at low revs that takes a while
  while (s.ph[0] > s.rpm * 6 / FS * s.turn) v.next() // start where cylinder one fires
  const over = Math.round(cycle * Math.ceil(.06 * FS / cycle)), y = Float64Array.from({length: len + over}, () => v.next()), o = y.slice(0, len)
  for (let i = 0; i < over; i++) o[i] = y[i] * (i / over) + y[len + i] * (1 - i / over)
  return {rpm: s.rpm, cycle, n, y: o}
}

function beat(l) { // the average cycle, 1024 points
  const o = new Float64Array(1024); for (let i = 0; i < 1024; i++) for (let c = 0; c < l.n; c++) { const x = (c + i / 1024) * l.cycle, j = x | 0; o[i] += (l.y[j] * (1 - x + j) + l.y[(j + 1) % l.y.length] * (x - j)) / l.n } return o
}
function align(l, to) { // sound needs time to get out of the pipe, so the same bang sits later in the cycle at high revs. Turn the loop until it falls on the one before
  const a = beat(to), b = beat(l); let best = -1e9, at = 0
  for (let d = 0; d < 1024; d++) { let c = 0; for (let i = 0; i < 1024; i++) c += a[i] * b[(i + d) & 1023]; if (c > best) { best = c; at = d } }
  const s = Math.round(at / 1024 * l.cycle), L = l.y.length; l.y = Float64Array.from(l.y, (_, i) => l.y[(i + s) % L]); return best / Math.sqrt(a.reduce((x, v) => x + v * v, 0) * b.reduce((x, v) => x + v * v, 0))
}

function shrink(l, turn) { // the loop at about RATE, starting exactly where cylinder one fires. Its length is picked so that the mix rate in pack.gd is a whole number, or the loops would drift apart during a race
  const L = l.y.length, per = turn * REF / 120 / l.n; let M = 0, off = 1; for (let m = Math.round(L * RATE / FS * .97); m < L * RATE / FS * 1.03; m++) { const d = Math.abs(m * per - Math.round(m * per)); if (d < off - 1e-9) { off = d; M = m } }
  const cut = M / L * .95, W = Math.ceil(24 / cut), y = Float64Array.from({length: M}, (_, j) => { const t = j * L / M, a = Math.floor(t); let s = 0; for (let i = a - W + 1; i <= a + W; i++) { const x = t - i, z = Math.PI * x * cut; s += l.y[((i % L) + L) % L] * (Math.abs(z) < 1e-9 ? 1 : Math.sin(z) / z) * (.5 + .5 * Math.cos(Math.PI * x / (W + 1))) } return s * cut })
  return {y, rate: Math.round(M * per), from: Math.round(M / l.n)}
}

function wav(y) {
  const b = Buffer.alloc(44 + y.length * 2); b.write("RIFF"); b.writeUInt32LE(36 + y.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(RATE, 24); b.writeUInt32LE(RATE * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(y.length * 2, 40)
  y.forEach((x, i) => b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x)) * 32767), 44 + i * 2)); return b
}

function make(k, sport) {
  const p = new Player(), idle = {thr: 0, fuel: 0}; p.set(k, sport); const b = new Float32Array(441); for (let i = 0; i < 400; i++) { p.fill(b); if (i >= 300) { idle.thr += p.s.thr / 100; idle.fuel += p.s.fuel / 100 } }
  const name = k + (sport ? "_sport" : ""), list = []; let last, peak = 0, fit = 1
  for (const rpm of revs(ENGINES[k], k)) {
    const on = record(k, sport, rpm, true, idle), off = record(k, sport, rpm, false, idle)
    if (last) fit = Math.min(fit, align(on, last)); align(off, on); last = on
    const point = {rpm: on.rpm}; for (const [l, w] of [[on, "on"], [off, "off"]]) { const {y, rate, from} = shrink(l, ENGINES_TURN(k)); peak = y.reduce((m, x) => Math.max(m, Math.abs(x)), peak); point[w] = {from, to: from + y.length, rate}; fs.writeFileSync(path.join(out, `${name}_${list.length}_${w}.wav`), wav(Array.from({length: from + y.length + 64}, (_, j) => y[j % y.length]))) } // one cycle to run in, because the compression needs a moment before it sounds clean, and a bit extra, because Godot looks one sample past the end
    list.push(point)
  }
  fs.writeFileSync(path.join(out, name + ".json"), JSON.stringify(list)); console.log(name.padEnd(12), list.length, "rev points, loudest", peak.toFixed(2), "neighbours alike", fit.toFixed(2)); if (peak >= 1) throw name + " clips"
}
const ENGINES_TURN = k => new Sim(ENGINES[k]).turn

const job = process.argv[2]; if (!job) fs.rmSync(out, {recursive: true, force: true}); fs.mkdirSync(out, {recursive: true})
if (job && job != "page") { make(job, false); make(job, true) } else {
  fs.writeFileSync(path.join(root, "builds", "engine-sound-test.html"), page)
  if (!job) { // six at a time
    const all = Object.entries(ENGINES); fs.writeFileSync(path.join(root, "game", "data", "voices.json"), JSON.stringify({voices: Object.fromEntries(all.flatMap(([k, e]) => e.use.split(" ").map(i => [i, k]))), kits: Object.fromEntries(all.filter(([, e]) => e.kit).map(([k, e]) => [k, e.kit]))}, null, "\t") + "\n") // which engine or car sounds like what, and what it turns into with a turbo kit
    const todo = Object.keys(ENGINES), next = () => new Promise((ok, no) => { const k = todo.shift(); if (!k) return ok(); spawn(process.execPath, [__filename, k], {stdio: "inherit"}).on("exit", c => c ? no(k + " failed") : next().then(ok, no)) })
    Promise.all([1, 2, 3, 4, 5, 6].map(next)).then(() => execFileSync(path.join(root, "tools", "godot", "Godot_v4.8-stable_win64_console.exe"), ["--headless", "--path", path.join(root, "game"), "--script", path.join(__dirname, "pack.gd")], {stdio: ["ignore", "inherit", "inherit"]})).catch(x => { console.error(x); process.exit(1) })
  }
}
