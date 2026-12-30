/* Inspiration : un texte par écran, trois gestes, rien d'autre. Les textes sont dans gens.js. */
PLUMES.or = ['#EBB93F', '#F8E2A2', '#8F6510'];
const SOMBRE = { noir: 1, prune: 1, brun: 1, violet: 1 }, BLOC = { noir: 'or', prune: 'orchidee', brun: 'or', violet: 'lilas', or: 'noir', tilleul: 'prune', lilas: 'violet', sable: 'or', papier: 'violet' };   // le bloc du bas : une couleur franche contre celle du haut
const penseeFil = () => ({ id: 'pensee', de: 'sozo', n: 'Pensée du jour', c: 'uni', f: 'tilleul', t: PENSEE.lignes.join(' '), src: PENSEE.de, num: PENSEE.de.match(/\d+/)[0], th: 'La lumière' });
const mesTextes = (etat) => E.textes.filter((x) => !etat || x.etat === etat).map((x) => ({ ...x, de: 'moi', n: genreTexte(x) })), tousFil = () => [...mesTextes('public'), ...FIL];
let PHRASE = null;   // une phrase du livre ouvert, le temps de la partager
const phraseFil = () => ({ id: 'phrase', de: auteurDe('mer'), n: 'Extrait', c: 'uni', f: 'violet', livre: 'mer', t: PHRASE.t, src: 'Chapitre ' + (PHRASE.ch + 1) });
const texteFil = (id) => id === 'pensee' ? penseeFil() : id === 'phrase' ? phraseFil() : id === 'verset' ? versetFil() : id === 'temoin' ? TEMOIN : FIL.find((p) => p.id === id) || mesTextes().find((p) => p.id === id);
const gens = (id) => id === 'moi' ? moi() : GENS[id], nomFil = (p) => p.qui || gens(p.de).nom, figure = (id) => !!(GENS[id] && GENS[id].qui);

