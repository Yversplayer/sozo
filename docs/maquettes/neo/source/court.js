/* Plume, les textes courts : écrire, voir, publier. Une page de couleur, une phrase, deux lignes, deux choix.
   Tout est privé jusqu'à « Publier », et rien ne se perd : le texte s'enregistre tout seul. */
const SUJETS = ['La foi', 'La prière', 'L’espérance', 'Le pardon', 'L’amour', 'La famille', 'La peine', 'Le silence', 'La patience', 'Le courage', 'La lumière', 'La mer', 'La lecture', 'Le doute'], MAXT = 400;
const TONS = ['lilas', 'violet', 'prune', 'noir', 'brun', 'or', 'tilleul', 'sable', 'papier'], NOMTON = { lilas: 'Lilas', violet: 'Violet', prune: 'Prune', noir: 'Noir', brun: 'Brun', or: 'Or', tilleul: 'Tilleul', sable: 'Sable', papier: 'Crème' };
const PHOTOS = [['foi-soleil-mer', '50% 60%'], ['foi-champ-dore', '14% 50%'], ['couv-silhouette', '18% 50%'], ['foi-bougie-nuit', '50% 60%'], ['lectrice-foret', '50% 78%'], ['trail-fenetre', '50% 74%'], ['foi-aube-bras', '50% 60%'], ['couv-marais', '92% 50%']];   // choisies par l'équipe, libres de droits
let TX = null;   // le texte ouvert
const CHAMPS = ['t', 'c', 'f', 'im', 'th', 'livre', 'passage'], prendre = (o) => Object.fromEntries(CHAMPS.map((k) => [k, o[k]]));
/* une phrase de livre reste une citation tant qu'on n'y change pas un mot ; sinon elle devient une réflexion */
const estCite = (x) => !!(x.livre && x.passage && x.t.trim() && x.passage.includes(x.t.trim().replace(/^«\s*|\s*»$/g, '')));
const etqLivre = (p) => p.de !== 'moi' ? 'Dans le livre' : estCite(p) ? 'De ' + titreDe(p.livre)[1] : 'En lisant';
const genreTexte = (x) => estCite(x) ? 'Extrait' : x.livre ? 'Lecture' : x.t.length > 170 ? 'Réflexion' : 'Pensée';
const couleurSuivante = () => { const d = E.textes.filter((x) => x.etat === 'public').sort((a, b) => b.le - a.le)[0]; return d ? TONS[(TONS.indexOf(d.f) + 1) % 7] : 'lilas'; };

function ouvrirCourt(id, source, base = {}) {
  const x = id && E.textes.find((y) => y.id === id); TX = x ? { ...x, ...x.rev } : { id: 't' + Date.now(), etat: '', t: '', f: 'lilas', ...base }; ouvrirPage('court', TX.id, source);
}
/* l'enregistrement tout seul : un texte déjà publié ne change en public que quand on publie à nouveau */
function noterTexte(etat) {
  const i = E.textes.findIndex((x) => x.id === TX.id), vieux = E.textes[i]; if (!TX.t.trim()) { if (vieux && vieux.etat === 'brouillon') E.textes.splice(i, 1); return garder(); }
  if (!etat && vieux && vieux.etat === 'public') { vieux.rev = prendre(TX); return garder(); }
  TX.etat = etat || TX.etat || 'brouillon'; const n = { id: TX.id, etat: TX.etat, ...prendre(TX), le: etat && !(vieux && vieux.etat === etat) || !vieux ? Date.now() : vieux.le }; if (vieux && vieux.part && !etat) n.part = 1; if (vieux) E.textes[i] = n; else E.textes.unshift(n); garder();
}
const tailleCourt = (n) => n < 70 ? 34 : n < 150 ? 29 : n < 250 ? 24 : 20;
const rangCourt = (t, v, a) => `<button class="lg" ${a}><b>${t}</b><span>${v || 'Ajouter'}</span>${ic(v ? 'chevron' : 'plus', 17, 2.3)}</button>`;
const rangsCourt = () => rangCourt('Sujet', TX.th, 'data-sujetde') + rangCourt(TX.livre && estCite(TX) ? 'Tiré de' : 'Livre', TX.livre && titreDe(TX.livre)[0], 'data-livrede');
ECRANS.court = () => `<div class="court t-${TX.f}"><div class="hc">${rond('croix', 'data-fermecourt aria-label="Fermer"')}<span id="coE" role="status"></span></div>
  <textarea id="coT" class="lit" maxlength="${MAXT}" placeholder="Qu’avez-vous sur le cœur ?" aria-label="Votre texte" style="font-size:${tailleCourt(TX.t.length)}px">${TX.t.replace(/</g, '&lt;')}</textarea>
  <div class="cob"><div id="coR">${rangsCourt()}</div><div class="deux"><button data-courtfin="prive">${ic('cadenas', 21, 2)}<b class="geant">Pour moi</b></button><button data-courtfin="public"><b class="geant">Publier</b>${ic('fleche', 28, 2.4)}</button></div></div><div class="clv" aria-hidden="true">${CLAVIER({ k: '#DCD6CC', t: '#FCFAF5', t2: '#C8C0B4', e: '#181010', v: 'var(--lilas)' })}</div></div>`;
