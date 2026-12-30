/* La page publique d'un auteur : une seule page pour tous, celle du lecteur qui écrit comprise.
   Elle se remplit toute seule avec ses livres publiés et ses textes publics. Rien de privé n'y entre. */
const moi = () => ({ nom: nom(), rang: 'plume', im: E.moi.photo ? [E.moi.photo, '50% 30%'] : null, ton: 'violet', th: E.centres, bio: E.moi.bio, livres: OEUVRES().filter((o) => o.s === 'publiee').map((o) => o.id) });
const auteurDe = (livre) => Object.keys(GENS).find((k) => (GENS[k].livres || []).includes(livre)) || 'moi';
const prixDe = (id) => prixTxt(fiche(id).prix), etiquettePrix = (id) => `<span class="prix${fiche(id).prix ? ' paye' : ''}">${prixDe(id)}</span>`;
const textesDe = (id) => tousFil().filter((p) => p.de === id && visible(p));
const abonnesDe = (id) => id === 'moi' ? (E.opt.abonnes ? 0 : null) : GENS[id].abonnes == null ? null : GENS[id].abonnes + (suit(id) ? 1 : 0);   // affiché seulement si l'auteur le veut
const bandeauSuivre = (k) => `<button class="bandeau${suit(k) ? ' on' : ''}${GENS[k].ton === 'violet' ? ' nuit' : ''}" data-suivre="${k}" aria-pressed="${suit(k)}"><b class="geant">${suit(k) ? 'Vous suivez' : 'Suivre'}</b>${ic(suit(k) ? 'coche' : 'plus', 32, 2.4)}</button>`;
let voletAu = '';
const listeAu = (id, v) => v === 'livres' ? `<div class="aulivres">${gens(id).livres.map((l) => { const [t] = titreDe(l), d = l === 'mer' ? LIVRE.desc[0] : fiche(l).d?.[0] || ''; return `<button data-livre="${l}">${couv(l, 108)}<span class="d"><b class="geant">${gt(affiche(t, dl(194), 96, 31).l)}</b><span class="des">${sain(d)}</span>${etiquettePrix(l)}</span></button>`; }).join('')}</div>`
  : `<div class="autextes" data-suite>${textesDe(id).map((p, i, l) => l.length === 1 ? vignetteFil(p, dl(328), 400) : vignetteFil(p, dl(320) / 2, 212)).join('')}</div>`;
