// Le logo de SŌZŌ : une seule source, toutes les tailles. Node seul, aucune bibliothèque.
// Un ovale et une vague violets sur un carré noir ; une plume de verre blanc, éclairée d'en haut à gauche comme une goutte d'eau.
import fs from 'node:fs'; import zlib from 'node:zlib';

// ── le dessin, dans un carré de 1024 ──────────────────────────────────────────
export const FORMES = {
  ovale: 'M512,130.5 C673.6,130.5 785.9,250.4 785.9,430.1 C785.9,609.9 673.6,729.7 512,729.7 C350.4,729.7 238.1,609.9 238.1,430.1 C238.1,250.4 350.4,130.5 512,130.5 Z',
  tige: 'M473.5,650.6 C447.8,674.1 422.7,697.3 396.4,725.5 L308.7,819.6 L328,836.7 L411.4,744.7 C435,718.7 458.5,691.2 484.2,665.5 Z',
  vague: 'M328,836.7 C351.5,814.3 383.6,816.4 424.3,833.5 C484.2,859.2 535.5,893.5 597.6,893.5 C663.9,893.5 711,845.3 737.8,790.7 L721.7,780 C702.5,816.4 667.1,833.5 619,820.7 C563.4,805.7 507.7,761.8 435,766.1 C394.3,768.3 364.3,783.2 336.5,808.9 Z',
  droite: 'M514.1,201.2 C586.9,233.3 642.5,301.7 659.7,380.9 C666.1,413 662.9,443 651.1,472.9 C662.9,461.2 673.6,446.2 681.1,426.9 C683.2,502.9 652.2,565 569.8,609.9 C597.6,605.6 622.2,594.9 644.7,574.6 C616.9,637.7 559.1,676.2 488.5,694.4 C458.5,701.9 435,710.5 413.6,725.5 C428.5,704.1 449.9,684.8 475.6,661.3 C544.1,599.2 595.5,513.6 595.5,404.5 C595.5,325.3 565.5,254.7 514.1,201.2 Z',
  gauche: 'M531.3,241.8 C552.7,282.5 559.1,323.1 550.5,359.5 C542,394.8 530.2,417.3 534.5,454.8 C527,441.9 520.6,428 519.5,409.8 C483.1,441.9 463.9,483.6 467.1,554.3 C458.5,542.5 453.1,529.7 452.1,513.6 C416.8,556.4 397.5,603.5 400.7,654.8 C401.8,682.7 400.7,699.8 394.3,714.8 C413.6,691.2 436,669.8 461.7,646.3 C529.1,586.4 577.3,502.9 578.3,404.5 C579.4,342.4 562.3,286.8 531.3,241.8 Z',
};
export const COULEURS = { noir: '#000000', haut: '#AD1FB5', bas: '#9C13A2', hautPetit: '#C033C8', basPetit: '#AB1CB2' };

// ── le réglage : plus l'icône s'affiche petite, plus les bordures épaississent et plus la plume s'éclaire ──
export function reglage(px) {
  if (px < 44) return { k: 1.08, trait: 0, nervure: 46, voile: .93, lueur: [0, 1, 1], couronne: [0, 1, 1], arc: 0, halo: 0, blanc: [1, 1], haut: COULEURS.hautPetit, bas: COULEURS.basPetit };
  const trait = Math.max(6, Math.min(20, 1330 / px)), u = (trait - 6) / 14, m = (a, b) => a + (b - a) * u, c = (a, b) => '#' + rvb(a).map((v, i) => Math.round(m(v, rvb(b)[i])).toString(16).padStart(2, '0')).join('');
  return { k: m(1, 1.06), trait, nervure: m(0, 36), voile: m(.07, .30), lueur: [m(.46, .60), m(35, 44), m(26, 30)], couronne: [m(.36, 0), 23, 16], arc: Math.max(0, .92 - 3 * u), halo: m(.16, 0), blanc: [m(.84, .95), 1], haut: c(COULEURS.haut, COULEURS.hautPetit), bas: c(COULEURS.bas, COULEURS.basPetit) };
}

