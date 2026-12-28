// Records the engines out of sim.js into game/sounds/engines, and rebuilds the test page.
//   node art/engines/build.js          everything, about half a minute
//   node art/engines/build.js page     only builds/engine-sound-test.html, to try out changes in sim.js
// Every loop is a whole number of engine cycles and they all start at the same point of the cycle,
// so the game can play them on top of each other and fade from one to the next.
const fs = require("fs"), path = require("path"), {spawn, execFileSync} = require("child_process")
const root = path.join(__dirname, "..", ".."), out = path.join(root, "builds", "engines"), sim = fs.readFileSync(path.join(__dirname, "sim.js"), "utf8")
const page = fs.readFileSync(path.join(__dirname, "bench.html"), "utf8").replace("/*CORE*/", () => sim)
const core = {exports: {}}; new Function("module", page.split('<script id="core">')[1].split("</script>")[0] + "\nmodule.exports.Player = Player")(core)
const {ENGINES, Sim, Voice, Player, FS} = core.exports
const REF = 10000 // rpm that pitch 1 stands for in the game
const TOP = {logan: 7600, tdi: 7200} // these two also stand in for engines that rev higher or have more cylinders

function revs(e, k) { // a third of an octave to half an octave apart, and one on each side of a cam switch
  const a = e.idle, z = (TOP[k] || e.lim) * 1.02, steps = (from, to) => { const n = Math.max(Math.round(Math.log(to / from) / Math.log(1.36)), 1); return Array.from({length: n + 1}, (_, i) => from * (to / from) ** (i / n)) }
  return e.vtec ? [...steps(a, e.vtec - 60), ...steps(e.vtec + 60, z)] : steps(a, z)
}

function record(k, sport, rpm, on, idle) {
  const e = ENGINES[k], s = new Sim(e, sport), v = new Voice(s), secs = !on && rpm == e.idle ? 3 : rpm < e.idle * 2.2 ? .6 : 1.2 // you listen to it idling for a while, but it is through the lowest revs in a moment
  let cycle = 120 / (rpm * s.turn) * FS; const n = Math.ceil(secs * FS / cycle), len = Math.round(n * cycle); cycle = len / n
  s.rpm = 120 * FS / (cycle * s.turn); s.thr = on ? 1 : idle.thr
  s.fuel = on ? 1 : rpm > e.idle * 1.6 ? 0 : rpm > e.idle * 1.02 ? .1 : idle.fuel // let go of the gas and the fuel stops, down to just above idle
  for (let i = 0; i < 1.5 * FS; i++) v.next()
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

function wav(y) {
  const b = Buffer.alloc(44 + y.length * 2); b.write("RIFF"); b.writeUInt32LE(36 + y.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(FS, 24); b.writeUInt32LE(FS * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(y.length * 2, 40)
  y.forEach((x, i) => b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x)) * 32767), 44 + i * 2)); return b
}

function make(k, sport) {
  const p = new Player(), idle = {thr: 0, fuel: 0}; p.set(k, sport); const b = new Float32Array(441); for (let i = 0; i < 400; i++) { p.fill(b); if (i >= 300) { idle.thr += p.s.thr / 100; idle.fuel += p.s.fuel / 100 } }
  const name = k + (sport ? "_sport" : ""), list = []; let last, peak = 0, fit = 1
  for (const rpm of revs(ENGINES[k], k)) {
    const on = record(k, sport, rpm, true, idle), off = record(k, sport, rpm, false, idle)
    if (last) fit = Math.min(fit, align(on, last)); align(off, on); last = on
    for (const [l, w] of [[on, "on"], [off, "off"]]) { peak = l.y.reduce((m, x) => Math.max(m, Math.abs(x)), peak); fs.writeFileSync(path.join(out, `${name}_${list.length}_${w}.wav`), wav([...l.y.slice(-Math.round(l.cycle)), ...l.y, ...l.y.slice(0, 64)])) } // one cycle to run in, because the compression needs a moment before it sounds clean, and a bit extra, because Godot looks one sample past the end
    list.push({rpm: on.rpm, from: Math.round(on.cycle), on: on.y.length, off: off.y.length, rate: on.cycle * ENGINES_TURN(k) * REF / 120})
  }
  fs.writeFileSync(path.join(out, name + ".json"), JSON.stringify(list)); console.log(name.padEnd(12), list.length, "rev points, loudest", peak.toFixed(2), "neighbours alike", fit.toFixed(2)); if (peak >= 1) throw name + " clips"
}
const ENGINES_TURN = k => new Sim(ENGINES[k]).turn

fs.mkdirSync(out, {recursive: true}); const job = process.argv[2]
if (job && job != "page") { make(job, false); make(job, true) } else {
  fs.writeFileSync(path.join(root, "builds", "engine-sound-test.html"), page)
  if (!job) { // four at a time
    const todo = Object.keys(ENGINES), next = () => new Promise((ok, no) => { const k = todo.shift(); if (!k) return ok(); spawn(process.execPath, [__filename, k], {stdio: "inherit"}).on("exit", c => c ? no(k + " failed") : next().then(ok, no)) })
    Promise.all([next(), next(), next(), next()]).then(() => execFileSync(path.join(root, "tools", "godot", "Godot_v4.8-stable_win64_console.exe"), ["--headless", "--path", path.join(root, "game"), "--script", path.join(__dirname, "pack.gd")], {stdio: ["ignore", "inherit", "inherit"]})).catch(x => { console.error(x); process.exit(1) })
  }
}