/* la petite ligne au-dessus du nom : le statut, qui c'est, et les abonnés quand la personne les montre */
const sousNom = (id) => { const g = gens(id), n = abonnesDe(id), l = [id === 'moi' && E.opt.prive ? 'Privé' : '', g.rang ? (g.rang === 'or' ? 'Plume d’or' : 'Plume') : '', figure(id) ? `${g.qui}, ${g.ans}` : '', n == null ? '' : `${nb(n)} ${n > 1 ? 'abonnés' : 'abonné'}`].filter(Boolean); return plumette(g.rang) + l.join('<i></i>'); };
ECRANS.auteur = (id) => {
  const g = gens(id), fig = figure(id), D = g.im, N = affiche(g.nom, dl(328), D ? 200 : 300, D ? 112 : 128), T = textesDe(id), L = g.livres || [], V = [...(L.length ? [['livres', 'Livres', L.length]] : []), ...(T.length ? [['textes', 'Textes', T.length]] : [])]; if (!V.some((x) => x[0] === voletAu)) voletAu = V.length ? V[0][0] : '';
  const m = g.mot && affiche(g.mot, dl(328), 250, 60);
  return `<div class="def" id="auDef"><header class="auh t-${g.ton}${D ? ' aph' : ''}">${D ? `<div class="ph" style="${photoDe(g.im)}"></div><i class="voilep"></i>` : `<b class="geant lettre" aria-hidden="true">${g.nom[0]}</b>`}<div class="aun"><p class="sousnom">${sousNom(id)}</p><h1 class="geant" style="font-size:${N.s}px">${gt(N.l)}</h1></div><b class="geant auc" aria-hidden="true">${g.nom.replace(/</g, '&lt;')}</b></header>
  ${id === 'moi' ? `<button class="bandeau on" data-onglet="profil"><b class="geant">Modifier</b>${ic('crayon', 28, 2.2)}</button>` : fig ? '' : bandeauSuivre(id)}
  <section class="aum t-${g.ton}">${m ? `<div class="geant" style="font-size:${m.s}px">${gt(m.l)}</div>` : ''}${g.bio ? `<p class="lit">${g.bio.replace(/</g, '&lt;')}</p>` : ''}${(g.th || []).length ? `<p class="sujets">${g.th.map((t) => `<span>${t}</span>`).join('')}</p>` : ''}</section>
  <section class="aul">${V.length ? `<div class="geant bascule">${V.map(([k, t, c]) => `<button data-au="${k}" class="${k === voletAu ? 'on' : ''}" aria-pressed="${k === voletAu}">${t}<sup>${c}</sup></button>`).join('')}</div><div id="auL">${listeAu(id, voletAu)}</div>` : `<p class="lit rien">${id === 'moi' ? 'Vos livres et vos textes publiés viendront ici.' : 'Rien de publié pour l’instant.'}</p>`}${g.credit ? `<p class="credit">Portrait : ${g.credit}. Domaine public.</p>` : ''}</section></div>
  <div class="lvh">${rond('retour', 'data-recul aria-label="Retour"')}${rond('export', `data-partager="auteur:${id}" aria-label="Partager ce profil"`)}</div>`;
};
const auClair = () => { const g = gens(OUV.auteur || 'nadia'); return !!g.im || g.ton in SOMBRE; };   // l'heure, sur la photo ou sur la couleur de l'auteur
/* la photo se replie en un bandeau fin : le nom y reste, et l'heure est toujours sur lui */
APRES.auteur = () => { const d = $('#auDef'), f = () => { const s = d.scrollTop; $('.aun').style.opacity = Math.max(0, 1 - Math.max(0, s - 130) / 150).toFixed(2); $('.auc').classList.toggle('on', s > 330); }; d.addEventListener('scroll', f, { passive: true }); f(); };
function ouvrirAuteur(id, source) { if (id === 'sozo' || !gens(id)) return; if (sansReseau(connu('auteur', id), 'Cette page n’a pas encore été ouverte ici.', () => ouvrirAuteur(id, source))) return; voir('auteur', id); ouvrirPage('auteur', id, source, () => { $('#auDef').scrollTop = 0; }); }
/* un livre payant : le paiement se fait sur le site, jamais ici */
const menuAcheter = (id) => { const [t, a] = titreDe(id); panneauBas(titreBas('Acheter') + `<div class="achat">${couv(id, 96)}<div><b class="geant">${gt(affiche(t, dl(210), 84, 34).l)}</b><p>${a}</p><b class="geant somme">${prixDe(id)}</b></div></div><button class="bouton v" data-site style="margin-top:18px;height:58px;border-radius:29px">Payer sur le site ${ic('fleche2', 23, 2.4)}</button>`); };
TOUCHES.push((d) => {
  let b; if ((b = d('[data-au]'))) { if (b.dataset.au !== voletAu) { voletAu = b.dataset.au; $$('[data-au]').forEach((x) => { x.classList.toggle('on', x === b); x.setAttribute('aria-pressed', x === b); }); $('#auL').innerHTML = listeAu(OUV.auteur, voletAu); $('#auL').firstChild.classList.add('arrive'); } return true; }
  if ((b = d('[data-acheter]'))) { if (!sansReseau(false, 'Acheter demande Internet.', () => menuAcheter(b.dataset.acheter))) menuAcheter(b.dataset.acheter); return true; }
  if (d('[data-site]')) { fermerBas(); dire('Le site s’ouvrirait ici. Rien n’est payé dans cette maquette.'); return true; }
  return false;
});