// ── géométrie ─────────────────────────────────────────────────────────────────
const PAS = 36, borne = (v) => v < 0 ? 0 : v > 1 ? 1 : v, lisse = (a, b, v) => { const t = borne((v - a) / (b - a)); return t * t * (3 - 2 * t); }, rvb = (c) => [1, 3, 5].map((i) => parseInt(c.slice(i, i + 2), 16));
export const agrandir = (F, k) => Object.fromEntries(Object.entries(F).map(([n, d]) => [n, d.replace(/-?[\d.]+/g, (v) => +(512 + (v - 512) * k).toFixed(2))]));
function points(d, n = PAS) { const T = d.match(/[MLCZ]|-?[\d.]+/g), P = []; let i = 0, x = 0, y = 0, o = ''; const l = () => +T[i++]; while (i < T.length) { if (/[A-Z]/.test(T[i])) o = T[i++]; if (o === 'Z') break; if (o !== 'C') { x = l(); y = l(); P.push([x, y]); } else { const a = l(), b = l(), c = l(), e = l(), f = l(), g = l(); for (let k = 1; k <= n; k++) { const t = k / n, u = 1 - t; P.push([u * u * u * x + 3 * u * u * t * a + 3 * u * t * t * c + t * t * t * f, u * u * u * y + 3 * u * u * t * b + 3 * u * t * t * e + t * t * t * g]); } x = f; y = g; } } return P; }
const sommets = (d) => { const T = d.match(/[MLCZ]|-?[\d.]+/g), P = []; let i = 0, o = ''; while (i < T.length) { if (/[A-Z]/.test(T[i])) o = T[i++]; if (o === 'Z') break; if (o === 'C') i += 4; P.push([+T[i++], +T[i++]]); } return P; };
function versLigne(L) { const N = L.length - 1, S = new Float64Array(N * 5); for (let q = 0; q < N; q++) { const [ax, ay] = L[q], dx = L[q + 1][0] - ax, dy = L[q + 1][1] - ay; S.set([ax, ay, dx, dy, dx * dx + dy * dy || 1e-9], q * 5); } return (x, y) => { let m = 1e18; for (let i = 0; i < N * 5; i += 5) { const px = x - S[i], py = y - S[i + 1]; let t = (px * S[i + 2] + py * S[i + 3]) / S[i + 4]; t = t < 0 ? 0 : t > 1 ? 1 : t; const ex = px - t * S[i + 2], ey = py - t * S[i + 3], d = ex * ex + ey * ey; if (d < m) m = d; } return Math.sqrt(m); }; }
function versBord(P) { const L = versLigne([...P, P[0]]), N = P.length; return (x, y) => { let dans = false; for (let i = 0, j = N - 1; i < N; j = i++) { const a = P[i], b = P[j]; if ((a[1] > y) !== (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0]) dans = !dans; } const d = L(x, y); return dans ? d : -d; }; }
// distance au bord sur toute la grille ; les blocs loin du bord sont remplis d'un coup
function champ(P, W, e, loin = 0) { const D = versBord(P), a = new Float32Array(W * W).fill(-1e3), B = 16, r = B * e * .72; for (let by = 0; by < W; by += B) for (let bx = 0; bx < W; bx += B) { const c = D((bx + B / 2) * e, (by + B / 2) * e); if (Math.abs(c) > r + e * 2 + loin) { if (c > 0) for (let y = by; y < Math.min(W, by + B); y++) a.fill(1e3, y * W + bx, y * W + Math.min(W, bx + B)); continue; } for (let y = by; y < Math.min(W, by + B); y++) for (let x = bx; x < Math.min(W, bx + B); x++) a[y * W + x] = D((x + .5) * e, (y + .5) * e); } return a; }
function flou(a, W, s) { const r = Math.max(1, Math.round((Math.sqrt(4 * s * s + 1) - 1) / 2)), n = 1 / (2 * r + 1); let A = a; for (let p = 0; p < 3; p++) { const u = new Float32Array(W * W), o = new Float32Array(W * W), S = new Float32Array(W); for (let y = 0; y < W; y++) { let v = 0; const l = y * W; for (let x = 0; x < r; x++) v += A[l + x]; for (let x = 0; x < W; x++) { if (x + r < W) v += A[l + x + r]; if (x - r - 1 >= 0) v -= A[l + x - r - 1]; u[l + x] = v * n; } } for (let y = 0; y < r; y++) for (let x = 0; x < W; x++) S[x] += u[y * W + x]; for (let y = 0; y < W; y++) for (let x = 0; x < W; x++) { if (y + r < W) S[x] += u[(y + r) * W + x]; if (y - r - 1 >= 0) S[x] -= u[(y - r - 1) * W + x]; o[y * W + x] = S[x] * n; } A = o; } return A; }

