/* Notes : tout ce qui est à soi, en trois mots. Ce qu'on écrit, ce qu'on lit, ce qu'on garde.
   Une liste à la fois : ce qui est pour soi et ce qui est publié ne se mélangent jamais. */
let partie = 'ecrits', triBib = 'recents'; const rayon = { ecrits: 'moi', lectures: 'encours', gardes: 'tout' };
const TRIB = { recents: ['Récents', 'titre'], titre: ['De A à Z', 'alire'], alire: ['À lire d’abord', 'recents'] };   // un toucher, le rangement suivant
const parDate = (m) => Object.keys(m).filter((k) => m[k]).sort((a, b) => m[b] - m[a]);
const finis = () => parDate(E.fini).concat(vierge() ? [] : ['veilleuse', 'large', 'jardin']), vierge = () => H.has('vide') && !E.pos.mer && !E.fini.mer, favoris = () => [...new Set([...parDate(E.fav), ...parDate(E.aime)])];
const biblio = () => [...new Set([...(E.pos.mer && !E.fini.mer ? ['mer'] : []), ...parDate(E.biblio)])], historique = () => [...new Set([...enCours().map((x) => x.id), ...finis()])], surTel = () => Object.keys(E.tel).filter((k) => E.tel[k] === 'oui').reverse();
const PARTIES = {
  ecrits: ['Écrits', [['moi', 'Pour moi', () => E.textes.filter((x) => x.etat === 'prive')], ['brouillons', 'Brouillons', () => E.textes.filter((x) => x.etat === 'brouillon' || x.rev)], ['publies', 'Publiés', () => mesTextes('public')], ['livres', 'Livres', OEUVRES]]],
  lectures: ['Lectures', [['encours', 'En cours', enCours_], ['biblio', 'Enregistrés', biblio], ['favoris', 'Favoris', favoris], ['tel', 'Téléchargés', surTel], ['finis', 'Terminés', finis], ['histo', 'Historique', historique]]],
  gardes: ['Gardés', [['tout', 'Tout', () => [...E.garde, ...choisis('tFav')]], ['textes', 'Textes', () => choisis('tFav')], ['aimes', 'Aimés', () => choisis('tAime')], ['Passages', 'Passages', () => duGenre('Passages')], ['Versets', 'Versets', () => duGenre('Versets')], ['Marque-pages', 'Marque-pages', () => duGenre('Marque-pages')]]],
};
function enCours_() { return enCours(); }
const duGenre = (q) => E.garde.filter((x) => x.q === q), num = (n) => `<span class="etq nume">${String(n).padStart(3, '0')}</span>`;
const garderNote = (o) => { E.garde.unshift({ id: 'g' + Date.now(), q: 'Passages', livre: 'mer', ...o }); garder(); };
const rienN = (t, a = '', b = '') => `<div class="rienn"><div class="geant">${gt(t)}</div>${a ? `<button class="bouton v" ${a}>${b}</button>` : ''}</div>`;