/* ── Une phrase devient une affiche : la taille et les coupes se choisissent toutes seules ── */
const regle = document.createElement('canvas').getContext('2d'), gardees = {};
const large = (t) => { Object.assign(regle, { font: '900 100px Archivo', fontStretch: 'extra-condensed', letterSpacing: '-1.4px', wordSpacing: '7px' }); return regle.measureText(t.toUpperCase()).width; };
const FAIBLE = /^(le|la|les|un|une|des|du|de|à|au|aux|et|ou|en|dans|sur|par|sans|que|qu’il|qu’elle|qui|ce|ces|ne|se|sa|son|ses|ma|mon|mes|on|il|elle|ils|elles|je|tu|c’est|n’est|est|a|s’y|y|d’un|d’une)$/i;   // un petit mot ne finit pas une ligne
const enEm = (l) => { let e = 0; l.forEach((x, i) => { if (i && /[QÇ,;]/.test(l[i - 1].toUpperCase())) e = Math.max(e, .075); if (i && /[ÀÂÄÉÈÊËÎÏÔÖÙÛÜŌ]/.test(x.toUpperCase())) e = .15; }); return l.length * .87 + (l.length - 1) * e; };   // la hauteur exacte de ce que gt() dessine, accents compris
const fr = (t) => t.replace(/[ \u00A0]([;:!?»])/g, '\u00A0$1').replace(/«[ \u00A0]/g, '«\u00A0');   // un signe double ne commence jamais une ligne
const enMots = (t) => fr(t).trim().split(/[ \n]+/);   // l'espace insécable ne coupe pas : « ! » reste avec son mot
function affiche(t, L = 328, H = 240, max = 72) {
  const cle = [t, L, H, max].join('|'); if (gardees[cle]) return gardees[cle];
  const m = enMots(t), n = m.length, w = m.map((_, i) => m.map((__, j) => j < i ? 0 : large(m.slice(i, j + 1).join(' ')))), faible = (j) => j < n && FAIBLE.test(m[j - 1]) ? /[.!?]$/.test(m[j - 2] || '') ? 2 : 1 : 0; let mieux = { s: 0, l: [t], note: 0 };
  for (let k = 1; k <= Math.min(n, 12); k++) {
    let f = Array(n + 1).fill(1e9); f[0] = 0;   // 1. la plus petite largeur possible en k lignes
    for (let q = 1; q <= k; q++) { const g = Array(n + 1).fill(1e9); for (let j = q; j <= n; j++) for (let i = q - 1; i < j; i++) g[j] = Math.min(g[j], Math.max(f[i], w[i][j - 1])); f = g; }
    for (const aise of [1.03, 1.12, 1.24, 1.4]) { const M = f[n] * aise; let c = Array(n + 1).fill(1e9); c[0] = 0; const d = [];   // 2. avec un peu d'aise, les coupes les mieux équilibrées
    for (let q = 1; q <= k; q++) { const g = Array(n + 1).fill(1e9); d[q] = []; for (let j = q; j <= n; j++) for (let i = q - 1; i < j; i++) { const x = w[i][j - 1]; if (x > M) continue; const v = c[i] + (1 - x / M) ** 2 + .55 * faible(j) - (j < n && /[.,;:!?]$/.test(m[j - 1]) ? .14 : 0); if (v < g[j]) { g[j] = v; d[q][j] = i; } } c = g; }
    if (c[n] > 1e8) continue; const l = []; let petits = 0; for (let q = k, j = n; q; q--) { petits += faible(j); l.unshift(m.slice(d[q][j], j).join(' ')); j = d[q][j]; }
    const s = Math.min(max, L / Math.max(...l.map(large)) * 100, H / enEm(l)), note = s * (1 - .3 * petits); if (note > mieux.note * 1.02) mieux = { s: Math.floor(s * 2) / 2, l, note }; }
  } return (gardees[cle] = mieux);
}
const enAffiche = (t, L, H, max, c = '') => { const a = affiche(t, L, H, max); return `<div class="geant ${c}" style="font-size:${a.s}px">${gt(a.l)}</div>`; };
/* le même calcul pour un texte à lire, en Literata : la plus grande taille qui tient */
const enLit = (s, g = regle, gras = 500) => Object.assign(g, { font: `${gras} ${s}px Literata`, fontStretch: 'normal', letterSpacing: `${-.008 * s}px`, wordSpacing: '0px' });
const enLignes = (t, L, g = regle) => t.split(' ').reduce((r, m) => { const e = r.at(-1); if (e != null && g.measureText(e + ' ' + m).width <= L) r[r.length - 1] = e + ' ' + m; else r.push(m); return r; }, []);
function tailleLit(P, L, H, max = 34, min = 15) { for (let s = max; s > min; s -= .5) { enLit(s); if (P.reduce((h, t) => h + enLignes(t, L - 2).length * 1.36 * s, (P.length - 1) * .56 * s) <= H) return s; } return min; }
/* en petit, on montre le début du texte à une taille qui se lit, jamais tout le texte en minuscule */
const debutLit = (P, L, H, s) => { enLit(s); if (P.reduce((h, t) => h + enLignes(t, L - 2).length * 1.36 * s, (P.length - 1) * .56 * s) <= H) return P; const l = enLignes(P.join(' '), L - 2), n = Math.max(1, Math.floor(H / (1.36 * s))); return [l.length > n ? l.slice(0, n).join(' ').replace(/[\s,;:—]+\S+$/, '…') : l.join(' ')]; };
const tailleVers = (v, L, max = 38) => { enLit(100, regle, 550); return Math.floor(Math.min(max, ...v.filter(Boolean).map((x) => L / regle.measureText(x).width * 98)) * 2) / 2; };   // un vers ne se coupe jamais

