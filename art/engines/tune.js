// Finds the "fit" numbers in sim.js for every engine that is "like" another one:
//   flow, burn: how well it breathes and burns, so that it makes the factory torque at both points
//   high, rattle, leak2: as open above 1 kHz as the engine it is like, and a sport exhaust that adds bite and nothing else
//   hush in sim.js asks for that many dB less rattle: at 8400 rpm the bursts run together, and that is tv static
//   vol, still: all engines equally loud, on full gas and at idle
//   gas: how much a diesel needs to idle
//     node art/engines/tune.js            all of them, a few minutes
//     node art/engines/tune.js evo busso  only these
const fs = require("fs"), path = require("path"), os = require("os"), {spawn} = require("child_process"), {ENGINES, dress, Sim, Voice, FS} = require("./sim.js"), file = path.join(__dirname, "sim.js"), db = x => 10 * Math.log10(x + 1e-20)
//    dB under the total between 1 and 4 kHz: the engine itself, the rattle that follows the bangs, and what sport adds
const WANT = {logan: [-21, -24, 5], civic: [-13, -22, 5], m3: [-17, -22, 5], v8: [-17, -25, 5], wrx: [-19, -21, 5], tdi: [-10, -13, 4], rb26: [-18, -21, 5], rx7: [-16, -21, 5]}

function torque(e, rpm, thr = 1, fuel = 1) { const s = new Sim(e); s.rpm = rpm; s.thr = thr; s.fuel = fuel; for (let i = 0; i < FS * .25; i++) s.step(); let w = 0; const n = Math.round(120 / rpm * FS / s.turn) * 5; for (let i = 0; i < n; i++) { s.step(); w += s.torque } return w / n - s.friction() }
const points = e => [e.nm, [e.hp[0] * 7023.5 / e.hp[1], e.hp[1]]]

function power(y) { // the average spectrum, 4096 lines
  const N = 8192, o = new Float64Array(N / 2); for (let at = 0; at + N <= y.length; at += N / 2) {
    const re = new Float64Array(N), im = new Float64Array(N); for (let i = 0; i < N; i++) re[i] = y[at + i] * (.5 - .5 * Math.cos(2 * Math.PI * i / N))
    for (let i = 1, j = 0; i < N; i++) { let b = N >> 1; for (; j & b; b >>= 1) j ^= b; j ^= b; if (i < j) [re[i], re[j]] = [re[j], re[i]] }
    for (let L = 2; L <= N; L <<= 1) { const h = L >> 1; for (let k = 0; k < h; k++) { const c = Math.cos(2 * Math.PI * k / L), z = -Math.sin(2 * Math.PI * k / L); for (let p = k; p < N; p += L) { const q = p + h, x = re[q] * c - im[q] * z, v = re[q] * z + im[q] * c; re[q] = re[p] - x; im[q] = im[p] - v; re[p] += x; im[p] += v } } }
    for (let k = 1; k < N / 2; k++) o[k] += re[k] ** 2 + im[k] ** 2
  } return o
}
// Full gas at three steady speeds, the engine and the rattle apart and without the tone filter. That one is linear, so its effect can be worked out afterwards
function record(e, sport, at = [.45, .7, .9], thr = 1, fuel = 1) { return at.map(f => [0, 1].map(part => {
  const s = new Sim(e, sport), v = new Voice(Object.assign(s, {e: {...e, vol: 0, mix: e.mix.map((x, i) => (i > 2) == !!part ? x : 0)}}), 0), o = new Float64Array(FS * .8 | 0); s.rpm = f * e.lim; s.thr = thr; s.fuel = fuel; for (let i = -FS / 2; i < o.length; i++) { const y = v.next(); if (i >= 0) o[i] = y } return power(o)
})) }
function curve(e) { const q = new Voice(new Sim(e)).eq; return Float64Array.from({length: 4096}, (_, k) => { const w = 2 * Math.PI * k / 8192, c = Math.cos(w), d = Math.cos(2 * w), s = Math.sin(w), t = Math.sin(2 * w); return q.reduce((g, [a, b, x, m, n]) => g * ((a + b * c + x * d) ** 2 + (b * s + x * t) ** 2) / ((1 + m * c + n * d) ** 2 + (m * s + n * t) ** 2), 1) }) }
function balance(rec, e, rattle = 1) { // dB from 1 to 4 kHz under everything above 36 Hz
  const g = curve(e), r = rec.map(two => { const [a, b] = two.map((p, i) => { let z = 0, all = 0; for (let k = 7; k < 4096; k++) { const x = p[k] * g[k] * (i ? rattle ** 2 : 1); all += x; if (k > 211 && k < 848) z += x } return [z, all] }), all = a[1] + b[1]; return [db(a[0] / all), db(b[0] / all)] }); return [0, 1].map(i => r.reduce((a, x) => a + x[i], 0) / r.length) }

