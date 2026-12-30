/* Chercher partout : les auteurs, les livres, les textes. Les résultats viennent pendant qu'on écrit ; la meilleure famille passe devant. */
let liste = '', sorte = '';
const GENRES = [['Récit', 0, 'var(--violet)', '#fff'], ['Poésie', 0, 'var(--or)'], ['Témoignage', 0, 'var(--lilas)'], ['Conte', 0, 'var(--noir)', '#fff', 'foi-bougie-nuit', '50% 40%'], ['Méditation', 0, 'var(--noir)', '#fff', 'lectrice-foret', '50% 78%'], ['La Bible', 66, 'var(--tilleul)']];
const SORTES = { auteurs: 'Auteurs', livres: 'Livres', textes: 'Inspirations' };
const LIVRES = () => [['mer', LIVRE.titre, LIVRE.auteur, 'Récit'], ...Object.entries(AUTRES).filter(([id]) => !retire(id)).map(([id, [t, a, g]]) => [id, t, a, g])];
const nu = (t) => String(t).normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/œ/g, 'oe').replace(/[^a-z0-9]+/g, ' ').trim();
/* un mot compte s'il commence un mot du texte : « mer » trouve la mer et merci, jamais « aimer » */
const juger = (q, fort, faible = '') => { const m = nu(q).split(' '), f = ' ' + nu(fort), t = f + ' ' + nu(faible); return !m.every((x) => t.includes(' ' + x)) ? 0 : f.startsWith(' ' + m.join(' ')) ? 3 : m.every((x) => f.includes(' ' + x)) ? 2 : 1; };
const auteursR = () => Object.keys(GENS).filter((k) => k !== 'sozo' && !E.bloques[k]);
function chercher(q) {   // sans réseau, on cherche dans ce que le téléphone a déjà
  if (!nu(q)) return null; const la = enLigne() ? () => true : (v, id) => connu(v, id), monT = (p) => enLigne() || p.de === 'moi' || E.tAime[p.id] || E.tFav[p.id]; const tri = (l, f) => l.map((x) => [f(x), x]).filter((x) => x[0]).sort((a, b) => b[0] - a[0]);
  const R = [['auteurs', tri(auteursR().filter((k) => la('auteur', k)), (k) => juger(q, GENS[k].nom, [GENS[k].qui || '', ...(GENS[k].th || []), ...(GENS[k].livres || []).map((l) => titreDe(l)[0])].join(' ')))],
    ['livres', tri(LIVRES().filter((l) => la('livre', l[0])), ([id, t, a, g]) => juger(q, t, [a, g, ...(id === 'mer' ? LIVRE.desc : fiche(id).d || [])].join(' ')))],
    ['textes', tri(tousFil().filter((p) => visible(p) && !p.invite && monT(p)), (p) => juger(q, [p.t || '', p.titre || '', p.th || ''].join(' '), [nomFil(p), p.src || '', p.n, ...(p.p || p.vers || []), p.livre ? titreDe(p.livre)[0] : ''].join(' ')))]];
  return R.filter((x) => x[1].length).sort((a, b) => b[1][0][0] - a[1][0][0]).map(([k, l]) => [k, l.map((x) => x[1])]);
}