/* ── Les compositions ── cinq façons simples de poser un texte. Plume propose les mêmes ── */
const COMPOS = [['uni', 'Uni'], ['mot', 'Grand mot'], ['blocs', 'Deux blocs'], ['page', 'Page'], ['photo', 'Photo']];
const deuxTemps = (t) => { const s = t.match(/[^.!?…]+[.!?…]+[»\s]*/g); if (s && s.length > 1) return [s.slice(0, -1).join('').trim(), s.at(-1).trim()]; const v = [...t.matchAll(/, /g)].map((x) => x.index).sort((a, b) => Math.abs(a - t.length / 2) - Math.abs(b - t.length / 2))[0]; return v ? [t.slice(0, v + 1), t.slice(v + 2)] : null; };
const dernierMot = (t) => { const m = enMots(t), d = m.pop().replace(/[.…]+$/, '').replace(/\u00A0(?=[!?])/, ''); return m.length && d.replace(/[^\p{L}]/gu, '').length <= 8 ? [m.join(' '), d] : null; };
const corpsTexte = (p) => p.p || (p.t ? fr(p.t).split(/\n+/).filter(Boolean) : []);
/* ce que la composition devient quand le texte ne s'y prête pas : trop long, une seule phrase, un dernier mot trop grand */
const compoDe = (p) => { const n = (p.t || '').length; if (p.vers || p.p || n > 170 || /\n/.test(p.t || '')) return p.im && n <= 170 && !p.p && !p.vers ? 'photo' : 'page'; if (p.c === 'blocs' && !deuxTemps(p.t)) return 'uni'; if (p.c === 'mot' && !dernierMot(p.t)) return 'uni'; return p.c; };
const tonDe = (p) => /photo/.test(compoDe(p)) ? 'photo' : p.f;
const img = (n) => n.startsWith('data:') ? n : n.startsWith('img/') ? n + '.webp' : `${I}${n}.webp`, photoDe = ([n, pos], st = '') => `background-image:url(${img(n)});background-position:${pos || 'center'};${st}`;
/* la phrase dans sa composition. L, H : la place ; m : la marge ; le bloc du bas est posé par l'écran ou par la vignette */
function poser_(p, L, H, m, max, mini) {
  const c = compoDe(p), l = L - 2 * m;
  if (c === 'page') { const t = p.titre ? enAffiche(p.titre, l, H * .3, max * .62) : '', a = p.titre ? affiche(p.titre, l, H * .3, max * .62) : null, h = H - (a ? enEm(a.l) * a.s + max * .15 : 0); return p.vers ? `<div class="lit vers" style="font-size:${Math.max(mini ? 11 : 0, tailleVers(p.vers, l, max * .3))}px${mini ? ';white-space:nowrap' : ''}">${p.vers.map((x) => x || '<i></i>').join('<br>')}</div>` : (() => { const Q = corpsTexte(p), s = tailleLit(Q, l, h, max * .27, mini ? 12 : max * .1), P = mini ? debutLit(Q, l, h, s) : Q; return `${t}<div class="lit lire" style="font-size:${s}px">${P.map((x) => `<p>${x.replace(/</g, '&lt;')}</p>`).join('')}</div>`; })(); }
  if (c === 'mot') { const [r, d] = dernierMot(p.t), s = Math.min(L * .86, H * .5, (L * 1.05 - m) / large(d) * 100); return enAffiche(r, l, mini ? H - s * 1.02 : Math.min(H - s * .92, H + 26 - s * 1.02), Math.min(max * .76, s * .62)) + `<div class="geant grandmot" style="font-size:${s.toFixed(1)}px">${d}</div>`; }
  return enAffiche(p.t, l, H, max);
}

