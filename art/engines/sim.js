// Engine sound from measurements. Each chamber is a real volume of gas, each pipe carries pressure waves both ways.
const FS = 44100, DT = 1 / FS, P0 = 101325, RG = 287, GA = 1.33, CP = GA / (GA - 1) * RG, LEN = 1024, TAU = Math.PI * 2, RAD = Math.PI / 180
const even = o => o.map((_, c) => 720 / o.length * o.indexOf(c + 1))
const ENGINES = {
  logan: {air: 0.6, leak: 0.3, leak2: 0.513, still: 0.66, mix: [7.94, 3.98, 0.708, 8.82, 0, 0], eq: [13, 13, 13, 13, 13, 13, 9.5, 13, 13, 4.5, 8, 10, 7.5, 8.5, 11, 11, 11, 11, 11, 11, 11, 6, 6, 6, 6, 6], vol: 0.181, /*fit*/ loud: .8, flow: 0.65, burn: 0.8, name: "Loganov 1.6 8V", kind: "straight four", bore: 79.5, stroke: 80.5, rod: 128, cr: 9.5, cam: [8, 46, 46, 8], valve: [.115, .09], at: even([1,3,4,2]), group: [0,1,1,0], run: [.32,.30,.30,.32], sec: [.35,.35], main: 2.6, d: [34,40,45], idle: 800, lim: 6000, muffler: [16,.55,.30], nm: [128,3000], hp: [87,5500]},
  civic: {air: 0.6, leak: 0.3, leak2: 0.574, still: 0.98, mix: [25.1, 15.8, 0.126, 45.8, 0, 0], eq: [11.5, 5, -2, -2.5, 1, 0, -4, -3, -0.5, -1.5, -4.5, -7, -7, -3.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, -4.5, -4.5, -4.5, -4.5, -4.5], vol: 0.111, /*fit*/ flow: 0.9, burn: 0.7, name: "Civet 1.6 VTi", kind: "straight four, cams switch at 5600", bore: 81, stroke: 77.4, rod: 134, cr: 10.2, cam: [5,42,42,5], cam2: [25,62,58,22], vtec: 5600, valve: [.17,.13], at: even([1,3,4,2]), group: [0,1,1,0], uneven: .015, run: [.41,.41,.41,.41], sec: [.40,.40], main: 2.5, d: [38,45,51], idle: 850, lim: 8200, muffler: [9,.45,.45], nm: [150,7000], hp: [160,7600]},
  m3: {air: 0.6, leak: 0.3, leak2: 0.534, still: 1.03, mix: [25.1, 0.251, 0.501, 50.8, 0, 0], eq: [13, 11.5, 8.5, 8, 11.5, 11, 6, 4, 7.5, 9.5, 10, 10.5, 8, 6.5, 9, 9, 9, 9, 9, 9, 9, 4, 4, 4, 4, 4], vol: 0.0211, /*fit*/ rough: 3, flow: 0.55, burn: 0.95, name: "Bayern 3.0 M six", kind: "straight six", bore: 86, stroke: 85.8, rod: 142, cr: 10.8, cam: [14,60,56,12], valve: [.18,.135], at: even([1,5,3,6,2,4]), group: [0,0,0,1,1,1], run: [.40,.38,.36,.36,.38,.40], sec: [.9,.95], main: 2.2, d: [40,50,60], idle: 800, lim: 7000, muffler: [9,.55,.45], nm: [320,3600], hp: [286,7000]},
  v8: {air: 0.6, leak: 0.1, leak2: 0.273, still: 0.58, mix: [59.6, 31.6, 7.94, 56.4, 0, 0], eq: [-5, -4.5, -5.5, -6.5, -7, -8, -9, -8, -7.5, -9.5, -10.5, -9.5, -7.5, -5.5, -5.5, -5.5, -5.5, -5.5, -5.5, -5.5, -5.5, -10.5, -10.5, -10.5, -10.5, -10.5], vol: 0.203, /*fit*/ flow: 0.65, burn: 0.85, name: "Audax S 4.2 V8", kind: "V8, uneven beat per bank", bore: 84.5, stroke: 92.8, rod: 154, cr: 11, cam: [8,50,50,8], valve: [.17,.13], at: even([1,5,4,8,6,3,7,2]), group: [0,0,0,0,1,1,1,1], run: [.28,.27,.26,.28,.28,.26,.27,.28], sec: [1.3,1.36], main: 1.9, d: [38,55,66], idle: 750, lim: 7000, muffler: [9,.55,.42], nm: [410,3500], hp: [344,7000]},
  wrx: {air: 0, leak: 0, leak2: 0.252, still: 1.97, mix: [3.98, 4.73, 1.68, 3.35, 2, 1], eq: [-2.5, -7, -8.5, -8, -4, -1.5, -4.5, -2.5, -3.5, -10, -13, -11, 1, 0.5, -1, 4, 6, 7.5, 9, 9, 8.5, 3, 3, 2.5, -3.5, -4], vol: 0.396, /*fit*/ rough: 2, flow: 0.55, burn: 0.75, name: "Imprezza WRX 2.0 Turbo", kind: "boxer four, one exhaust side longer", bore: 92, stroke: 75, rod: 130.5, cr: 8, cam: [5,46,50,8], valve: [.16,.125], at: even([1,3,2,4]), group: [0,1,0,1], run: [.28,.36,.26,.38], sec: [.12,.45], main: 2.6, d: [41,45,60], idle: 800, lim: 7000, turbo: .75, muffler: [9,.5,.42], nm: [292,3600], hp: [218,5600]},
  tdi: {air: 0.5, leak: 0.3, leak2: 0.716, still: 0.84, mix: [127, 0.251, 10.3, 166, 0, 0], eq: [-3, -3, -3, -3, -3, -3, -3, -3, -3, -3, -6.5, -5.5, -2.5, 4.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7.5, 2.5, 2.5, 2.5, 2.5, 2.5], vol: 0.0484, /*fit*/ loud: .9, flow: 0.585, burn: 0.85, name: "Volkswerk 1.9 TD", kind: "diesel four", bore: 79.5, stroke: 95.5, rod: 144, cr: 19, cam: [12,25,38,12], valve: [.115,.09], at: even([1,3,4,2]), group: [0,1,1,0], run: [.14,.10,.10,.14], sec: [.06,.06], main: 2.8, d: [32,42,50], idle: 880, lim: 4800, diesel: true, turbo: 1, muffler: [16,.55,.3], nm: [235,1900], hp: [110,4150]},
  rb26: {air: 0.6, leak: 0.3, leak2: 0.513, still: 1.46, mix: [63.1, 18.8, 0.251, 301, 0, 0], eq: [13, 13, 13, 12, 11.5, 11, 9, 8, 8, 7, 4.5, 4.5, 7.5, 11, 10.5, 10.5, 10.5, 10.5, 10.5, 10.5, 10.5, 5.5, 5.5, 5.5, 5.5, 5.5], vol: 0.00437, /*fit*/ rough: 2, flow: 0.495, burn: 0.7, name: "Skyliner GT-R 2.6 Twin Turbo", kind: "straight six", bore: 86, stroke: 73.7, rod: 121.5, cr: 8.5, cam: [10,52,52,10], valve: [.18,.135], at: even([1,5,3,6,2,4]), group: [0,0,0,1,1,1], run: [.16,.14,.12,.12,.14,.16], sec: [.5,.62], main: 2.6, d: [40,55,75], idle: 900, lim: 8000, turbo: .8, muffler: [6,.5,.5], nm: [368,4400], hp: [280,6800]},
  rx7: {air: 0.6, leak: 0.3, leak2: 0.513, still: 2.04, mix: [5.31, 7.94, 7.94, 159, 0, 0], eq: [13, 13, 13, 13, 12.5, 13, 11.5, 8.5, 8.5, 9, 9, 10.5, 11.5, 10.5, 11, 11, 11, 11, 11, 11, 11, 6, 6, 6, 6, 6], vol: 0.00843, /*fit*/ rough: 2, flow: 0.495, burn: 0.6, name: "RZ-7 1.3 Twin Rotor", kind: "two rotors", rotary: true, bore: 100, stroke: 654e-6 / (Math.PI / 4 * .01) * 1000, rod: 900, cr: 9, cam: [-24,33,50,32], valve: [.17,.16], at: [0,240,480,120,360,600], group: [0,1], map: [0,0,0,1,1,1], run: [.22,.26], sec: [.2,.2], main: 2.8, d: [48,60,75], idle: 900, lim: 8000, turbo: .7, muffler: [6,.45,.55], nm: [294,5000], hp: [255,6500]},
}