/* les mêmes lignes partout : recherche, personnes suivies, notifications */
const vigAu = (k, s = 54) => { const G = gens(k); return `<span class="avp ph" style="--s:${s}px;${G.im ? photoDe(G.im) : 'background:var(--violet);color:#fff'}">${G.im ? '' : `<b class="geant">${sain(G.nom[0])}</b>`}</span>`; };
const sousAu = (k) => { const G = gens(k), l = (G.livres || []).length, t = textesDe(k).length; return G.qui || (l ? `${l} ${l > 1 ? 'livres' : 'livre'}` : `${t} ${t > 1 ? 'textes' : 'texte'}`); };
const ligneAu = (k) => `<div class="lau"><button data-qui="${k}">${vigAu(k)}<span><b>${sain(gens(k).nom)}</b><span>${sousAu(k)}</span></span></button>${figure(k) ? ic('chevron', 19, 2.2) : boutonSuivre(k)}</div>`;
const ligneLi = ([id, t, a, g]) => `<button class="carte" data-livre="${id}">${couv(id, 58)}<span class="d"><b class="lit">${t}</b><span class="pt">${a} · ${g}</span>${etiquettePrix(id)}</span></button>`;
const famille = (k, l, court) => k === 'auteurs' ? `<div class="laus">${(court ? l.slice(0, 3) : l).map(ligneAu).join('')}</div>` : k === 'livres' ? `<div class="lilis">${(court ? l.slice(0, 3) : l).map(ligneLi).join('')}</div>`
  : court ? `<div class="rang" data-defile data-suite>${l.slice(0, 8).map((p) => vignetteFil(p, 132, 172)).join('')}</div>` : `<div class="autextes" data-suite style="padding:0 16px">${l.map((p) => vignetteFil(p, dl(320) / 2, 212)).join('')}</div>`;
const nuage = () => `<div class="nuage geant">${SUJETS.map((t) => `<button data-chercher="${t}">${t}</button>`).join('')}</div>`;
/* avant d'écrire : ses dernières recherches, les sujets, les genres */
const videR = () => `${E.recherches.length ? `<div class="tl"><div class="geant">Récentes</div><button class="tv" data-oublier>Effacer</button></div><div class="recents">${E.recherches.map((q) => `<button data-chercher="${sain(q)}">${ic('horloge', 19, 2)}<b>${sain(q)}</b>${ic('fleche2', 18, 2.2)}</button>`).join('')}</div>` : ''}
  <div class="tl"><div class="geant">Un sujet</div></div>${nuage()}<div class="tl"><div class="geant">Un genre</div></div><div class="genres">${GENRES.map(([t, n, f, c, im, p]) => `<button data-gen="${t}" style="background:${f};color:${c || 'var(--encre)'}">${im ? `<span class="ph" style="position:absolute;inset:0;${ph(im, p)}"></span><span style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(24,16,16,.5),rgba(24,16,16,.1))"></span>` : ''}<span class="geant"${t.length > 9 ? ' style="font-size:calc(28px*var(--k))"' : ''}>${t}</span><b>${n || LIVRES().filter((l) => l[3] === t).length}</b></button>`).join('')}</div>`;
function resultats(q) {
  if (liste) return liste === 'auteurs' ? famille('auteurs', auteursR()) : famille('livres', ordre(liste).map((id) => LIVRES().find((x) => x[0] === id)));
  const R = chercher(q), rb = refBible(q), hors = (enLigne() ? '' : '<p class="horsp">Hors ligne : dans ce téléphone seulement.</p>') + (rb ? `<button class="bandeau repb" data-bref="${nomRef(rb)}"><span><span class="etq">La Bible</span><b class="geant">${nomRef(rb)}</b></span>${ic('fleche', 30, 2.3)}</button>` : ''); if (!R) return hors + videR(); if (!R.length) return hors + `<div class="geant rienr">Rien pour<br>« ${sain(q.trim().slice(0, 18))} »</div><div class="tl"><div class="geant">Un sujet</div></div>${nuage()}`;
  const s = R.find(([k]) => k === sorte); if (s) return famille(...s); sorte = '';
  return hors + R.map(([k, l]) => `<div class="tl"><div class="geant">${SORTES[k]}</div>${l.length > (k === 'textes' ? 8 : 3) ? `<button class="tv" data-sorte="${k}">Voir tout</button>` : ''}</div>${famille(k, l, 1)}`).join('');
}
const pucesRech = (q) => { const R = !liste && chercher(q || ''), b = (a, t, on, n = '') => `<button ${a} class="${on ? 'on' : ''}" aria-pressed="${!!on}">${t}${n ? `<b>${n}</b>` : ''}</button>`; return R && R.length ? b('data-sorte=""', 'Tout', !sorte) + R.map(([k, l]) => b(`data-sorte="${k}"`, SORTES[k], k === sorte, l.length)).join('') : [['auteurs', ['Auteurs']], ...Object.entries(LISTES)].map(([k, [t]]) => b(`data-liste="${k}"`, t, k === liste)).join(''); };
const boutonRech = (q) => `${q ? `<button class="eff" data-efface aria-label="Effacer">${ic('croix', 17, 2.4)}</button>` : ''}<span class="rond v">${ic('loupe', 21, 2.3)}</span>`;
ECRANS.rechercher = (m = '') => { liste = LISTES[m] || m === 'auteurs' ? m : ''; sorte = ''; const q = liste ? '' : m, corps = resultats(q);
  return `<div class="def" id="rcDef"><section class="tetec" style="background:var(--tilleul);height:calc(218px + (var(--k) - 1)*117px)"><button class="rond" data-croix aria-label="Fermer la recherche" style="position:absolute;right:16px;top:42px">${ic('croix')}</button><div class="geant titrer">Chercher</div><div class="geant titrer"><span>partout</span><span class="ph" style="${ph('couv-pages', '50% 50%')}"></span></div></section>
  <div class="champr" style="margin:-28px 16px 13px;position:relative"><input id="rcQ" value="${sain(q)}" placeholder="Auteur, livre, phrase" autocomplete="off" enterkeyhint="search" aria-label="Rechercher"><span id="rcB">${boutonRech(q)}</span></div><div class="puces" id="rcL" data-defile>${pucesRech(q)}</div><div id="rcR">${corps}</div><div style="height:116px"></div></div>`; };