// ── le rendu : taille en pixels → RVBA. options : coins (0 à .3), fond (carré noir), mono (une seule couleur), echelle, pour (taille d'affichage) ──
export function rendre(taille, options = {}) {
  const o = { ...reglage(options.pour || taille), coins: 0, fond: true, echelle: 1, interne: 1024, formes: FORMES, ...options }, F = agrandir(o.formes, o.k * o.echelle), z = o.k * o.echelle;
  const n = Math.max(1, Math.ceil(o.interne / taille)), W = taille * n, e = 1024 / W, N = W * W, mx = (A, B) => { for (let i = 0; i < N; i++) if (B[i] > A[i]) A[i] = B[i]; };
  const vi = new Float32Array(N).fill(-1e3), pl = new Float32Array(N).fill(-1e3); for (const c of ['ovale', 'tige', 'vague', 'barre']) if (F[c]) mx(vi, champ(points(F[c]), W, e)); for (const c of ['droite', 'gauche']) mx(pl, champ(points(F[c]), W, e, 60 * z));
  if (o.nervure) { const fin = (d) => points(d).slice(-3 * PAS), a = fin(F.droite), b = fin(F.gauche), D = versLigne(a.map((p, i) => [(p[0] + b[i][0]) / 2, (p[1] + b[i][1]) / 2]).filter((_, i) => i % 3 === 0)), r = o.nervure * z / 2; for (let y = 0; y < W; y++) for (let x = 0; x < W; x++) { const i = y * W + x; if (pl[i] > -e) pl[i] = Math.min(pl[i], D((x + .5) * e, (y + .5) * e) - r); } }
  const M = new Float32Array(N); for (let i = 0; i < N; i++) M[i] = borne(.5 + pl[i] / e);
  const px = new Float32Array(N * 4), rc = o.coins * 1024 * 1.22, noir = rvb(COULEURS.noir), ch = rvb(o.haut), cb = rvb(o.bas), mono = o.mono && rvb(o.mono);
  // lueur et couronne : le masque de la plume, flouté puis décalé vers la lumière ou à l'opposé
  const dedans = ([f, s, d]) => { if (!f || mono) return () => 0; const b = flou(M, W, s * z / e), dx = Math.round(d * z * .57 / e), dy = Math.round(d * z * .82 / e); return (x, y, sens) => { const X = x + sens * dx, Y = y + sens * dy; return lisse(.10, .92, 1 - (X < 0 || Y < 0 || X >= W || Y >= W ? 0 : b[Y * W + X])); }; };
  const lueur = dedans(o.lueur), couronne = dedans(o.couronne), creux = ['droite', 'gauche'].flatMap((c) => { const s = sommets(F[c]); return [s[2], s[4]]; }), dos = versLigne(points(F.droite).slice(0, 2 * PAS + 1)), [fx, fy] = points(F.droite)[Math.round(.72 * PAS)], foyer = [fx - 12 * z, fy + 8 * z];
  for (let y = 0; y < W; y++) for (let x = 0; x < W; x++) {
    const i = y * W + x, X = (x + .5) * e, Y = (y + .5) * e; let r = 0, g = 0, b = 0, a = 0, coin = 1; const pose = (R, G, B, op) => { if (op <= 0) return; if (op > 1) op = 1; const q = 1 - op; r = R * op + r * q; g = G * op + g * q; b = B * op + b * q; a = op + a * q; };
    if (rc) { const ax = Math.max(0, Math.abs(X - 512) - (512 - rc)) / rc, ay = Math.max(0, Math.abs(Y - 512) - (512 - rc)) / rc; if (ax > 0 && ay > 0) coin = borne(.5 + (1 - (ax ** 2.4 + ay ** 2.4) ** (1 / 2.4)) * rc / e); }
    const v = borne(.5 + vi[i] / e), m = M[i], d = pl[i];
    if (mono) pose(...mono, v * (1 - m));
    else {
      if (o.fond) pose(...noir, 1);
      if (v > 0) { const t = lisse(130, 800, 512 + (Y - 512) / z + (X - 512) / z * .3); pose(ch[0] + (cb[0] - ch[0]) * t, ch[1] + (cb[1] - ch[1]) * t, ch[2] + (cb[2] - ch[2]) * t, v); }
      if (d > -60 * z) {
        if (m < 1 && o.halo) pose(255, 255, 255, o.halo * v * Math.exp(-((Math.min(0, d) / (9 * z)) ** 2)) * (1 - m));   // un souffle de lumière, seulement sur le violet
        if (m > 0) {
          const l = lueur(x, y, 1);
          pose(24, 0, 30, m * o.couronne[0] * couronne(x, y, -1));                                                        // la couronne sombre, côté lumière
          pose(255, 255, 255, m * o.voile);                                                                              // le voile, presque rien
          pose(255, 255, 255, m * o.lueur[0] * l);                                                                       // la lueur blanche, à l'opposé
          if (o.arc) { const q = ((X - foyer[0]) ** 2 + (Y - foyer[1]) ** 2) / (58 * z) ** 2; if (q < 6) pose(255, 255, 255, m * o.arc * Math.exp(-q) * Math.exp(-(((dos(X, Y) - 20 * z) / (4.4 * z)) ** 2))); }   // un seul reflet, qui suit le dos de la plume
          let w = o.trait * z; for (const [cx, cy] of creux) { const q = ((X - cx) ** 2 + (Y - cy) ** 2) / (30 * z) ** 2; if (q < 6) w = Math.min(w, o.trait * z * (1 - .42 * Math.exp(-q))); }
          if (w) pose(255, 255, 255, m * borne(.5 + (w - d) / e) * (o.blanc[0] + (o.blanc[1] - o.blanc[0]) * lisse(.15, .85, l)));   // le contour lumineux
        }
      }
    }
    const j = i * 4; px[j] = r * coin; px[j + 1] = g * coin; px[j + 2] = b * coin; px[j + 3] = a * coin;
  }
  const s = new Uint8Array(taille * taille * 4); let h = 7; for (let y = 0; y < taille; y++) for (let x = 0; x < taille; x++) { let R = 0, G = 0, B = 0, A = 0; for (let v = 0; v < n; v++) for (let u = 0; u < n; u++) { const j = ((y * n + v) * W + x * n + u) * 4; R += px[j]; G += px[j + 1]; B += px[j + 2]; A += px[j + 3]; } if (!(A > 0)) continue; const j = (y * taille + x) * 4, c = (V, t) => Math.max(0, Math.min(255, Math.round(V / A + t))); h = h * 16807 % 2147483647; const t = !mono && R / A > 2 ? (h / 2147483647 - .5) * .9 : 0; s[j] = c(R, t); s[j + 1] = c(G, t); s[j + 2] = c(B, t); s[j + 3] = Math.round(255 * A / (n * n)); }
  return s;
}

