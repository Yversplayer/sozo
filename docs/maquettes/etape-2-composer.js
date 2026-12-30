/* Mise en lignes « comme un livre imprimé » : toutes les lignes du paragraphe sont
   choisies ensemble (méthode de Knuth et Plass, simplifiée), avec coupures de mots,
   et une lettrine calée sur les lignes de base. Prototype de ce que fera l'application. */
(async () => {
  const bloc = document.querySelector('.rd-text'), W = bloc.clientWidth;
  const FS = +(new URLSearchParams(location.search).get('fs') || document.body.dataset.fs || 21), LH = Math.round(FS * 1.62 * 100) / 100, GAP = FS * 0.62;
  const police = (t) => `400 ${t}px "Cormorant Garamond"`;
  await Promise.all([document.fonts.load(police(FS), 'aéœ'), document.fonts.load(police(90), 'D')]);
  const sonde = document.createElement('span'); sonde.style.cssText = `position:absolute;visibility:hidden;white-space:pre;font:${police(FS)};letter-spacing:0;word-spacing:0`; document.body.appendChild(sonde);
  const cache = new Map();
  const larg = (s) => { if (!cache.has(s)) { sonde.textContent = s; cache.set(s, sonde.getBoundingClientRect().width); } return cache.get(s); };
  const ctx = document.createElement('canvas').getContext('2d');
  const haut = (c, t) => { ctx.font = police(t); return ctx.measureText(c); };
  const ESP = larg('n n') - larg('nn'), TIRET = '-';
  const ETIRE = ESP * 0.55, SERRE = ESP * 0.22;

  function lignes(texte, largeur) {
    const mots = texte.split(' ').map((m) => m.split('\u00AD'));
    // points de rupture : [mot, morceau] = la ligne suivante commence là
    const pts = [[0, 0]]; mots.forEach((m, i) => { for (let j = 1; j < m.length; j++) pts.push([i, j]); if (i < mots.length - 1) pts.push([i + 1, 0]); }); pts.push([mots.length, 0]);
    const contenu = (a, b) => { // texte entre deux ruptures
      const out = []; const [i0, j0] = a, [i1, j1] = b;
      for (let i = i0; i <= Math.min(i1, mots.length - 1); i++) { const d = i === i0 ? j0 : 0, f = i === i1 ? j1 : mots[i].length; if (f > d) out.push(mots[i].slice(d, f).join('')); }
      return { mots: out, coupe: j1 > 0 };
    };
    const best = [{ c: 0, n: 0, prec: -1, coupe: false }];
    // le coût dépend du numéro de ligne (lettrine) : on garde un état par ligne
    const etats = new Map([['0|0', { c: 0, prec: null, coupe: false }]]);
    let front = [[0, 0]]; let fin = null;
    while (front.length) {
      const suiv = new Map();
      for (const [p, n] of front) {
        const e = etats.get(p + '|' + n);
        for (let q = p + 1; q < pts.length; q++) {
          const L = contenu(pts[p], pts[q]), t = L.mots.join(' ') + (L.coupe ? TIRET : ''), nat = larg(t), dispo = largeur(n), esp = L.mots.length - 1, der = q === pts.length - 1;
          if (nat - esp * SERRE > dispo) break;
          const reste = dispo - nat;
          let r = reste >= 0 ? (esp ? reste / (esp * ETIRE) : 9) : reste / (esp * SERRE);
          if (der && reste >= 0) r = 0;
          let c = (1 + 100 * Math.abs(r) ** 3 + (L.coupe ? 60 : 0)) ** 2;
          if (L.coupe && e.coupe) c += 20000;                       // pas deux coupures de suite
          if (der && nat < dispo * 0.22) c += 60000;                 // éviter une dernière ligne trop courte
          if (der && pts[p][1] > 0) c += 200000;                    // jamais un bout de mot seul à la fin
          const k = q + '|' + (n + 1), v = e.c + c;
          if (!suiv.has(k) || suiv.get(k).c > v) suiv.set(k, { c: v, prec: p + '|' + n, coupe: L.coupe, L, reste, esp, der });
        }
      }
      front = [];
      for (const [k, v] of suiv) { etats.set(k, v); const [q, n] = k.split('|').map(Number); if (q === pts.length - 1) { if (!fin || v.c < fin.c) fin = v; } else front.push([q, n]); }
    }
    const out = []; for (let e = fin; e && e.L; e = etats.get(e.prec)) out.unshift(e);
    return out;
  }

  const paras = [...bloc.querySelectorAll('p')].map((p) => p.textContent);
  bloc.innerHTML = ''; bloc.style.position = 'relative';
  let y = 0; const mesures = [];
  // la ligne de base dans une ligne de hauteur LH
  const m0 = haut('H', FS), asc = m0.fontBoundingBoxAscent, desc = m0.fontBoundingBoxDescent, base = (LH - (asc + desc)) / 2 + asc, cap = m0.actualBoundingBoxAscent;
  paras.forEach((t, k) => {
    let retrait = () => 0;
    if (k === 0) {
      const c = t[0], cible = LH + cap, r = haut(c, 100).actualBoundingBoxAscent / 100, taille = cible / r, m = haut(c, taille);
      const s = document.createElement('span'); s.textContent = c; s.className = 'mq-lettrine';
      const x = -(-m.actualBoundingBoxLeft), bA = m.fontBoundingBoxAscent, bD = m.fontBoundingBoxDescent;
      s.style.cssText = `position:absolute;left:${m.actualBoundingBoxLeft}px;top:${base + LH - bA}px;font:400 ${taille}px/${bA + bD}px "Cormorant Garamond";color:var(--gold-text)`;
      bloc.appendChild(s);
      const l = m.actualBoundingBoxRight + m.actualBoundingBoxLeft + FS * 0.3; retrait = (n) => (n < 2 ? l : 0); t = t.slice(1);
    }
    lignes(t, (n) => W - retrait(n)).forEach((e, n) => {
      const d = document.createElement('div'); d.textContent = e.L.mots.join(' ') + (e.L.coupe ? TIRET : '');
      const lettres = d.textContent.length; let ls = 0, ws = 0;
      if (!e.der || e.reste < 0) { ls = e.reste > 0 ? Math.min(0.012 * FS, (e.reste * 0.3) / lettres) : 0; ws = e.esp ? (e.reste - ls * lettres) / e.esp : 0; }
      d.style.cssText = `position:absolute;left:${retrait(n)}px;top:${y}px;height:${LH}px;font:400 ${FS}px/${LH}px "Cormorant Garamond";white-space:pre;letter-spacing:${ls}px;word-spacing:${ws}px`;
      bloc.appendChild(d); mesures.push([d.textContent, +(1 + (ws + 0) / ESP).toFixed(2)]); y += LH;
    });
    y += GAP;
  });
  bloc.style.height = y + 'px';
  document.title = JSON.stringify({ FS, W, mesures });
})();