const montrerPuce = () => { const l = $('#rcL'), p = $('#rcL .on'); if (p) l.scrollLeft = p.offsetLeft - (l.clientWidth - p.offsetWidth) / 2; };
/* ce qui change dans la recherche : jamais toute la page, pour que le clavier et la place restent */
const majRech = (q = '') => { const corps = resultats(q); $('#rcL').innerHTML = pucesRech(q); $('#rcB').innerHTML = boutonRech(q); $('#rcR').innerHTML = corps; montrerPuce(); };
APRES.rechercher = () => { $('#rcDef').addEventListener('scroll', barreEtat, { passive: true }); montrerPuce(); if (H.has('q')) { $('#rcQ').value = H.get('q'); sorte = H.get('sorte') || ''; majRech(H.get('q')); } };
/* une recherche se retient quand elle a servi : on a ouvert un résultat, ou appuyé sur Entrée */
const retenirR = (q) => { q = q.trim(); if (nu(q).length < 2) return; E.recherches = [q, ...E.recherches.filter((x) => nu(x) !== nu(q))].slice(0, 5); garder(); };
document.addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.target.id === 'rcQ') { retenirR(e.target.value); e.target.blur(); } });

/* ── La cloche ── ce qui est nouveau chez ceux qu'on suit et dans ses livres. On ne suit personne : rien n'est inventé */
const jourN = (j) => new Date().setHours(0, 0, 0, 0) - j * 864e5, quandJ = (j) => j === 0 ? 'Aujourd’hui' : j === 1 ? 'Hier' : `Il y a ${j} jours`;
function nouvelles() {
  const N = (E.reponses || []).filter((r) => E.textes.some((x) => x.id === r.id)).map((r) => ({ type: 'reponse', id: r.id, oui: r.oui, m: r.m, j: Math.max(0, Math.round((jourN(0) - new Date(r.le).setHours(0, 0, 0, 0)) / 864e5)), le: r.le })); if (!E.opt.notif) return N; for (const k of suivis().filter((x) => !E.bloques[x])) { if (E.opt.nLivres) for (const l of GENS[k].livres || []) if (fiche(l).j <= 30) N.push({ type: 'livre', id: l, de: k, j: fiche(l).j }); if (E.opt.nTextes) for (const p of FIL) if (p.de === k && PARU[p.id] <= 30 && visible(p)) N.push({ type: 'texte', id: p.id, de: k, j: PARU[p.id] }); }
  for (const l in E.biblio) if (fiche(l).maj != null) N.push({ type: 'maj', id: l, de: auteurDe(l), j: fiche(l).maj }); return N.map((n) => ({ ...n, le: n.le || jourN(n.j) })).sort((a, b) => a.j - b.j);
}
const nonLues = () => nouvelles().some((n) => n.le > E.lues), cloche = (s, w) => rond('cloche', `data-cloche aria-label="Notifications${nonLues() ? ', du nouveau' : ''}"`, nonLues() ? 'point' : '', '', s, w); let luesAvant = 0;
const ligneR = (n) => { const x = E.textes.find((y) => y.id === n.id); return `<button class="nv" ${n.oui && x.etat === 'public' ? `data-voirtexte="${n.id}"` : `data-texte="${n.id}"`}><span class="nvt t-${n.oui ? 'tilleul' : 'noir'}">${ic(n.oui ? 'coche' : 'crayon', 25, 2.2)}</span><span class="d"><span class="etq">${n.oui ? 'Votre texte est publié' : 'Votre texte n’a pas été publié'}</span><b class="lit">${sain(x.t)}</b><span>${n.oui ? 'Relu par SŌZŌ' : n.m + ' · Il reste dans vos brouillons'}</span></span>${n.le > luesAvant ? '<i class="neuf" role="img" aria-label="Nouveau"></i>' : ''}</button>`; };
const ligneN = (n) => { if (n.type === 'reponse') return ligneR(n); const p = n.type === 'texte' && texteFil(n.id); return `<button class="nv" ${p ? `data-voirtexte="${n.id}"` : `data-livre="${n.id}"`}>${p ? `<span class="nvt t-${tonDe(p) === 'photo' ? 'noir' : p.f}">${ic('cita', 25, 2)}</span>` : couv(n.id, 54)}<span class="d"><span class="etq">${{ livre: 'Nouveau livre', texte: 'Nouveau texte', maj: 'Mis à jour' }[n.type]}</span>${p ? `<b class="lit">${sain(p.titre || p.t || p.vers.join(' '))}</b>` : `<b class="geant">${gt(affiche(titreDe(n.id)[0], dl(222), 50, 27).l)}</b>`}<span>${gens(n.de).nom} · ${quandJ(n.j)}</span></span>${n.le > luesAvant ? '<i class="neuf" role="img" aria-label="Nouveau"></i>' : ''}</button>`; };
ECRANS.avis = () => {
  const N = nouvelles(), G = [['Aujourd’hui', N.filter((n) => !n.j)], ['Cette semaine', N.filter((n) => n.j && n.j < 8)], ['Plus tôt', N.filter((n) => n.j > 7)]].filter((x) => x[1].length), rien = (t, b) => `<div class="rienn">${`<div class="geant" style="color:var(--violet)">${gt(t)}</div>`}${b}</div>`;
  return `<div class="def" id="avDef"><section class="tetec" style="background:var(--or);height:calc(246px + (var(--k) - 1)*138px)"><div class="hautc">${rond('retour', 'data-recul aria-label="Retour"', '', 'margin-right:auto')}${rond('reglages', 'data-reglage="notif" aria-label="Choisir mes notifications"')}</div><div class="geant tt1"><span>Quoi</span><span class="ph" style="${ph('foi-bougies', '50% 50%')}"></span></div><div class="geant tt2">de neuf ?</div></section>
  <div class="avc">${!E.opt.notif ? rien(['Les notifications', 'sont coupées.'], '<button class="bouton v" data-rallumer>Les activer</button>') : G.map(([t, l]) => `<h2 class="etiqp">${t}</h2><div class="nvs"${l.some((n) => n.type === 'texte') ? ' data-suite' : ''}>${l.map(ligneN).join('')}</div>`).join('') || rien(['Rien de neuf', 'pour l’instant.'], '')}${demandeSys()}${E.opt.notif && !suivis().length ? '<div class="suggere"><p class="lit">Suivez un auteur : vous saurez quand il publie.</p><button class="bouton v" data-voir="auteurs">Trouver des auteurs</button></div>' : ''}</div></div>`;
};
APRES.avis = () => { $('#avDef').addEventListener('scroll', barreEtat, { passive: true }); };

