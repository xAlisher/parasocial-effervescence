# Turns the page into a film: the same picture, but the clock is stepped by hand.
import base64, qrcode
s=open('../index.html').read()
js=s[s.index("<script>\n")+9:s.index("</script>")]
def r(a,b):
    global js
    assert js.count(a)==1,(a,js.count(a)); js=js.replace(a,b)
r("const d = min(2, devicePixelRatio || 1)","const d = 3")
r("w = innerWidth; h = innerHeight; S = min(w * .315, h * .285)","w = 360; h = 640; S = w * .315 / .6")   # a fifth of the width falls away on each side
r("q = 2.5","q = 1.5")

# the slow air, in floating point: no steps, no grey residue
i=js.index("  air.globalCompositeOperation = 'source-over'"); j=js.index("  const send = dt",i)
js=js[:i]+"""  drift(ax, ay, grow, keep)
  const b = 1 + .27 * pulse(.6), airA = min(1, .72 * lung)
"""+js[j:]
r("  // The stranger, and the path","  develop(); dry.globalAlpha = airA; dry.drawImage(film.canvas, cx - cx * b, cy - cy * b, w * b, h * b)\n\n  // The stranger, and the path")
r("  swarms.forEach((s, j) => {\n    const r = ease","  dry.globalCompositeOperation = 'lighter'\n  swarms.forEach((s, j) => {\n    const r = ease")
r("const glow = (g, img, x, y, r, a) => { if (a > .004)","""const FW = 240, FH = 427, film = document.createElement('canvas').getContext('2d')
film.canvas.width = FW; film.canvas.height = FH
let now32 = new Float32Array(FW * FH * 3), old32 = new Float32Array(FW * FH * 3), photo = film.createImageData(FW, FH), grain = 1
const drift = (ax, ay, grow, keep) => {
  [now32, old32] = [old32, now32]; let o = 0
  for (let y = 0; y < FH; y++) {
    const sy = max(0, min(FH - 1.001, ay + (y + .5 - ay) / grow - .5)), y0 = sy | 0, fy = sy - y0
    for (let x = 0; x < FW; x++) {
      const sx = max(0, min(FW - 1.001, ax + (x + .5 - ax) / grow - .5)), x0 = sx | 0, fx = sx - x0
      const p = (y0 * FW + x0) * 3, q = p + FW * 3, a = (1 - fx) * (1 - fy) * keep, b = fx * (1 - fy) * keep, c = (1 - fx) * fy * keep, d = fx * fy * keep
      for (let k = 0; k < 3; k++) now32[o++] = old32[p + k] * a + old32[p + 3 + k] * b + old32[q + k] * c + old32[q + 3 + k] * d
    }
  }
}
const splat = (rgb, x, y, r, a) => {
  for (let j = max(0, floor(y - r)); j < min(FH, y + r); j++) for (let i = max(0, floor(x - r)); i < min(FW, x + r); i++) {
    const d = hypot(i + .5 - x, j + .5 - y) / r; if (d >= 1) continue
    const v = a * (exp(-d * d * 60) + .16 * (1 - d) ** 3), o = (j * FW + i) * 3
    now32[o] += rgb[0] * v; now32[o + 1] += rgb[1] * v; now32[o + 2] += rgb[2] * v
  }
}
const develop = () => {
  const px = photo.data
  for (let i = 0, o = 0; i < now32.length; i += 3, o += 4) {
    grain = (grain * 16807) % 2147483647; const g = grain / 2147483647 - .5
    for (let k = 0; k < 3; k++) px[o + k] = 235 * (1 - exp(-now32[i + k] / 235)) + g
    px[o + 3] = 255
  }
  film.putImageData(photo, 0, 0)
}
const glow = (g, img, x, y, r, a) => { if (g === wet) { if (a > 1e-5) splat(img.rgb, x, y, r, a) } else if (a > .004)""")
r("g.fillStyle = f; g.fillRect(0, 0, 128, 128); return c","g.fillStyle = f; g.fillRect(0, 0, 128, 128); c.rgb = hue.split(',').map(Number); return c")
js=js[:js.index("// ---- time ---")]+r"""
for (const _ of live());
const D = 9.5, N = 5.5, V = 241.5, C = 8, Q = 11    // description, name, the piece, credits, the door
const CODE = 'QRCODE'.split(' ')
const say = (lines, size, y, lead, a) => {
  dry.globalCompositeOperation = 'source-over'; dry.globalAlpha = max(0, a); dry.fillStyle = '#dfe9d8'
  dry.textAlign = 'center'; dry.font = `300 ${size}px Spline, "DejaVu Sans Mono", monospace`
  lines.forEach((l, i) => dry.fillText(l, w / 2, y + i * lead)); dry.globalAlpha = 1
}
const black = a => { dry.globalCompositeOperation = 'source-over'; dry.globalAlpha = a; dry.fillStyle = '#000'; dry.fillRect(0, 0, w, h); dry.globalAlpha = 1 }
const inout = (t, len, f = .9) => ease(0, f, t) * (1 - ease(len - f, len, t))
window.TOTAL = D + N + V + C + Q
window.paint = T => {
  if (T < D) { black(1); say(['Sound and light solve', 'the same equation, written by', 'Yoshiki Kuramoto in 1975.', '', '298 lines of Csound,', '192 lines of JavaScript.', '', 'No samples,', 'no recorded instruments.'], 14.5, 228, 24, .9 * inout(T - .4, D - .8)); return }
  T -= D
  if (T < N) { black(1); const a = inout(T, N - .4); say(['Nobody Conducts'], 31, 312, 0, a); say(['for 32 fireflies'], 14.5, 346, 0, .82 * a); return }
  T -= N
  if (T < V) {
    draw(T, 1 / 60)
    say([$('line').textContent], 10.5, 578, 0, .42 * ease(0, 2, T) * (1 - ease(V - 4, V - 2, T)))
    if (T > V - 2) black(ease(V - 2, V - .1, T)); return
  }
  T -= V
  if (T < C) { black(1); say(['Written in code by Claude', 'Directed by Alisher', '', 'after Yoshiki Kuramoto'], 14.5, 286, 28, .9 * inout(T - .5, C - .7)); return }
  T -= C
  const a = inout(T - .2, Q - .5), m = 5, size = (CODE.length + 8) * m, x = (w - size) / 2, y = 196
  black(1)
  dry.globalAlpha = a; dry.fillStyle = '#dfe9d8'; dry.beginPath(); dry.roundRect(x, y, size, size, 8); dry.fill(); dry.fillStyle = '#000'
  CODE.forEach((row, j) => [...row].forEach((c, i) => { if (c == '1') dry.fillRect(x + (i + 4) * m, y + (j + 4) * m, m, m) }))
  dry.globalAlpha = 1
  say(['Parasocial Effervescence'], 20, 428, 0, a); say(['effervescence.alisher.xyz'], 14.5, 458, 0, .82 * a)
}
window.shoot = (from, n) => { const o = []; for (let i = 0; i < n; i++) { paint((from + i) / 60); o.push(sky.toDataURL('image/jpeg', .95).slice(23)) } return o }
window.warm = (from, n) => { for (let i = from - n; i < from; i++) paint(i / 60) }
}
"""
code=qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_M,border=0); code.add_data('https://effervescence.alisher.xyz'); code.make(fit=True)
js=js.replace('QRCODE',' '.join(''.join('1' if c else '0' for c in row) for row in code.get_matrix()))
font=lambda f:base64.b64encode(open('font/package/files/'+f,'rb').read()).decode()
open('film.html','w').write('<!DOCTYPE html><meta charset="utf-8"><style>@font-face{font-family:Spline;font-weight:300;src:url(data:font/woff2;base64,'+font('spline-sans-mono-latin-300-normal.woff2')+')}body{margin:0;font-family:Spline}</style><canvas id="sky"></canvas><i id="line">.</i><script>'+js+'</script>')