class Pipe {
  constructor(length, area, speed, gain = .98, cut = 9000, steep = 0, leak = 0) {
    this.lk = leak; this.fl = 0; this.bl = 0
    this.st = steep * 1.17 / (GA * P0)
    this.f = new Float64Array(LEN); this.b = new Float64Array(LEN); this.d = length / speed * FS; this.z = speed / area; this.a = area
    this.gain = gain; this.k = 1 - Math.exp(-TAU * cut / FS); this.fo = 0; this.bo = 0
  }
  read(w) { // what arrives at both ends. A loud wave travels faster, so pulses get steeper on the way
    let s = this.st * this.fo; s = s < -.12 ? -.12 : s > .3 ? .3 : s
    let d = this.d * (1 - s), i = d | 0, x = d - i
    let v = (this.f[(w - i) & (LEN - 1)] * (1 - x) + this.f[(w - i - 1) & (LEN - 1)] * x) * this.gain; this.fl += this.k * (v - this.fl); this.fo = this.fl + this.lk * (v - this.fl)
    d = this.d; i = d | 0; x = d - i
    v = (this.b[(w - i) & (LEN - 1)] * (1 - x) + this.b[(w - i - 1) & (LEN - 1)] * x) * this.gain; this.bl += this.k * (v - this.bl); this.bo = this.bl + this.lk * (v - this.bl)
  }
}
function flow(pu, tu, pd, a, lim) { // gas through a hole, choked when it goes faster than sound
  let q = pd / pu; q = q < .54 ? 0 : (q - .54) / .46
  const m = a * pu / Math.sqrt(RG * tu) * .673 * Math.sqrt(1 - q * q); return m < lim ? m : lim
}