APRES.court = () => {
  const t = $('#coT'), c = $('.court'); let s; const dit = (x) => { $('#coE').innerHTML = x; }; t.addEventListener('focus', () => c.classList.add('clav')); t.addEventListener('blur', () => c.classList.remove('clav')); if (H.has('clav')) c.classList.add('clav');
  t.addEventListener('input', () => { const cite = estCite(TX); TX.t = t.value; t.style.fontSize = tailleCourt(t.value.length) + 'px'; if (estCite(TX) !== cite) $('#coR').innerHTML = rangsCourt(); const reste = MAXT - t.value.length; dit(reste < 60 ? reste + '' : '…'); clearTimeout(s); s = setTimeout(() => { noterTexte(); if (ici === 'court') dit(reste < 60 ? reste + '' : ic('coche', 15, 3) + 'Enregistré'); }, 400); });
  if (!H.has('fige')) setTimeout(() => { if (ici === 'court') t.focus({ preventScroll: true }); }, 320);
};
const menuSujet = () => panneauBas(titreBas('Le sujet') + `<div class="choixs">${SUJETS.map((x) => `<button data-sujet="${x}" class="${x === TX.th ? 'on' : ''}" aria-pressed="${x === TX.th}">${x}</button>`).join('')}</div>`);
const menuLivre = () => { const L = [...new Set([...enCours().map((x) => x.id), ...Object.keys(E.biblio).filter((k) => E.biblio[k]), ...moi().livres, 'mer', 'veilleuse', 'large', 'jardin'])]; panneauBas(titreBas('Le livre') + `<div class="lierl" data-defile-y>${TX.livre ? `<button data-lier=""><span class="vide">${ic('croix', 19, 2)}</span><b>Aucun livre</b></button>` : ''}${L.map((id) => `<button data-lier="${id}" class="${id === TX.livre ? 'on' : ''}">${couv(id, 40)}<span><b>${titreDe(id)[0]}</b>${titreDe(id)[1]}</span>${id === TX.livre ? ic('coche', 21, 2.8) : ''}</button>`).join('')}</div>`); };

/* ── La charte ── lue et acceptée une seule fois, avant la première publication. Le serveur la demande aussi ── */
const CHARTE = ['Vos mots, ou ceux d’un auteur que vous citez.', 'Le respect de chacun, même de qui croit autrement.', 'Ni violence, ni publicité, ni appel à l’argent.', 'Rien de privé sur quelqu’un.'];
let apresCharte = null;
const panneauCharte = (f) => { apresCharte = f; panneauBas(titreBas('La charte', 62) + `<div class="lignes regles">${CHARTE.map((x) => `<div><b>${x}</b></div>`).join('')}</div>${f ? '<button class="bouton v" data-accepter style="height:58px;border-radius:29px;margin-top:16px">J’accepte</button>' : ''}<button class="simple" data-loi="charte" style="margin-top:10px">La lire en entier</button>`); };
const avecCharte = (f) => E.charte ? f() : panneauCharte(() => { fermerBas(); f(); });