/* ce qu'on garde : la même carte qu'avant, avec un chemin vers Plume */
const actesG = (x, plus = '') => `<div class="actesg">${plus}<button data-oter="${x.id}">Retirer</button></div>`;
const carteGardee = (x, i) => {
  if (!x.q) return `<section class="dufil"><div class="tng"><span>${nomFil(x)}</span>${num(i + 1)}</div><div data-suite>${vignetteFil(x, dl(328), 236)}</div></section>`;
  const titre = x.livre ? titreDe(x.livre)[0] : x.t, faire = `<button data-entexte="${x.livre}" data-t="${(x.texte || '').replace(/"/g, '&quot;')}">En faire un texte${ic('fleche2', 18, 2.2)}</button>`;
  const corps = x.q === 'Versets' ? `<div class="gverset" style="background:${i % 3 === 1 ? 'var(--tilleul)' : 'var(--lilas)'}"><button data-bref="${x.t.split(',')[0]}" aria-label="Ouvrir ${x.t} dans la Bible">${x.g ? `<span class="geant">${gt(x.g)}</span>` : `<span class="lit">${sain(x.v)}</span>`}</button>${actesG(x, `<button data-enverset data-ref="${x.t}" data-t="${sain(x.v || x.g.join(' '))}">En faire un texte${ic('fleche2', 18, 2.2)}</button>`)}</div>`
    : x.page ? `<div class="gpage"><button ${x.livre === 'mer' ? `data-ouvrepos="${x.ch},${x.b},${x.c}"` : `data-livre="${x.livre}"`}>${couv(x.livre, 58)}<span class="geant">Page ${x.page}</span></button>${actesG(x)}</div>`
    : `<div class="gpass${x.photo ? ' ph' : ''}"${x.photo ? ` style="${ph(...x.photo)}"` : ''}><div class="dedansg"><button class="lit" data-passage="${x.texte.replace(/"/g, '&quot;')}">${x.texte}</button>${x.note ? `<p>${x.note.replace(/</g, '&lt;')}</p>` : ''}${actesG(x, faire)}</div></div>`;
  return `<section><div class="tng"><span>${titre}</span>${num(i + 1)}</div>${corps}</section>`;
};
const premierL = (x) => `<article class="carte rep"><button data-livre="${x.id}" aria-label="La page du livre">${couv(x.id, 114)}</button><div class="d"><div class="lit" style="font-size:23px;line-height:1.1">${COUPE[x.id].join('<br>')}</div><div class="pt" style="margin-top:5px">${x.auteur}</div><div style="margin-top:auto"><div class="duo"><span>${affPct(x.pct)}</span><span style="color:var(--gris);font-weight:500">${x.ou}</span></div>${trait(x.pct)}<button class="bouton v" data-lire="${x.id}" style="height:44px;font-size:18px;margin-top:12px">Continuer</button></div></div></article>`;
const suivantL = (x) => `<article class="carte"><button data-livre="${x.id}" aria-label="La page du livre">${couv(x.id, 62)}</button><div class="d" data-lire="${x.id}" style="cursor:pointer"><div class="lit" style="font-size:19px">${x.titre}</div><div class="pt" style="margin-top:3px">${x.auteur}</div><div class="duo" style="margin:auto 0 0;align-items:center;gap:10px"><div style="flex:1">${trait(x.pct)}</div><span>${affPct(x.pct)}</span></div></div>${rond('fleche', `data-lire="${x.id}" aria-label="Continuer"`, 'l', 'align-self:center;margin-right:3px', 21, 2.2)}</article>`;
/* quand on a ouvert un livre pour la dernière fois */
const quandLu = (id) => { const t = E.fini[id] || (E.pos[id] && +new Date(E.pos[id].le)); return t ? quandJ(Math.max(0, Math.round((jourN(0) - new Date(t).setHours(0, 0, 0, 0)) / 864e5))) : { banc: 'Hier', moissons: 'Dimanche', veilleuse: 'Novembre', large: 'Octobre', jardin: 'Août' }[id] || ''; };
const grilleL = (ids, fini, date = fini) => { const l = enCours(); return `<div class="grille">${ids.map((id) => { const lu = l.find((x) => x.id === id), [t, a] = titreDe(id); return `<button data-livre="${id}" aria-label="${t}, de ${a}">${couv(id, 101, lu && !fini ? lu.pct : null)}${date ? `<span class="pt">${quandLu(id)}</span>` : ''}</button>`; }).join('')}</div>`; };
const trouverL = ['data-onglet="accueil"', 'Trouver un livre'];
const VIDES = { moi: [['Ce qui n’est', 'que pour vous', 's’écrit ici.']], brouillons: [['Rien', 'en attente.']], publies: [['Votre premier', 'texte public', 'viendra ici.']], livres: [['Un livre', 'commence', 'dans Plume.'], 'data-onglet="plume"', 'Ouvrir Plume'], encours: [['Votre premier', 'livre se', 'rangera ici.'], ...trouverL], biblio: [['Gardez un livre', 'pour plus tard.'], ...trouverL], favoris: [['Pas encore', 'de livre', 'préféré.'], ...trouverL], tel: [['Aucun livre', 'sur ce', 'téléphone.'], ...trouverL], finis: [['Le premier', '« Fin »', 'sera ici.'], ...trouverL], histo: [['Vos lectures', 'laisseront', 'leur trace.'], ...trouverL], tout: [['Une phrase', 'vous arrête ?', 'Gardez-la.'], 'data-onglet="inspiration"', 'Voir Inspiration'], textes: [['Un cœur', 'dans Inspiration,', 'et c’est ici.'], 'data-onglet="inspiration"', 'Voir Inspiration'], aimes: [['Rien d’aimé', 'pour l’instant.'], 'data-onglet="inspiration"', 'Voir Inspiration'], Passages: [['Appuyez', 'longtemps sur', 'une phrase.'], ...trouverL], Versets: [['Aucun verset', 'gardé.'], 'data-bible', 'Ouvrir la Bible'], 'Marque-pages': [['Aucune page', 'marquée.']] };
function listeN() {
  const k = rayon[partie], l = PARTIES[partie][1].find((x) => x[0] === k)[2]();
  const ecrire = partie === 'ecrits' && k !== 'livres' ? `<button class="bandeau ecrireN" data-neuftexte><b class="geant">Écrire</b>${ic('fleche', 32, 2.3)}</button>` : ''; if (!l.length) return ecrire + rienN(...VIDES[k]);
  if (k === 'moi' || k === 'brouillons') return ecrire + `<div class="cartest">${l.map((x, i) => carteTexte(x, l.length - 1 - i)).join('')}</div>`;
  if (k === 'publies' || k === 'aimes' || k === 'textes') return ecrire + `<div class="autextes" data-suite>${l.map((p) => l.length > 1 ? vignetteFil(p, dl(320) / 2, 212) : vignetteFil(p, dl(328), 400)).join('')}</div>`;
  if (k === 'livres') return `<div class="pilen">${l.map((o) => `<article class="carte" data-ecrire="${o.id}" role="button">${couvOe(o, 62)}<div class="d"><div class="lit" style="font-size:19px">${o.t}</div><div class="pt" style="margin-top:4px">${o.g} · ${nb(o.m)} mots</div><div style="margin-top:auto">${statut(o.s)}</div></div></article>`).join('')}</div>`;
  if (k === 'encours') return `<div class="pilen">${premierL(l[0])}${l.slice(1).map(suivantL).join('')}</div>`;
  if (k === 'biblio') { const lu = historique(), t = triBib === 'titre' ? [...l].sort((a, b) => titreDe(a)[0].localeCompare(titreDe(b)[0], 'fr')) : triBib === 'alire' ? [...l].sort((a, b) => lu.includes(a) - lu.includes(b)) : l; return `<button class="tril" data-tribib>${TRIB[triBib][0]}${ic('bas', 15, 2.4)}</button>${grilleL(t)}`; }
  if (partie === 'lectures') return grilleL(l, k === 'finis', /finis|histo/.test(k));
  return `<div class="gardesn">${l.map(carteGardee).join('')}</div>`;
}
const partiesN = () => Object.entries(PARTIES).map(([k, [t]]) => `<button data-partie="${k}" class="${k === partie ? 'on' : ''}" aria-pressed="${k === partie}">${t}</button>`).join('');
const rayonsN = () => PARTIES[partie][1].map(([k, t, f]) => `<button data-rayon="${k}" class="${k === rayon[partie] ? 'on' : ''}" aria-pressed="${k === rayon[partie]}">${t}<b>${f().length}</b></button>`).join('');
ECRANS.notes = () => `<div class="def" id="ntDef"><div style="height:42px"></div><div class="geant titren"><span>(Notes)</span></div><div class="hautn"><div class="geant bascule" id="ntP">${partiesN()}</div><div class="puces" id="ntR" data-defile>${rayonsN()}</div></div><div id="ntL">${listeN()}</div></div>`;
APRES.notes = () => { $('#ntDef').addEventListener('scroll', barreEtat, { passive: true }); const p = $('#ntR .on'); if (p) $('#ntR').scrollLeft = p.offsetLeft - 120; };
/* on change de liste sans refaire la page : le haut reste où il est */
function majNotes(sens) { const d = $('#ntDef'), z = $('#ntL'), haut = $('.hautn').offsetTop - 36; $('#ntP').innerHTML = partiesN(); const s = $('#ntR').scrollLeft; $('#ntR').innerHTML = rayonsN(); if (sens !== 'partie') $('#ntR').scrollLeft = s; else $('#ntR').scrollLeft = 0; const n = d.scrollTop; z.innerHTML = listeN(); d.scrollTop = Math.min(n, 214); z.classList.remove('arrive'); void z.offsetWidth; z.classList.add('arrive'); barreEtat(); }
function ouvrirNotes(p, r) { partie = p; if (r) rayon[p] = r; const d = $('#ntDef'); if (d) d.scrollTop = 0; delete RESTE.notes; allerOnglet('notes'); }
TOUCHES.push((d) => {
  let b; if ((b = d('[data-partie]'))) { if (b.dataset.partie !== partie) { partie = b.dataset.partie; majNotes('partie'); } return true; }
  if ((b = d('[data-rayon]'))) { if (b.dataset.rayon !== rayon[partie]) { rayon[partie] = b.dataset.rayon; majNotes(); } return true; }
  if (d('[data-tribib]')) { triBib = TRIB[triBib][1]; majNotes(); return true; } if (d('[data-lectures]')) { ouvrirNotes('lectures', 'encours'); return true; }
  if ((b = d('[data-oter]'))) { const i = E.garde.findIndex((x) => x.id === b.dataset.oter), [x] = E.garde.splice(i, 1); garder(); majNotes(); dire('Retiré.', () => { E.garde.splice(i, 0, x); garder(); if (ici === 'notes') majNotes(); }); return true; }
  if ((b = d('[data-ouvrepos]'))) { const [ch, bl, c] = b.dataset.ouvrepos.split(',').map(Number), de = E.pos.mer; E.pos.mer = { ch, b: bl, c, le: new Date().toISOString(), appareil: 'ce téléphone' }; garder(); lire(ici).then(() => { if (de && Math.abs(motsA(de) - motsA(E.pos.mer)) > 250) offrirRetour(de); }); return true; }
  return false;
});