class Sim {
  constructor(e, sport = false) {
    const n = this.n = e.at.length, nr = e.run.length, ar = d => Math.PI / 4 * (d / 1000) ** 2; this.e = e; this.sport = !!sport; this.seed = 7
    const B = e.bore / 1000, H = e.stroke / 1000; this.l = e.rod / 1000; this.r = H / 2; this.ap = Math.PI / 4 * B * B; this.vd = this.ap * H; this.vc = this.vd / (e.cr - 1); this.B = B
    this.turn = e.rotary ? 2 / 3 : 1; this.snap = e.rotary ? .3 : .8; this.map = e.map || e.at.map((_, i) => i)
    const fl = e.flow || 1; this.avi = this.ap * e.valve[0] * fl; this.ave = this.ap * e.valve[1] * fl; this.eta = e.burn || .74
    const t = !!e.turbo, [mA, mL] = e.muffler
    this.ex = e.run.map(x => new Pipe(x, ar(e.d[0]), 600, .97, 8000, .6)); this.sec = e.sec.map(x => new Pipe(x, ar(e.d[1]), 560, .97, 6000, .4))
    const D = ar(e.d[2]), box = [[3, .33, .92, 350], [mA * .3, mL * .85, .92, 350]], lk = sport ? e.leak2 || .3 : e.leak || 0
    this.chain = [new Pipe(e.main * .45, D, 520, (t ? .85 : .9), t ? 1600 : 2600), new Pipe(box[0][1], box[0][0] * D, 480, box[0][2], box[0][3], 0, lk), new Pipe(e.main * .55, D, 460, .9, 3000), new Pipe(box[1][1], box[1][0] * D, 430, box[1][2], box[1][3], 0, lk), new Pipe(.4, D, 410, .97, 8000)]
    this.main = this.chain[0]; this.tail = this.chain[4]
    this.inr = e.run.map(() => new Pipe(e.rotary || e.diesel ? .22 : .34, 1.25 * ar(e.d[0]), 345, 1)); this.duct = new Pipe(.55, 1.6 * ar(e.d[2]), 345, .93, 1500)
    this.athr = .75 * this.duct.a; this.vol = 1.3 * n * this.vd * (e.rotary ? .5 : 1); this.group = e.group
    this.S = [0, 1].map(g => this.sec[g].a + e.group.filter(x => x == g).length * this.ex[0].a); this.J = this.sec[0].a + this.sec[1].a + this.main.a
    this.ph = Float64Array.from(e.at); this.V = this.ph.map(a => this.volume(a * RAD)); this.p = new Float64Array(n).fill(P0); this.m = this.V.map(v => P0 * v / (RG * 500)); this.fr = this.m.map(x => x * .5)
    this.Q = new Float64Array(n); this.xb = new Float64Array(n); this.own = Float64Array.from({length: n}, () => 1 + (e.uneven || .03) * this.gauss()); this.lash = this.own.map(x => x); this.me = new Float64Array(nr); this.mi = new Float64Array(nr)
    this.pp = e.diesel ? 0 : -.5 * P0; this.bst = 0; this.lt = 0; this.w = 0; this.rpm = e.idle; this.thr = 0; this.fuel = 1; this.torque = 0; this.dp = 0; this.mouth = 0; this.out = 0
  }
  rand() { this.seed = (this.seed * 1103515245 + 12345) & 0x7fffffff; return this.seed / 0x7fffffff }
  gauss() { return (this.rand() + this.rand() + this.rand() + this.rand() - 2) * 1.73 }
  volume(a) { const s = this.r * Math.sin(a); return this.vc + this.ap * (this.r * (1 - Math.cos(a)) + this.l - Math.sqrt(this.l * this.l - s * s)) }
  step() {
    const e = this.e, w = this.w, die = !!e.diesel, rpm = this.rpm, [ivo, ivc, evo, evc] = rpm > (e.vtec || 1e9) ? e.cam2 : e.cam
    for (const p of this.ex) p.read(w); for (const p of this.sec) p.read(w); for (const p of this.inr) p.read(w); for (const p of this.chain) p.read(w); this.duct.read(w)
    this.me.fill(0); this.mi.fill(0); let dps = 0, wk = 0; const dth = rpm * 6 * DT * this.turn
    for (let c = 0; c < this.n; c++) {
      const old = this.ph[c]; let a = old + dth; if (a >= 720) a -= 720; this.ph[c] = a
      const V = this.V[c], V2 = this.volume(a * RAD), dV = V2 - V, p = this.p[c]; let m = this.m[c], fr = this.fr[c], T = p * V / (m * RG); T = T < 250 ? 250 : T > 3000 ? 3000 : T
      const k = this.map[c], ex = this.ex[k], inr = this.inr[k], stiff = GA * RG * T * DT / V2; let me = 0, mi = 0
      let x = (a - 180 + evo) / (180 + evo + evc)
      if (x > 0 && x < 1) { let q = P0 + 2 * ex.bo; if (q < 2e4) q = 2e4; const A = this.ave * this.lash[c] * Math.sin(Math.PI * x) ** this.snap, d = p - q, lim = Math.abs(d) / (ex.z + stiff); me = d > 0 ? flow(p, T, q, A, lim) : -flow(q, 800, p, A, lim) }
      x = (a - 360 + ivo) / (180 + ivo + ivc)
      if (x > 0 && x < 1) { let q = P0 + 2 * inr.bo; if (q < 1e4) q = 1e4; const A = this.avi * Math.sin(Math.PI * x) ** this.snap, d = q - p, lim = Math.abs(d) / (inr.z + stiff); mi = d > 0 ? flow(q, 310, p, A, lim) : -flow(p, T, q, A, lim) }
      if (a >= 540 + ivc && old < 540 + ivc) this.Q[c] = fr * 3e6 * this.eta * (die ? .10 + .52 * this.thr : 1) * (1 + (this.own[c] - 1) * (this.thr < .15 ? 5 - 26 * this.thr : 1)) * /* no two cylinders are the same, and at idle you hear it */ (1 + (rpm < 1500 ? .16 : .03) * (die ? .4 : 1) * this.gauss()) * this.fuel
      if (a >= 540 + ivc && old < 540 + ivc) this.lash[c] = 1 + (e.rough || 1) * ((this.own[c] - 1) * 5 + .10 * this.gauss()) * Math.max(0, 1 - rpm / 3000) // no two valves and no two breaths are the same, you hear it most at idle
      const b = a > 540 ? a - 720 : a; let burnt = 0
      if (b < 175) { // how much has burnt by now; a diesel starts with a bang
        const s = die ? -6 : -24 - 6 * Math.min(rpm / 6000, 1); let y = (b - s) / 62; y = y < 0 ? 0 : y > 1 ? 1 : y
        if (die) { let z = (b - s) / (.0051 * rpm); z = z < 0 ? 0 : z > 1 ? 1 : z; const bang = .24 - .17 * this.thr; /* a cold idling diesel knocks, a loaded one burns softly */ burnt = bang * (1 - Math.exp(-5 * z * z * z)) + (1 - bang) * (1 - Math.exp(-5 * y * y)) } else burnt = 1 - Math.exp(-5 * y * y * y)
      }
      const dq = burnt > this.xb[c] ? (burnt - this.xb[c]) * this.Q[c] : 0; this.xb[c] = burnt
      const cool = 500 * (2 * this.ap + 4 * V2 / this.B) * (T - 450) * DT, share = fr / m
      let p2 = (GA - 1) * (p * V / (GA - 1) - p * dV + dq - cool + ((mi > 0 ? mi * 310 : mi * T) - (me > 0 ? me * T : me * 800)) * CP * DT) / V2; if (!(p2 > 5e3)) p2 = 5e3
      m += (mi - me) * DT; if (m < 1e-7) m = 1e-7; fr += ((mi > 0 ? mi : mi * share) - (me > 0 ? me : 0) * share) * DT; if (fr < 0 || (b > 60 && b < 120)) fr = 0
      wk += ((p + p2) / 2 - P0) * dV; dps += p2 - p; this.p[c] = p2; this.m[c] = m; this.fr[c] = fr; this.V[c] = V2; this.me[k] += me; this.mi[k] += mi
    }
    this.torque = wk / (rpm * TAU / 60 * DT); this.dp = dps
    // exhaust: runners into two pipes, into one, through the muffler, out of the tail
    const n1 = (w + 1) & (LEN - 1), s0 = this.sec[0], s1 = this.sec[1], M = this.main, L = this.tail
    let j0 = s0.a * s0.bo, j1 = s1.a * s1.bo; for (let k = 0; k < this.ex.length; k++) { const p = this.ex[k]; if (this.group[k]) j1 += p.a * p.fo; else j0 += p.a * p.fo }
    j0 *= 2 / this.S[0]; j1 *= 2 / this.S[1]
    for (let k = 0; k < this.ex.length; k++) { const p = this.ex[k], q = this.inr[k]; p.f[n1] = p.bo + p.z * this.me[k]; p.b[n1] = (this.group[k] ? j1 : j0) - p.fo; q.f[n1] = q.bo - q.z * this.mi[k] }
    s0.f[n1] = j0 - s0.bo; s1.f[n1] = j1 - s1.bo; const j = 2 * (s0.a * s0.fo + s1.a * s1.fo + M.a * M.bo) / this.J; s0.b[n1] = j - s0.fo; s1.b[n1] = j - s1.fo; M.f[n1] = j - M.bo
    for (let k = 0; k < 4; k++) { const a = this.chain[k], b = this.chain[k + 1], u = 2 * (a.a * a.fo + b.a * b.bo) / (a.a + b.a); a.b[n1] = u - a.fo; b.f[n1] = u - b.bo }
    this.lt += .55 * (L.fo - this.lt); L.b[n1] = -.7 * this.lt; this.out = (L.fo + .7 * this.lt) / L.z // kg/s at the tip
    // intake: runners from the plenum, throttle, duct
    let into = 0; for (const q of this.inr) { q.b[n1] = this.pp / 2 - .93 * (q.fo - this.pp / 2); into += (q.fo - q.b[n1]) / q.z }
    this.bst += ((e.turbo || 0) * 1e5 * this.thr * Math.min(rpm / (.45 * e.lim), 1) - this.bst) * DT / .12
    const D = this.duct, pu = Math.max(P0 + this.bst + 2 * D.bo, 1e4), pd = Math.max(P0 + this.pp, 1e4), dd = pu - pd, A = this.athr * (die ? 1 : .0015 + .9985 * this.thr ** 1.5), lim = Math.abs(dd) / (D.z + 1.3 * RG * 310 * DT / this.vol)
    const mt = dd > 0 ? flow(pu, 310, pd, A, lim) : -flow(pd, 310, pu, A, lim)
    this.pp += 1.3 * RG * 310 / this.vol * (into + mt) * DT; D.f[n1] = D.bo - D.z * mt; D.b[n1] = -.93 * D.fo; this.mouth = 1.93 * D.fo / D.z; this.w = n1
  }
  friction() { const e = this.e; return (.7 + .00012 * this.rpm + 2.2e-8 * this.rpm ** 2 + (e.diesel ? .5 : 0)) * 1e5 * this.n * this.vd * this.turn / (2 * TAU) }
}