/* ── Choisir la mise en page ── l'affiche est la vraie, en plus petit ── */
const possibles = () => COMPOS.filter(([k]) => !(k === 'blocs' && TX.livre) && compoDe({ ...TX, c: k, im: k === 'photo' ? PHOTOS[0] : undefined }) === k), lAffiche = () => ({ ...TX, de: 'moi', n: genreTexte(TX) });
const bandeTons = () => TX.c === 'photo' ? PHOTOS.map(([n, pos], i) => `<button data-photo="${i}" class="${TX.im && TX.im[0] === n ? 'on' : ''}" aria-label="Photo ${i + 1}"><i style="${photoDe([n + '-480', pos])}"></i></button>`).join('') : TONS.map((k) => `<button data-ton="${k}" class="t-${k}${TX.f === k ? ' on' : ''}" aria-label="${NOMTON[k]}"><i style="background:var(--fd)"></i></button>`).join('');
ECRANS.pose = () => `<div class="pose"><div class="lvh">${rond('retour', 'data-recul aria-label="Retour"')}</div><div class="cadre" id="psC">${publication(lAffiche())}</div><div class="bandes"><div class="puces" id="psM" data-defile${possibles().length < 2 ? ' hidden' : ''}>${pucesPose()}</div><div class="tons" id="psT" data-defile>${bandeTons()}</div><button class="bouton v" data-publier>Publier ${ic('fleche', 25, 2.6)}</button></div></div>`;
const pucesPose = () => possibles().map(([k, t]) => `<button data-compo="${k}" class="${k === TX.c ? 'on' : ''}" aria-pressed="${k === TX.c}">${t}</button>`).join('');
APRES.pose = () => { requestAnimationFrame(() => requestAnimationFrame(() => $('#psC .pub')?.classList.add('vu'))); };
function reposer(tout) { $('#psC').innerHTML = publication(lAffiche()); if (tout) { $('#psM').innerHTML = pucesPose(); const s = $('#psT'); s.innerHTML = bandeTons(); s.scrollLeft = 0; } else $$('#psT button').forEach((b) => b.classList.toggle('on', b.dataset.ton ? b.dataset.ton === TX.f : +b.dataset.photo === PHOTOS.findIndex(([n]) => TX.im && n === TX.im[0]))); APRES.pose(); noterTexte(); }
function versPose() {   // une première mise en page est déjà choisie : on peut publier tout de suite
  const p = possibles().map((x) => x[0]); if (!TX.etat || TX.etat !== 'public') { if (!TX.c || !p.includes(TX.c)) { TX.c = p.includes('blocs') ? 'blocs' : p.includes('mot') ? 'mot' : p[0]; TX.f = couleurSuivante(); } } else if (!p.includes(TX.c)) TX.c = p[0]; ouvrirPage('pose', TX.id);
}
function publier() {
  const v = enLigne() ? relire(TX.t) : null, enligne = E.textes.find((x) => x.id === TX.id)?.etat === 'public';
  if (v) { noterTexte(); if (v.refus || enligne) return panneauCorriger(v, enligne); E.textes.find((x) => x.id === TX.id).lu = 1; garder(); return panneauRecu(v); }
  if (!enLigne()) { noterTexte(); E.textes.find((x) => x.id === TX.id).part = 1; garder(); ouvrirNotes('ecrits', 'brouillons'); return dire('Pas de réseau. Il partira seul au retour.'); }
  delete TX.rev; noterTexte('public'); const id = TX.id; allerOnglet('inspiration'); $('#inDef').scrollTop = 0; debutFil(id); requestAnimationFrame(() => requestAnimationFrame(() => $('#inL .pub').classList.add('vu'))); dire(E.opt.prive ? 'Publié. Votre profil reste privé.' : 'Publié.');
}
function retirerTexte(id) { const x = E.textes.find((y) => y.id === id); x.etat = 'prive'; delete x.rev; garder(); retirerFil([id], 'Retiré. Il reste dans vos notes.', () => { x.etat = 'public'; }); }