/* ── L'Accueil, deux rangées de plus ── des personnes, et quelques textes choisis ── */
const tuileAu = (k) => { const G = GENS[k], a = affiche(G.nom, 94, 58, 27); return `<button class="tau" data-qui="${k}" aria-label="${G.nom}"><span class="ph" style="${photoDe([G.im[0] + '-480', G.im[1]])}"></span><b class="geant" style="font-size:${a.s}px">${gt(a.l)}</b></button>`; };
const auteursA = () => { const n = (k) => (GENS[k].th || []).filter((t) => E.centres.includes(t)).length * 2 - (suit(k) ? 1 : 0); return Object.keys(GENS).filter((k) => GENS[k].rang && !E.bloques[k]).sort((a, b) => n(b) - n(a)).slice(0, 6); };
const blocAuteurs = () => `<div class="tl"><div class="geant">Auteurs</div><button class="tv" data-voir="auteurs">Voir tout</button></div><div class="rang" data-defile>${auteursA().map(tuileAu).join('')}</div>`;
const CHOISIS = ['cle', 'silence', 'lumiere', 'lutter', 'pourquoi', 'attention', 'fleuve'];
const blocTextes = () => `<div class="tl"><div class="geant">Quelques mots</div><button class="tv" data-onglet="inspiration">Voir tout</button></div><div class="rang" data-defile data-suite>${CHOISIS.map(texteFil).filter(visible).slice(0, 5).map((p) => vignetteFil(p, 120, 156)).join('')}</div>`;