// ── écrire un PNG, avec ou sans transparence ──────────────────────────────────
export function ecrire(f, t, px, alpha = true) {
  const c = alpha ? 4 : 3, l = Buffer.alloc((t * c + 1) * t); for (let y = 0, q = 0; y < t; y++) { q++; for (let x = 0; x < t; x++) for (let k = 0; k < c; k++) l[q++] = px[(y * t + x) * 4 + k]; }
  const T = Array.from({ length: 256 }, (_, n) => { let v = n; for (let k = 0; k < 8; k++) v = v & 1 ? 0xedb88320 ^ (v >>> 1) : v >>> 1; return v >>> 0; }), crc = (b) => { let v = ~0 >>> 0; for (const x of b) v = T[(v ^ x) & 255] ^ (v >>> 8); return (~v) >>> 0; };
  const m = (n, d) => { const b = Buffer.concat([Buffer.from(n), d]), r = Buffer.alloc(b.length + 8); r.writeUInt32BE(d.length, 0); b.copy(r, 4); r.writeUInt32BE(crc(b), b.length + 4); return r; }, i = Buffer.alloc(13); i.writeUInt32BE(t, 0); i.writeUInt32BE(t, 4); i[8] = 8; i[9] = alpha ? 6 : 2;
  fs.writeFileSync(f, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), m('IHDR', i), m('IDAT', zlib.deflateSync(l, { level: 9 })), m('IEND', Buffer.alloc(0))]));
}