function tune(k) {
  const e = ENGINES[k], w = WANT[e.like].map((x, i) => i == 1 ? x - (e.hush || 0) : x), f = [0, 0, 0, dress({...e, fit: 0}).mix[3], .5, 0, 1], now = () => dress({...e, fit: f}); let best = 1e9
  const go = (a, b) => { const x = points(e).map(([v, at]) => torque({...e, flow: a, burn: b}, at) / v - 1), bad = x[0] ** 2 + x[1] ** 2; if (bad < best) { best = bad; f[0] = +a.toFixed(3); f[1] = +b.toFixed(3); f.off = x.map(z => Math.round(z * 100)) } }
  for (const a of [.35, .45, .55, .65, .8, 1, 1.2]) for (const b of [.55, .7, .85]) go(a, b)
  const [a0, b0] = f; for (const a of [.9, 1, 1.1]) for (const b of [-.07, 0, .07]) go(a0 * a, Math.min(b0 + b, .95))
  const rec = record(now(), false), r0 = f[3]; let lo = -18, hi = 26; for (let i = 0; i < 12; i++) { f[2] = (lo + hi) / 2; const e = now(); for (let j = 0; j < 3; j++) f[3] *= 10 ** ((w[1] - balance(rec, e, f[3] / r0)[1]) / 20); balance(rec, e, f[3] / r0)[0] < w[0] ? lo = f[2] : hi = f[2] }
  f[2] = Math.round(f[2] * 2) / 2; f[3] = +f[3].toPrecision(3); const stock = balance(rec, now(), f[3] / r0)
  lo = now().leak; hi = .8; for (let i = 0; i < 6; i++) { f[4] = +((lo + hi) / 2).toFixed(3); balance(record(now(), true), now())[0] < stock[0] + w[2] ? lo = f[4] : hi = f[4] }
  if (e.diesel) { lo = 0; hi = .6; for (let i = 0; i < 9; i++) { f[7] = +((lo + hi) / 2).toFixed(3); torque(now(), e.idle, f[7], .75) < 0 ? lo = f[7] : hi = f[7] } } // the page holds the idle at about three quarters of the fuel
  if (e.diesel) { const over = balance(record(now(), false, [e.idle / e.lim], f[7], .75), now())[1] + 10.5; if (over > 0) f[3] = +(f[3] * 10 ** (-over / 14)).toPrecision(3) } // rattles at idle like the approved diesel and not more. 14 and not 20, because what you take away from the rattle also leaves the total
  const loud = (rpm, thr) => { const e = {...now(), vol: thr == 1 ? 0 : f[5]}, s = new Sim(e), v = new Voice(s); s.rpm = rpm; s.thr = thr; if (e.diesel && thr < 1) s.fuel = .75; let q = 0, p = 0; for (let i = -FS; i < 2 * FS; i++) { if (thr < 1) { q += .001 * (s.torque - q); s.thr = Math.min(Math.max(s.thr + (s.friction() - q) * 5e-7 / e.nm[0], .002), .5) } const y = v.next(); if (i >= 0) p += y * y / 2 / FS } return [Math.sqrt(p), s.thr] }
  f[5] = +(1 / loud(e.lim * .7, 1)[0]).toPrecision(3); const [idle, t] = loud(e.idle, f[7] || .03), c = Math.max(1 - (f[7] ? .3 / f[7] : 5) * t, .2); f[6] = +Math.max((e.diesel ? .031 : .027) / idle / c + 1 - 1 / c, .05).toFixed(2)
  const sport = balance(record(now(), true), now()); return {fit: [...f], say: `torque off by ${f.off.join("% and ")}% | 1 to 4 kHz: engine ${stock[0].toFixed(0)}, rattle ${stock[1].toFixed(0)}, sport ${sport[0].toFixed(0)}` + (f.off.some(x => Math.abs(x) > 8) ? "  <-- look at this one" : "")}
}

module.exports = {torque, points}
if (process.argv[2] == "one") { const r = tune(process.argv[3]); console.log(JSON.stringify(r)) }
else if (require.main == module) {
  const todo = process.argv.length > 2 ? process.argv.slice(2) : Object.keys(ENGINES).filter(k => ENGINES[k].like)
  const next = () => { const k = todo.shift(); if (!k) return; const p = spawn(process.execPath, [__filename, "one", k]); let o = ""; p.stdout.on("data", d => o += d); p.stderr.pipe(process.stderr); p.on("exit", c => {
    if (c) { console.log(k, "FAILED"); process.exitCode = 1 } else { const {fit, say} = JSON.parse(o); let s = fs.readFileSync(file, "utf8"); const line = new RegExp("(\\n  " + k + ": \\{(?:kit: \"\\w+\", )?)(fit: \\[[^\\]]*\\], )?"); if (!line.test(s)) throw k; fs.writeFileSync(file, s.replace(line, (_, a) => a + "fit: [" + fit.join(", ") + "], ")); console.log(k.padEnd(11), say) } next() }) }
  for (let i = 0; i < Math.max(os.cpus().length - 2, 1); i++) next()
}