TOUCHES.unshift((d) => { if (ici === 'rechercher' && !liste && d('#rcR [data-qui],#rcR [data-livre],#rcR [data-voirtexte]')) retenirR($('#rcQ').value); return false; });
const MOTIFSL = ['Contenu blessant', 'Texte copié sans accord', 'Erreur dans le livre', 'Publicité', 'Autre raison'];
TOUCHES.push((d) => {
  let b; if ((b = d('[data-chercher]'))) { const q = b.dataset.chercher; liste = sorte = ''; $('#rcQ').value = q; majRech(q); $('#rcDef').scrollTop = 0; return true; }
  if ((b = d('[data-sorte]'))) { sorte = b.dataset.sorte; majRech($('#rcQ').value); $('#rcDef').scrollTop = 0; return true; } if (d('[data-oublier]')) { const l = E.recherches; E.recherches = []; garder(); majRech(); dire('Effacé.', () => { E.recherches = l; garder(); if (ici === 'rechercher') majRech($('#rcQ').value); }); return true; }
  if ((b = d('[data-gen]'))) { const g = b.dataset.gen; if (/Bible/.test(g)) { ouvrirPage('bible'); return true; } liste = ''; sorte = 'livres'; $('#rcQ').value = g; majRech(g); $('#rcDef').scrollTop = 0; return true; }
  if ((b = d('[data-liste]'))) { liste = liste === b.dataset.liste ? '' : b.dataset.liste; $('#rcQ').value = ''; majRech(); return true; } if (d('[data-efface]')) { $('#rcQ').value = ''; liste = sorte = ''; majRech(); $('#rcQ').focus(); return true; }
  if ((b = d('[data-cloche]'))) { luesAvant = E.lues; E.lues = Date.now(); garder(); ouvrirPage('avis', undefined, b); return true; } if (d('[data-rallumer]')) { E.opt.notif = true; garder(); redessiner('avis'); return true; }
  if (d('[data-signlivre]')) { panneauBas(titreBas('Signaler') + `<div class="lignes">${MOTIFSL.map((m) => `<button data-motifl="${m}"><b>${m}</b>${ic('chevron', 18, 2.2)}</button>`).join('')}</div>`); return true; }
  if ((b = d('[data-motifl]'))) { E.signales['livre:' + livreOuvert] = b.dataset.motifl; garder(); fermerBas(); dire('Merci. Nous allons le relire.'); return true; }
  return false;
});