/* ── Mes textes, dans Plume ── les publics d'un côté, ce qui est pour soi de l'autre ── */
const carteTexte = (x, i) => `<div class="lit cartet" style="background:var(--${['tilleul', 'blanc', 'or', 'blanc'][i % 4]})"><button data-texte="${x.id}">${x.t.replace(/</g, '&lt;')}</button><span class="sst">${x.part ? '<span class="statut attend">Attend le réseau</span>' : x.lu ? '<span class="statut attend">Une personne le lit</span>' : x.etat === 'brouillon' ? '<span class="statut brouillon">Brouillon</span>' : ic('cadenas', 15, 2.1) + 'Pour moi'}${x.livre ? ' · ' + titreDe(x.livre)[0] : ''}</span><button class="oter" data-jeter="${x.id}" aria-label="Retirer">${ic('croix', 18, 2)}</button></div>`;
const pourMoi = () => E.textes.filter((x) => x.etat !== 'public');
const mesTextesPage = () => { const P = mesTextes('public'), M = pourMoi(); return `<div class="def" id="ecDef">${teteOe('<div class="geant tt1"><span>Mes</span><span class="ph" style="' + ph('trail-notes', '60% 40%', 'background-size:150%') + '"></span></div><div class="geant tt2">Textes</div>', 'textes')}
  <form class="champr" id="idee" style="margin:-29px 16px 0;position:relative"><input name="t" placeholder="Une idée, vite" autocomplete="off" aria-label="Une idée" maxlength="${MAXT}"><button class="rond v" style="width:44px;height:44px" aria-label="Garder">${ic('plus', 23, 2.8)}</button></form>
  <div style="padding:11px 16px 0"><button class="bouton v" data-neuftexte style="height:52px">${ic('crayon', 23, 2.4)}Nouveau texte</button></div>
  ${P.length ? `<div class="tl"><div class="geant">Publiés</div></div><div class="rang" data-defile data-suite>${P.map((p) => vignetteFil(p, 150, 196)).join('')}</div>` : ''}
  ${M.length ? `<div class="tl"><div class="geant">Pour moi</div></div><div class="cartest">${M.map((x, i) => carteTexte(x, M.length - 1 - i)).join('')}</div>` : ''}${E.textes.length > 1 ? `<div style="padding:16px 16px 0"><button class="simple" data-unlivre style="height:54px;border-radius:27px;gap:9px">${ic('livre', 21, 2)}En faire un livre</button></div>` : ''}<div style="height:120px"></div></div>`; };

TOUCHES.push((d) => {
  let b; if (d('[data-neuftexte]')) { ouvrirCourt(); return true; } if ((b = d('[data-texte]'))) { ouvrirCourt(b.dataset.texte, b); return true; }
  if ((b = d('[data-entexte]'))) { const [l, t] = [b.dataset.entexte, b.dataset.t]; if (b.closest('.bas')) fermerBas(); if (ici === 'lecteur') defiler(false); ouvrirCourt(null, b, t ? { t, livre: l, passage: t, f: 'violet' } : { livre: l }); return true; }
  if (d('[data-fermecourt]')) { TX.t = $('#coT').value; noterTexte(); const plein = TX.t.trim(); sortir(); if (plein && TX.etat === 'brouillon') dire('Dans vos brouillons.'); return true; }
  if ((b = d('[data-courtfin]'))) { TX.t = $('#coT').value; if (!TX.t.trim()) { $('#coT').focus(); return true; } if (b.dataset.courtfin === 'prive') { noterTexte('prive'); sortir(); dire('Gardé pour vous seul.'); } else { noterTexte(); versPose(); } return true; }
  if (d('[data-sujetde]')) { menuSujet(); return true; } if (d('[data-livrede]')) { menuLivre(); return true; }
  if ((b = d('[data-sujet]'))) { TX.th = TX.th === b.dataset.sujet ? '' : b.dataset.sujet; noterTexte(); $('#coR').innerHTML = rangsCourt(); fermerBas(); return true; }
  if ((b = d('[data-lier]'))) { TX.livre = b.dataset.lier || undefined; if (!TX.livre) delete TX.passage; noterTexte(); $('#coR').innerHTML = rangsCourt(); fermerBas(); return true; }
  if ((b = d('[data-compo]'))) { TX.c = b.dataset.compo; if (TX.c === 'photo') TX.im = TX.im || PHOTOS[0]; else delete TX.im; reposer(true); return true; }
  if ((b = d('#psT [data-ton]'))) { TX.f = b.dataset.ton; reposer(); return true; } if ((b = d('#psT [data-photo]'))) { TX.im = PHOTOS[+b.dataset.photo]; reposer(); return true; }
  if (d('[data-publier]')) { avecCharte(publier); return true; } if (d('[data-accepter]')) { E.charte = Date.now(); garder(); apresCharte(); return true; }
  if (d('[data-charte]')) { panneauCharte(null); return true; }
  if ((b = d('[data-montexte]'))) { const id = b.closest('[data-p]').dataset.p; fermerBas(); if (b.dataset.montexte === 'retirer') retirerTexte(id); else ouvrirCourt(id); return true; }
  if ((b = d('[data-jeter]'))) { const i = E.textes.findIndex((x) => x.id === b.dataset.jeter), [x] = E.textes.splice(i, 1), v = ici; garder(); redessiner(v); dire('Retiré.', () => { E.textes.splice(i, 0, x); garder(); redessiner(v); }); return true; }
  return false;
});