// ── les versions vectorielles ─────────────────────────────────────────────────
export function svgIcone({ coins = .17 } = {}) {
  const F = FORMES, courbe = Array.from({ length: 11 }, (_, i) => +lisse(.10, .92, 1 - i / 10).toFixed(3)).join(' '), r = reglage(1024);
  // même recette que l'image : le masque flouté, décalé, retourné, puis teinté
  const dedans = (n, [f, s, d], sens, teinte) => `<feGaussianBlur in="SourceAlpha" stdDeviation="${s}"/><feOffset dx="${+(sens * d * .57).toFixed(1)}" dy="${+(sens * d * .82).toFixed(1)}"/><feComponentTransfer result="${n}m"><feFuncA type="table" tableValues="${courbe}"/></feComponentTransfer><feFlood flood-color="${teinte}" flood-opacity="${f}"/><feComposite in2="${n}m" operator="in" result="${n}"/>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" role="img" aria-label="SŌZŌ"><defs>
<linearGradient id="violet" gradientUnits="userSpaceOnUse" x1="430" y1="150" x2="610" y2="770"><stop offset="0" stop-color="${COULEURS.haut}"/><stop offset="1" stop-color="${COULEURS.bas}"/></linearGradient>
<linearGradient id="bord" gradientUnits="userSpaceOnUse" x1="470" y1="400" x2="590" y2="540"><stop offset="0" stop-color="#fff" stop-opacity=".86"/><stop offset="1" stop-color="#fff"/></linearGradient>
<linearGradient id="eclat" gradientUnits="userSpaceOnUse" x1="570" y1="258" x2="636" y2="386"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".5" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<clipPath id="plume"><path d="${F.droite}"/><path d="${F.gauche}"/></clipPath><clipPath id="aplat"><path d="${F.ovale}"/><path d="${F.tige}"/></clipPath>
<filter id="verre" filterUnits="userSpaceOnUse" x="270" y="80" width="540" height="770" color-interpolation-filters="sRGB">${dedans('c', r.couronne, 1, '#18001E')}${dedans('l', r.lueur, -1, '#fff')}<feFlood flood-color="#fff" flood-opacity="${r.voile}" result="v"/><feMerge><feMergeNode in="c"/><feMergeNode in="v"/><feMergeNode in="l"/></feMerge><feComposite in2="SourceAlpha" operator="in"/></filter>
<filter id="souffle" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="7"/></filter><filter id="reflet" x="-60%" y="-40%" width="220%" height="180%"><feGaussianBlur stdDeviation="2.6"/></filter></defs>
<rect width="1024" height="1024" rx="${Math.round(1024 * coins * 1.06)}" fill="${COULEURS.noir}"/>
<g fill="url(#violet)"><path d="${F.ovale}"/><path d="${F.tige}"/><path d="${F.vague}"/></g>
<g clip-path="url(#aplat)"><g fill="#fff" opacity=".26" filter="url(#souffle)"><path d="${F.droite}"/><path d="${F.gauche}"/></g><g fill="url(#violet)"><path d="${F.droite}"/><path d="${F.gauche}"/></g></g>
<g filter="url(#verre)"><path d="${F.droite}"/><path d="${F.gauche}"/></g>
<g clip-path="url(#plume)" fill="none"><path d="M566,256 C598,290 622,330 638,388" stroke="url(#eclat)" stroke-width="7.5" filter="url(#reflet)"/><g stroke="url(#bord)" stroke-linejoin="round" stroke-width="${2 * r.trait}"><path d="${F.droite}"/><path d="${F.gauche}"/></g></g></svg>`;
}
export const svgMarque = (couleur) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="212 104 600 816" role="img" aria-label="SŌZŌ"><defs><mask id="plume" maskUnits="userSpaceOnUse" x="212" y="104" width="600" height="816"><rect x="212" y="104" width="600" height="816" fill="#fff"/><path d="${FORMES.droite} ${FORMES.gauche}" fill="#000"/></mask></defs><g mask="url(#plume)" fill="${couleur}"><path d="${FORMES.ovale}"/><path d="${FORMES.tige}"/><path d="${FORMES.vague}"/></g></svg>`;

if (process.argv[1]?.endsWith('logo.mjs') && process.argv[2]) ecrire(process.argv[2], +process.argv[3] || 512, rendre(+process.argv[3] || 512, { coins: +process.argv[4] || 0 }));
