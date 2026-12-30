/* La Bible, Louis Segond 1910 : les soixante-six livres, dans le téléphone, sans réseau. On choisit, on lit, on touche un verset.
   Le texte vient du site, copié par extraits.mjs : jamais retapé. */
let texteB = null, TB = null;   // la promesse, puis le texte
const bibleTexte = () => texteB ||= new Promise((r, non) => { const s = document.createElement('script'); s.src = 'bible-texte.js'; s.onload = r; s.onerror = non; document.head.append(s); })
  .then(() => new Response(new Blob([Uint8Array.from(atob(window.BIBLEZ), (c) => c.charCodeAt(0))]).stream().pipeThrough(new DecompressionStream('deflate-raw'))).json()).then((t) => { window.BIBLEZ = ''; return TB = t; }).catch((e) => { texteB = null; throw e; });
/* « Jean 3.16 », « Ps 23 », « 1 Co 13:4-7 » : les mêmes façons d'écrire que sur le site */
const serre = (s) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[\s.]/g, ''), ALIASB = new Map(BIB.flatMap(([n, a], i) => [n, ...a.split(' ')].map((x) => [serre(x), i + 1])));
const nomB = (b) => b === 19 ? 'Psaume' : BIB[b - 1][0], nomRef = ({ b, c, v1, v2 }) => `${nomB(b)} ${c}${v1 ? '.' + v1 + (v2 > v1 ? '-' + v2 : '') : ''}`;
function refBible(q) {
  const m = q.trim().match(/^((?:[123]\s*)?[^\d.,:]+?)\.?\s*(\d{1,3})(?:\s*[:.,]\s*(\d{1,3})(?:\s*[-–]\s*(\d{1,3}))?)?$/); if (!m) return null; const b = ALIASB.get(serre(m[1])), c = +m[2], n = b && BIB[b - 1][2][c - 1]; if (!n) return null;
  const v1 = m[3] ? +m[3] : 0, v2 = Math.min(n, Math.max(v1, +m[4] || v1)); return v1 > n || (m[3] && !v1) ? null : { b, c, v1, v2 };
}
const texteRef = async ({ b, c, v1, v2 }) => (await bibleTexte())[b - 1][c - 1].slice((v1 || 1) - 1, v1 ? v2 : 1).join(' ');
/* chercher un mot : tous les versets, dans l'ordre de la Bible ; un mot compte s'il commence un mot du verset */
let platB = null;
async function fouillerB(q, max = 40) {
  const T = await bibleTexte(), m = nu(q).split(' ').filter(Boolean); if (nu(q).length < 3) return null; platB ||= T.map((l) => l.map((c) => c.map((v) => ' ' + nu(v))));
  const R = []; let n = 0; platB.forEach((l, b) => l.forEach((c, k) => c.forEach((v, i) => { if (m.every((x) => v.includes(' ' + x))) { if (n++ < max) R.push({ b: b + 1, c: k + 1, v1: i + 1, v2: i + 1, t: T[b][k][i] }); } }))); return { n, R };
}
const allume = (t, q) => { const m = nu(q).split(' ').filter(Boolean); return t.split(/(\s+|[’'-])/).map((x) => nu(x) && m.some((y) => nu(x).startsWith(y)) ? `<mark>${sain(x)}</mark>` : sain(x)).join(''); };
const ligneVb = (r, t, a) => `<button class="versb" ${a}="${nomRef(r)}"><b>${nomRef(r)}</b><span class="lit">${t}</span></button>`;
/* le même champ sert dans la Bible et dans l'éditeur : une référence, ou un mot */
async function trouverB(q, a) {
  const r = refBible(q); if (r) return ligneVb(r, sain(reduireT(await texteRef(r), 260)), a); const F = await fouillerB(q); if (!F) return '';
  return F.n ? `<p class="etiqp">${nb(F.n)} ${F.n > 1 ? 'versets' : 'verset'}${F.n > F.R.length ? `, les ${F.R.length} premiers` : ''}</p>` + F.R.map((x) => ligneVb(x, allume(x.t, q), a)).join('') : `<div class="geant rienr" style="padding:12px 0">Pas dans<br>la Bible.</div>`;
}
const reduireT = (t, n) => t.length > n ? t.slice(0, n).replace(/\s\S*$/, '') + '…' : t;

/* ── Les livres ── */
let testament = 'nouveau';
const livresB = () => { const d = testament === 'ancien' ? 0 : 39; return `<div class="nuage geant livresb">${BIB.slice(d, d ? 66 : 39).map(([n], i) => `<button data-livreb="${d + i + 1}">${n}</button>`).join('')}</div>`; };
const basculeB = () => ['nouveau', 'ancien'].map((k) => `<button data-testament="${k}" class="${k === testament ? 'on' : ''}" aria-pressed="${k === testament}">${k === 'ancien' ? 'Ancien' : 'Nouveau'}</button>`).join('');
const rayonB = () => `${E.bib ? `<button class="bandeau repb" data-bref="${nomRef(E.bib)}"><span><span class="etq">Reprendre</span><b class="geant">${nomB(E.bib.b)} ${E.bib.c}</b></span>${ic('fleche', 30, 2.3)}</button>` : ''}<div class="tl"><div class="geant bascule" id="biT">${basculeB()}</div></div><div id="biL">${livresB()}</div>`;
ECRANS.bible = () => `<div class="def" id="biDef"><section class="tetec" style="background:var(--tilleul);height:calc(276px + (var(--k) - 1)*138px)"><div class="hautc">${rond('retour', 'data-recul aria-label="Retour"')}</div><div class="geant tt1"><span>La</span><span class="ph" style="${ph('foi-bible-mains', '50% 50%')}"></span></div><div class="geant tt2">Bible</div></section>
  <div class="champr" style="margin:-28px 16px 0;position:relative"><input id="biQ" placeholder="Jean 3.16, ou un mot" autocomplete="off" enterkeyhint="search" aria-label="Une référence ou un mot"><span id="biB" style="display:flex;align-items:center">${boutonRech('')}</span></div><div id="biR">${rayonB()}</div><p class="credit" style="padding:0 16px 48px">Louis Segond, 1910. Dans votre téléphone, même sans réseau.</p></div>`;
APRES.bible = () => { $('#biDef').addEventListener('scroll', barreEtat, { passive: true }); bibleTexte().catch(() => {}); if (H.has('q')) { $('#biQ').value = H.get('q'); majB(); } };
let tB = 0, demandeB = 0;
async function majB() {
  const q = $('#biQ').value, n = ++demandeB; $('#biB').innerHTML = boutonRech(q).replace('data-efface', 'data-effaceb'); if (nu(q).length < 3 && !refBible(q)) { $('#biR').innerHTML = rayonB(); return; }
  try { const h = await trouverB(q, 'data-bref'); if (n === demandeB && $('#biR')) $('#biR').innerHTML = `<div class="trouveb">${h}</div>`; } catch (e) { dire('Le texte de la Bible ne s’est pas ouvert.'); }
}
const menuChaps = (b, ici_) => panneauBas(titreBas(BIB[b - 1][0], BIB[b - 1][0].length > 15 ? 32 : 46) + `<div class="chapsb" data-defile-y>${BIB[b - 1][2].map((_, i) => `<button class="geant${i + 1 === ici_ ? ' on' : ''}" data-bref="${nomRef({ b, c: i + 1 })}">${i + 1}</button>`).join('')}</div>`);

/* ── Un chapitre ── la même page que le lecteur : mêmes couleurs, même taille de texte ── */
let PRIS = [];   // les versets touchés
const suivantB = ({ b, c }) => c < BIB[b - 1][2].length ? { b, c: c + 1 } : b < 66 ? { b: b + 1, c: 1 } : null, avantB = ({ b, c }) => c > 1 ? { b, c: c - 1 } : b > 1 ? { b: b - 1, c: BIB[b - 2][2].length } : null;
ECRANS.passage = (x) => { const r = refBible(x), a = avantB(r), s = suivantB(r), n = BIB[r.b - 1][0], T = affiche(n, dl(300), 90, 44); return `<div class="def" id="paDef"><article class="lx passb" lang="fr"><header class="ouv"><span class="geant n">${r.c}</span><h2 style="font-size:${T.s}px">${gt(T.l)}</h2></header><div id="paT">${pile_([300, 280, 308, 240, 300, 190], 17, 14)}</div>
  <div class="suitb">${a ? `<button data-bref="${nomRef(a)}" aria-label="${nomRef(a)}">${ic('retour', 24, 2.4)}</button>` : ''}${s ? `<button class="geant${nomRef(s).length > 14 ? ' long' : ''}" data-bref="${nomRef(s)}"><span>${nomRef(s)}</span>${ic('fleche', 28, 2.4)}</button>` : ''}</div></article></div>
  <div class="lxh"></div><div class="lxc">${rond('retour', 'data-recul aria-label="Retour"', '', '', 20, 2)}<button class="ouvb" data-chapsde="${r.b}" aria-label="${nomRef({ b: r.b, c: r.c })}, changer de chapitre">${nomRef({ b: r.b, c: r.c })}${ic('bas', 15, 2.6)}</button><span style="width:44px"></span></div>`; };
APRES.passage = (x) => {
  const r = refBible(x), p = $('#passage'); PRIS = []; p.dataset.theme = E.regl.theme; for (const [k, v] of [['--lxt', E.regl.taille + 'px'], ['--lxp', POL[E.regl.police][0]], ['--lxi', INT[E.regl.inter]], ['--lxm', MAR[E.regl.marge] + 'px']]) p.style.setProperty(k, v); E.bib = { b: r.b, c: r.c }; garder(); $('#paDef').addEventListener('scroll', barreEtat, { passive: true });
  if (TB) poserVersets(x); else bibleTexte().then(() => { if (OUV.passage === x && $('#paT')) poserVersets(x); }).catch(() => dire('Le texte de la Bible ne s’est pas ouvert.'));
};
const poserVersets = (x) => { const r = refBible(x);
  $('#paT').innerHTML = TB[r.b - 1][r.c - 1].map((t, i) => `<p data-vb="${i + 1}" role="button" aria-pressed="false"><b>${i + 1}</b><span>${t}</span></p>`).join('');
  if (r.v1) { const e = $(`#paT [data-vb="${r.v1}"]`); if (r.v1 > 1) $('#paDef').scrollTop = e.offsetTop - EC.H * .3; for (let v = r.v1; v <= r.v2; v++) $(`#paT [data-vb="${v}"]`).classList.add('montre'); }
};
const lieuB = () => refBible(OUV.passage), refPris = () => { const { b, c } = lieuB(), L = PRIS.sort((x, y) => x - y), G = []; for (const v of L) if (G.length && G.at(-1)[1] === v - 1) G.at(-1)[1] = v; else G.push([v, v]); return `${nomB(b)} ${c}.${G.map(([x, y]) => x === y ? x : x + '-' + y).join(', ')}`; }, textePris = () => PRIS.sort((x, y) => x - y).map((v) => $(`#paT [data-vb="${v}"] span`).textContent).join(' ');
function majPris() {
  $$('#paT [data-vb]').forEach((e) => { const on = PRIS.includes(+e.dataset.vb); e.classList.toggle('pris', on); e.setAttribute('aria-pressed', on); if (on) e.classList.remove('montre'); }); const m = $('#passage .lxs'); if (!PRIS.length) return m?.remove(); if (m) return;
  $('#passage').insertAdjacentHTML('beforeend', `<div class="lxs" style="bottom:22px">${[['marque', 'Garder'], ['plume', 'Écrire'], ['export', 'Partager'], ['copier', 'Copier']].map(([k, l]) => `<button data-surb="${l}">${ic(k, 21, 1.8)}${l}</button>`).join('')}</div>`);
}
/* un verset à partager : la même affiche que les autres textes de SŌZŌ */
let VERSET = null;
const versetFil = () => ({ id: 'verset', de: 'sozo', n: 'Verset', c: 'uni', f: 'tilleul', t: VERSET.t, src: VERSET.ref, th: '' });
const enTexteB = (t, ref, source) => { const x = `« ${t} »\n${ref}`; if (x.length > MAXT) return dire(`Trop long pour un texte court : ${MAXT} signes au plus.`); ouvrirCourt(null, source, { t: x, f: 'tilleul' }); };

document.addEventListener('input', (e) => { if (e.target.id === 'biQ') { clearTimeout(tB); tB = setTimeout(majB, 160); } });
document.addEventListener('keydown', (e) => { if (e.key !== 'Enter' || e.target.id !== 'biQ') return; const r = refBible(e.target.value); e.target.blur(); if (r) ouvrirPage('passage', nomRef(r)); });
TOUCHES.push((d) => {
  let b; if (d('[data-bible]')) { ouvrirPage('bible'); return true; }
  if ((b = d('[data-testament]'))) { testament = b.dataset.testament; $('#biT').innerHTML = basculeB(); const z = $('#biL'); z.innerHTML = livresB(); z.classList.remove('arrive'); void z.offsetWidth; z.classList.add('arrive'); return true; }
  if ((b = d('[data-livreb]'))) { const n = +b.dataset.livreb; if (BIB[n - 1][2].length < 2) ouvrirPage('passage', nomRef({ b: n, c: 1 })); else menuChaps(n); return true; }
  if ((b = d('[data-chapsde]'))) { const n = +b.dataset.chapsde; menuChaps(n, lieuB().c); return true; }
  if (d('[data-effaceb]')) { $('#biQ').value = ''; majB(); $('#biQ').focus(); return true; }
  if ((b = d('[data-bref]'))) { const x = b.dataset.bref; if (b.closest('.bas')) fermerBas(); if (ici === 'passage') { poserPage('passage', x); barreEtat(); $('#paT').classList.add('arrive'); } else ouvrirPage('passage', x, b); return true; }
  if ((b = d('[data-surb]'))) { const l = b.dataset.surb, t = textePris(), ref = refPris(); PRIS = []; majPris();
    if (l === 'Garder') { if (E.garde.some((x) => x.q === 'Versets' && x.t === ref)) dire('Déjà dans Notes.'); else { garderNote({ q: 'Versets', livre: undefined, t: ref, v: t }); dire('Gardé dans Notes.'); } }
    if (l === 'Copier') copier(`« ${t} »\n${ref}`, 'Copié.'); if (l === 'Partager') { VERSET = { t, ref }; menuPartager('texte', 'verset'); } if (l === 'Écrire') enTexteB(t, ref, b); return true; }
  if ((b = d('[data-enverset]'))) { const { t, ref } = b.dataset; if (b.closest('.bas')) fermerBas(); enTexteB(t, ref, b); return true; }
  if ((b = d('#paT [data-vb]'))) { const v = +b.dataset.vb, i = PRIS.indexOf(v); if (i < 0) PRIS.push(v); else PRIS.splice(i, 1); majPris(); return true; }
  return false;
});
