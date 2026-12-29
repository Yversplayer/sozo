/* Les règles de position, sans aucun écran : elles seront réécrites telles quelles dans l'application.
   Une position = chapitre, paragraphe (b), signe (c), les 32 signes qui suivent (mots), la part du chapitre déjà lue (part), l'heure et l'appareil. */
const POSITION = {
  /* L'auteur a pu corriger son texte depuis la dernière lecture : on cherche les mots, pas seulement l'endroit. */
  retrouver(p, chapitres) {
    const txt = (ch, b) => { const x = chapitres[ch] && chapitres[ch].b && chapitres[ch].b[b]; return x && 'pqh'.includes(x[0]) ? x[1] : ''; };
    if (p.mots ? txt(p.ch, p.b).startsWith(p.mots, p.c) : txt(p.ch, p.b)) return { ch: p.ch, b: p.b, c: p.c, sur: 'exact' };
    const cherche = (mots, ch) => { let m = null; (chapitres[ch].b || []).forEach((_, b) => { const c = txt(ch, b).indexOf(mots); if (c >= 0 && (!m || Math.abs(b - p.b) < Math.abs(m.b - p.b))) m = { ch, b, c }; }); return m; };
    const ordre = chapitres.map((_, i) => i).filter((i) => chapitres[i].b).sort((a, b) => Math.abs(a - p.ch) - Math.abs(b - p.ch));
    for (const mots of p.mots ? [p.mots, p.mots.slice(0, 18)] : []) if (mots.length >= 12) for (const ch of ordre) { const m = cherche(mots, ch); if (m) return { ...m, sur: 'retrouvé' }; }
    const ch = chapitres[p.ch] && chapitres[p.ch].b ? p.ch : ordre[0], L = chapitres[ch].b.map((_, b) => txt(ch, b).length), but = (p.part || 0) * L.reduce((s, x) => s + x, 0);
    let b = 0, s = 0; while (b < L.length - 1 && s + L[b] <= but) s += L[b++]; return { ch, b, c: 0, sur: 'environ' };
  },
  /* Deux appareils : la lecture la plus récente gagne. Si l'autre était plus loin, on le dit, sans jamais sauter tout seul. */
  choisir(ici, ailleurs, mots) {
    if (!ici || !ailleurs) return { garder: ici || ailleurs, proposer: null }; const [g, a] = new Date(ailleurs.le) > new Date(ici.le) ? [ailleurs, ici] : [ici, ailleurs];
    return { garder: g, proposer: mots(a) - mots(g) > 250 ? a : null };   // plus d'une page d'écart, vers l'avant
  },
  /* Le temps restant ne s'affiche que si la vitesse est vraiment connue : dix minutes de lecture mesurées, sans les pauses ni les sauts. */
  vitesse(seances) { const s = seances.filter((x) => x.sec >= 20 && x.mots / x.sec * 60 >= 60 && x.mots / x.sec * 60 <= 600), t = s.reduce((n, x) => n + x.sec, 0); return t < 600 ? null : s.reduce((n, x) => n + x.mots, 0) / t * 60; },
};
if (typeof module !== 'undefined') module.exports = POSITION;