/* ── Une publication, l'écran entier ── */
const plumette = (r) => r ? `<i class="plumette ${r}" role="img" aria-label="${r === 'or' ? 'Plume d’or' : 'Plume'}">${plume(16, '', r === 'or' ? 'or' : 'pleine')}</i>` : '';
const avatar = (id, s = 36) => { const g = gens(id); return g.im ? `<i class="av ph" style="--s:${s}px;${photoDe(g.im)}"></i>` : `<i class="av" style="--s:${s}px;background:var(--lilas)">${g.nom.split(' ').map((x) => x[0]).slice(0, 2).join('')}</i>`; };
const exemple = (p) => p.ex ? '<span class="exemple">Exemple</span>' : '';
const GESTES = [['aimer', 'pouce', 'J’aime', 'tAime'], ['partager', 'export', 'Partager'], ['garder', 'coeur', 'Favori', 'tFav']];
const boutonFil = ([k, i, t, e], id) => { const on = e && E[e][id]; return `<button data-fil="${k}" class="${on ? 'on' : ''}"${e ? ` aria-pressed="${!!on}"` : ''}>${ic(i, 21, 1.9, on ? 'currentColor' : '')}<span>${t}</span></button>`; };
const gestes = (p) => `<div class="lg gestes">${GESTES.map((g) => boutonFil(g, p.id)).join('')}</div>`;
const ligneQui = (p) => { const g = gens(p.de); return p.qui ? `<div class="lg qui"><b>${p.qui}</b>${exemple(p)}</div>` : p.de === 'sozo' ? `<div class="lg qui"><b>${p.src || g.nom}</b><span>${p.src ? 'Louis Segond' : ''}</span></div>` : `<button class="lg qui" data-qui="${p.de}"><b>${g.nom.replace(/</g, '&lt;')}${plumette(g.rang)}</b>${p.ex ? exemple(p) : figure(p.de) ? `<span>${g.qui}<br>${p.src}</span>` : ic('fleche2', 21, 2)}</button>`; };
const pied = (p) => `<div class="pied">${ligneQui(p)}${gestes(p)}</div>`;
/* tout se règle sur la place libre du téléphone : les mêmes proportions sur un petit et sur un grand */
function publication(p) {
  const c = compoDe(p), f = p.im && c === 'photo' ? 'noir' : p.f, L = EC.L, l = L - 32, h = (x) => Math.round(x * EC.libre / 526), m = (x) => Math.round(x * L / 360); let haut, bas, bloc = '';
  if (p.invite) { haut = enAffiche(p.t, l, h(360), m(96)); bloc = `<button class="bloc ecrire" data-ecrirefil><span class="etq">Un texte court</span>${ic('fleche', 34, 2.2)}<b class="geant" style="font-size:${m(141)}px">Écrire</b></button>`; bas = ''; }
  else if (p === TEMOIN || p.id === 'temoin') { haut = enAffiche(p.t, l, h(330), m(104)); bloc = `<div class="bloc"><button class="lienb" data-fil="lire"><b class="geant" style="font-size:${m(35)}px">Lire son histoire</b>${ic('fleche', 34, 2.2)}</button>`; bas = pied(p) + '</div>'; }
  else if (p.livre) { const t = affiche(titreDe(p.livre)[0], l - 60, h(104), m(52)); haut = poser_(p, L, Math.min(h(356), EC.libre - 88 - enEm(t.l) * t.s), 16, m(104)); bloc = `<div class="bloc"><button class="lienb livreb" ${p.livre === 'mer' && (p.de !== 'moi' || estCite(p)) ? `data-passage="${p.passage || p.t}"` : `data-livre="${p.livre}"`}><span class="etq">${etqLivre(p)}</span><b class="geant" style="font-size:${t.s}px">${gt(t.l)}</b>${ic('fleche', 34, 2.2)}</button>`; bas = pied(p) + '</div>'; }
  else if (c === 'blocs') { const [a, b] = deuxTemps(p.t), B = affiche(b, l, h(262), m(112)), hb = enEm(B.l) * B.s; haut = enAffiche(a, l, EC.libre - 74 - hb, m(112)); bloc = `<div class="bloc">${`<div class="geant" style="font-size:${B.s}px">${gt(B.l)}</div>`}`; bas = pied(p) + '</div>'; }
  else { haut = poser_(p, L, p.num ? h(330) : c === 'portrait' ? h(236) : c === 'photo' ? h(380) : EC.libre - (c === 'uni' ? 40 : 26), 16, m(c === 'portrait' ? 92 : p.num ? 108 : 124)); bas = pied(p); }
  const g = gens(p.de), fond = c === 'photo' ? `<div class="fond" style="${photoDe(p.im)}"></div><i class="voilep"></i>` : c === 'portrait' && g.im ? `<div class="tirage" style="${photoDe(g.im)}"></div><i class="voilep"></i>` : '';
  return `<article class="pub t-${f} c-${c}${bloc ? ' avecbloc' : ''}" data-p="${p.id}" data-ton="${tonDe(p)}" aria-label="${p.n}, ${nomFil(p).replace(/"/g, '')}">${fond}<div class="hp">${mot(17, 'currentColor', 'var(--a)')}<span class="etq">${p.n}</span></div><div class="corps">${haut}${sousPhrase(p, c)}${p.num ? `<b class="geant num" aria-hidden="true">${p.num}</b>` : ''}</div>${bloc}${bas}</article>`;
}
/* deux petites lignes sous la phrase : d'où elle vient, de quoi elle parle */
const sousPhrase = (p, c) => { const l = p.invite || /page|mot|portrait/.test(c) || p === TEMOIN ? [] : p.id === 'pensee' ? [jourCourt()] : p.livre ? [p.src] : c === 'blocs' ? [] : [p.th]; return l.length && l[0] ? `<div class="infos etq">${l.map((x) => `<span>${x}</span>`).join('')}</div>` : ''; };
const jourCourt = () => new Date().toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' });
/* la même affiche en petit : Notes, profils, recherche, Accueil */
function vignetteFil(p, L = 160, H = 208, plus = '') {
  const c = compoDe(p), m = L > 200 ? 16 : 11, f = c === 'photo' ? 'noir' : p.f, b = c === 'blocs' && !p.livre ? deuxTemps(p.t) : null; let x;
  if (b) { const B = affiche(b[1], L - 2 * m, H * .46, L * .3), hb = enEm(B.l) * B.s + 2 * m; x = `<div class="corps" style="padding:${m}px">${enAffiche(b[0], L - 2 * m, H - hb - 2 * m, L * .3)}</div><div class="bloc" style="padding:${m}px"><div class="geant" style="font-size:${B.s}px">${gt(B.l)}</div></div>`; }
  else x = `<div class="corps" style="padding:${m}px">${poser_(p, L, H - 2 * m, m, L * .36, 1)}</div>`;
  const g = gens(p.de), fond = c === 'photo' ? `<div class="fond" style="${photoDe(p.im)}"></div><i class="voilep"></i>` : c === 'portrait' && g.im ? `<div class="tirage" style="${photoDe(g.im)}"></div><i class="voilep"></i>` : '';
  return `<button class="vg t-${f} c-${c} vu" data-voirtexte="${p.id}" style="width:${L}px;height:${H}px" aria-label="${p.n}, ${nomFil(p).replace(/"/g, '')}"${plus}>${fond}${x}</button>`;
}