const BANDS = Array.from({length: 26}, (_, i) => 40 * 2 ** (i / 3))
class Voice { // what your ears get: tail, intake, the engine block and its fans and belts
  constructor(sim, eq = 1) {
    this.s = sim; const e = sim.e; this.u = 0; this.i = 0; this.n1 = 0; this.n2 = 0; this.n3 = 0; this.hp = 0; this.hx = 0; this.wh = 0; this.dl = 0; this.env = .02; this.ex = 0; this.tick = 0
    this.l1 = 0; this.l2 = 0; this.vol = e.vol || 0; this.loud = (e.loud || 1) * (sim.sport ? .125 : .085); this.pw = 1e-4; this.mix = e.mix || [1, 1, 1, 1, 1, 1]; this.st = new Float64Array(6); this.b1 = 0; this.b2 = 0; this.be = 0; this.bs = 0
    this.res = [[620, .982, 1], [1050, .975, 1], [1500, .97, .9], [2150, .962, .8], [2900, .955, .7], [3900, .945, .5]].map(([f, r, g]) => [2 * r * Math.cos(TAU * f / FS), -r * r, g * (1 - r), 0, 0])
    this.eq = (eq && e.eq || []).map((g, i) => { const A = 10 ** (g / 40), w = TAU * BANDS[i] / FS, al = Math.sin(w) / 8.6, c = -2 * Math.cos(w), n = 1 + al / A; return [(1 + al * A) / n, c / n, (1 - al * A) / n, c / n, (1 - al / A) / n, 0, 0, 0, 0] }).filter((_, i) => Math.abs(e.eq[i]) > .4) // the last bit of colour, measured on the real car
  }
  raw() { // six layers: tail, intake, block, rattle, blown gas, fans and belts
    const s = this.s, m = this.mix, L = this.st; s.step(); const ex = (s.out - this.u) * FS, inn = (s.mouth - this.i) * FS; this.u = s.out; this.i = s.mouth
    const w = Math.random() * 2 - 1; this.n1 += .30 * (w - this.n1); this.n2 += .02 * (this.n1 - this.n2); this.n3 += .09 * (w - this.n3)
    const v = s.out / s.tail.a / 60, r = s.rpm / 3000; let mech = 0; const x = s.dp - this.dl; this.dl = s.dp
    for (const q of this.res) { const y = x * q[2] + q[0] * q[3] + q[1] * q[4]; q[4] = q[3]; q[3] = y; mech += y }
    this.be = Math.max(this.be * .9925, Math.abs(x) * (.6 + .8 * Math.random())) // every bang shakes everything that is bolted on: a 3 ms burst of noise
    this.b1 += .35 * (w - this.b1); this.b2 += .11 * (this.b1 - this.b2)
    this.ex += .5 * (ex - this.ex); L[0] = this.ex * .04 * (.3 + .7 * Math.min(1 + s.pp / P0, 1)); /* off the gas it goes quiet */ L[1] = inn * .004; L[2] = mech * 5e-5; L[3] = (this.b1 - this.b2) * (s.e.air ? 3000 * ((this.bs += .05 * (this.be - this.bs)) / 3000) ** s.e.air : this.be) * 2e-5; L[4] = this.n3 * Math.min(v * v, 9) * .8; L[5] = (this.n1 - this.n2) * .010 * (.35 + Math.min(r * r, .7))
    let y = 0; for (let k = 0; k < 6; k++) y += L[k] * m[k]
    if (s.e.turbo) { this.wh += TAU * (900 + 1900 * s.bst / 1e5 + 1100 * s.rpm / s.e.lim) * DT; y += (this.vol ? 1 / this.vol : 0) * (Math.sin(this.wh) * (s.bst / 1e5) ** 2 * .011 + (s.thr < .1 ? (this.n1 - this.n2) * Math.min(s.bst / 1e5, 1) * .3 : 0)) }
    return y
  }
  next() {
    let y = this.raw(); this.hp = .996 * (this.hp + y - this.hx); this.hx = y; y = this.hp
    for (const q of this.eq) { const o = q[0] * y + q[1] * q[5] + q[2] * q[6] - q[3] * q[7] - q[4] * q[8]; q[6] = q[5]; q[5] = y; q[8] = q[7]; q[7] = o; y = o }
    this.l1 += .8 * (y - this.l1); this.l2 += .8 * (this.l1 - this.l2); if (!this.vol) return this.l2
    y = this.l2 * this.vol; this.pw += (y * y > this.pw ? 4e-4 : 6e-5) * (y * y - this.pw); return y * this.loud * (1 + ((this.s.e.still || 1) - 1) * Math.max(0, 1 - 5 * this.s.thr)) / Math.sqrt(Math.sqrt(this.pw) + .02 + .15 * this.pw) // halves the distance between quiet and loud, without touching the tone. Nothing above 10 kHz reaches a listener behind the car
  }
}
if (typeof module != "undefined") module.exports = {ENGINES, Sim, Voice, FS, BANDS}