/* ── Le fil ── il ne finit jamais, et il s'accorde à la personne ── */
let tour = 0, file = [], dernier, oeil, neufFil;
const suit = (id) => !!E.suivis[id];
const visible = (p) => !E.signales[p.id] && !E.bloques[p.de], voisins = (a, b) => a && b && (tonDe(a) === tonDe(b) || (a.de === b.de && a.de !== 'sozo'));
/* ce que la personne aime, garde, suit et choisit pèse dans l'ordre. Un texte sur trois reste une découverte. */
const gouts = () => { const g = {}, plus = (t, n) => { if (t) g[t] = (g[t] || 0) + n; }; for (const [e, n] of [['tAime', 2], ['tFav', 3]]) for (const id in E[e]) plus(texteFil(id)?.th, n); E.centres.forEach((t) => plus(t, 2)); return g; };
function accorder(l, g) {
  const G = gouts(), note = (p) => (suit(p.de) ? 4 : 0) + (G[p.th] || 0) + (p.de === 'moi' && Date.now() - p.le < 864e5 ? 6 : 0); let s = g * 7919 + 17; const au = () => { s = s * 16807 % 2147483647; return s / 2147483647; };
  const base = g ? l.map((p) => [au(), p]).sort((a, b) => a[0] - b[0]).map((x) => x[1]) : l.slice(), forts = base.filter((p) => note(p)).sort((a, b) => note(b) - note(a)), autres = base.filter((p) => !note(p)), r = [];
  while (forts.length || autres.length) { if (forts.length) r.push(forts.shift()); if (forts.length) r.push(forts.shift()); if (autres.length) r.push(autres.shift()); }
  return separer(r);
}
/* jamais deux voisines de la même couleur ni de la même personne */
function separer(l, avant = dernier) { const r = [], reste = l.slice(), trop = (x) => reste.filter((y) => tonDe(y) === tonDe(x)).length * 2 > reste.length; for (let p = avant; reste.length;) { const autre = reste.filter((x) => !p || tonDe(x) !== tonDe(p)), libre = autre.filter((x) => !voisins(x, p)), c = libre.length ? libre : autre.length ? autre : reste, presse = c.filter(trop); p = (presse.length ? presse : c)[0]; r.push(p); reste.splice(reste.indexOf(p), 1); } return r; }
function suiteFil(n = 4) {
  const L = $('#inL'), s = []; if (!L) return;
  while (s.length < n) { if (!file.length) { file = accorder(tousFil().filter((p) => visible(p) && !(tour === 0 && p.id === neufFil)), tour); tour++; if (!file.length) break; } s.push(dernier = file.shift()); }
  L.insertAdjacentHTML('beforeend', s.map(publication).join('')); $$('.pub:not([data-o])', L).forEach((e) => { e.dataset.o = 1; oeil.observe(e); });
}
function debutFil(neuf) {   // la pensée et le témoignage du jour, puis les publications ; un texte qu'on vient de publier passe devant
  const L = $('#inL'), N = neuf && texteFil(neuf), t = !E.signales.temoin && !H.has('sanstemoin'), p = penseeFil(); tour = 0; file = []; neufFil = neuf; dernier = t ? TEMOIN : p; L.innerHTML = (N ? publication(N) : '') + publication(p) + (t ? publication(TEMOIN) : ''); $$('.pub', L).forEach((e) => { e.dataset.o = 1; oeil.observe(e); }); suiteFil(); bougeFil();
}
ECRANS.inspiration = () => '<div class="def pile" id="inDef"><div id="inL" role="feed" aria-label="Inspiration"></div></div>';
const veiller = (d) => new IntersectionObserver((l) => l.forEach((x) => { if (x.intersectionRatio > .3) x.target.classList.add('vu'); }), { root: d, threshold: [0, .31, .6] });
APRES.inspiration = () => { const d = $('#inDef'); oeil?.disconnect(); oeil = veiller(d); d.addEventListener('scroll', bougeFil, { passive: true }); debutFil(); if (!E.vuFil && !H.has('fige')) setTimeout(() => { if (ici !== 'inspiration' || d.scrollTop > 4 || E.vuFil || $('.bas')) return; E.vuFil = 1; garder(); $('#inL')?.animate([{ transform: 'none' }, { transform: 'translateY(-74px)', offset: .42, easing: 'cubic-bezier(.4,0,.3,1)' }, { transform: 'none' }], { duration: 1100, easing: 'cubic-bezier(.3,.6,.2,1)' }); }, 1500); };
let prevu = 0; function bougeFil() { if (prevu) return; prevu = requestAnimationFrame(() => { prevu = 0; const d = $('#inDef'); if (!d || !d.clientHeight) return; if (d.scrollHeight - d.scrollTop < EC.H * 4) suiteFil(); barreEtat(); }); }   // la suite arrive avant qu'on en ait besoin
/* l'affiche qu'on regarde donne sa couleur à l'heure et à la barre */
const afficheVue = () => { const v = $('.vue.on .pile'); if (!v) return null; return $$('.pub:not(.parti)', v).find((e) => { const r = e.getBoundingClientRect(); return r.top <= EC.H / 2 && r.bottom > EC.H / 2; }) || null; };
function teindre() {
  const e = afficheVue(); if (!e) return null; const s = getComputedStyle(e), b = e.querySelector('.bloc'), im = e.matches('.c-photo') && !b, fd = im ? 'var(--noir)' : b ? getComputedStyle(b).backgroundColor : s.backgroundColor, sur = b ? BLOC[e.className.match(/t-(\w+)/)[1]] : e.className.match(/t-(\w+)/)[1];
  if (ici === 'inspiration') { for (const x of [$('.cinq'), $('.sous')]) x.style.setProperty('--fond', im ? '#181010' : fd); $('.cinq').style.background = im || /noir|brun/.test(sur) ? '#2D2622' : ''; $('.sous').style.opacity = 0; }
  const [r, g, bl] = s.backgroundColor.match(/\d+/g).map(Number); return e.matches('.c-photo') || .3 * r + .59 * g + .11 * bl < 110;
}
function majFil(id) {   // un geste se voit partout où le texte est montré
  $$(id ? `[data-p="${id}"]` : '.pile [data-p]').forEach((e) => GESTES.forEach((g) => { if (!g[3]) return; const b = e.querySelector(`[data-fil="${g[0]}"]`); if (b && b.classList.contains('on') !== !!E[g[3]][e.dataset.p]) b.outerHTML = boutonFil(g, e.dataset.p); }));
}
/* retirer du fil, avec un retour possible : l'affiche s'efface, la suivante prend sa place */
function retirerFil(ids, dit, defaire) {
  const l = $$('.pile .pub').filter((e) => ids.includes(e.dataset.p)), vue = afficheVue(); for (const e of l) if (e === vue) e.animate([{ height: EC.H + 'px', opacity: 1 }, { height: 0, opacity: 0 }], { duration: 320, easing: EASE }).finished.then(() => { e.classList.add('parti'); barreEtat(); }); else { const d = e.closest('.pile'), avant = e.getBoundingClientRect().top < 0, y = d.scrollTop; e.classList.add('parti'); if (avant) d.scrollTop = y - EC.H; }
  file = file.filter(visible); garder(); setTimeout(bougeFil, 380); dire(dit, () => { defaire(); garder(); $$('.pile .parti').forEach((e) => { if (visible(texteFil(e.dataset.p))) e.classList.remove('parti'); }); barreEtat(); });
}
/* ── Une suite de textes ── ouverte depuis un profil, Notes ou une recherche : exactement les mêmes affiches */
ECRANS.affiches = () => `<div class="def pile" id="afDef"><div id="afL" role="feed" aria-label="Textes">${OUV.affiches.map(texteFil).filter(Boolean).map(publication).join('')}</div></div><div class="lvh">${rond('retour', 'data-recul aria-label="Retour"')}</div>`;
APRES.affiches = () => { const d = $('#afDef'), o = veiller(d); $$('.pub', d).forEach((e) => o.observe(e)); d.addEventListener('scroll', () => requestAnimationFrame(barreEtat), { passive: true }); };
function ouvrirAffiches(id, source) { const z = source.closest('[data-suite]'), l = z ? [...new Set($$('[data-voirtexte]', z).map((b) => b.dataset.voirtexte))] : [id]; ouvrirPage('affiches', l, source, () => { $('#afDef').scrollTop = l.indexOf(id) * EC.H; }); }
/* les textes aimés ou gardés */
const choisis = (e) => Object.keys(E[e]).map(texteFil).filter((p) => p && visible(p)).reverse();
/* pour les images et les essais : #v=inspiration&de=silence&bas=partager */
function departFil(s) {
  const d = $('#inDef'), L = $('#inL'), de = H.get('de'), cible = () => $(`#inL [data-p="${de}"]`); for (let i = 0; i < 40 && (de ? !cible() : d.scrollHeight < s + 900); i++) suiteFil(); if (de) cible()?.scrollIntoView(); else d.scrollTop = s;
  $$('.pub', L).forEach((e) => e.classList.add('vu')); barreEtat(); const b = H.get('bas'), p = b && texteFil(afficheVue().dataset.p); if (b === 'partager') menuPartager('texte', p.id); if (b === 'signaler') menuSignaler(p); if (b === 'histoire') lireHistoire(p);
}
/* de l'Accueil à Inspiration : la pensée du jour grandit jusqu'à remplir l'écran */
async function ouvrirPensee(carte) {
  if (matchMedia('(prefers-reduced-motion:reduce)').matches) return allerOnglet('inspiration');
  const a = $('#accueil'), r = carte.getBoundingClientRect(), vieux = $('#inDef'); if (vieux) vieux.scrollTop = 0; delete RESTE.inspiration; allerOnglet('inspiration'); const P = $('#inL .pub'), v = document.createElement('div'), o = { duration: 400, easing: 'cubic-bezier(.3,.6,.1,1)', fill: 'both' }; P.classList.remove('vu');
  v.className = 'passage'; v.innerHTML = carte.innerHTML; $('#scene').append(v); a.style.visibility = 'visible'; a.style.zIndex = 31; carte.style.visibility = 'hidden'; $('#inspiration').style.zIndex = 30; [...v.children].forEach((e) => e.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 150, fill: 'both' }));
  await v.animate([{ left: r.left + 'px', top: r.top + 'px', width: r.width + 'px', height: r.height + 'px', borderRadius: '26px' }, { left: 0, top: 0, width: EC.L + 'px', height: EC.H + 'px', borderRadius: 0 }], o).finished; a.style.visibility = a.style.zIndex = carte.style.visibility = ''; $('#inspiration').style.zIndex = ''; P.classList.add('vu'); v.remove(); barreEtat();
}
