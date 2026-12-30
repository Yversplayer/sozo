/* Maquette du parcours de lecture. Elle marche pour de vrai : position gardée, reprise, réglages, progression.
   Le code de l'application, lui, sera écrit en Flutter : ceci sert à voir, à essayer et à vérifier les règles. */
const $ = (s, c = document) => c.querySelector(s), $$ = (s, c = document) => [...c.querySelectorAll(s)];
const H = new URLSearchParams(location.hash.slice(1)), CLE = 'sozo-maquette';
const DEF = { regl: { taille: 18.5, police: 'livre', inter: 'normal', marge: 'moyenne', lum: 100, theme: 'papier', defil: 'continu', vit: 180 }, pos: {}, fav: { aube: 4, jardin: 3, figuier: 2, matins: 1 }, biblio: { banc: 8, moissons: 7, aube: 6, figuier: 5, pere: 4, matins: 3, veilleuse: 2, large: 1 }, aime: {}, tel: { large: 'oui', moissons: 'oui', banc: 'oui' }, fini: {}, note: {}, charte: 1,
  garde: [{ id: 'g1', q: 'Passages', livre: 'mer', photo: ['couv-mer', '50% 60%'], texte: 'La mer ne rend rien. Elle range, simplement, ce que nous avons laissé tomber.' }, { id: 'g2', q: 'Versets', t: 'Psaume 119.105', g: ['Ta parole est une', 'lampe à mes pieds,', 'et une lumière', 'sur mon sentier.'] }, { id: 'g3', q: 'Passages', livre: 'mer', texte: 'Un filet, m’a-t-il expliqué, n’est pas fait de corde. Il est fait de trous que l’on a décidé de tenir ensemble.' }, { id: 'g4', q: 'Marque-pages', livre: 'moissons', page: 24 }, { id: 'g5', q: 'Versets', t: 'Psaume 36.10', g: ['Par ta lumière', 'nous voyons', 'la lumière.'] }], tAime: {}, tFav: {}, suivis: {}, bloques: {}, signales: {}, compte: null, neuves: [], caches: [], vus: {}, centres: [], recherches: [], lues: 0, moi: {}, but: 800, jour: { le: new Date().toDateString(), m: 620 }, ecrit: { taille: 19.5, police: 'livre', nuit: '' },
  oe: { lampes: { vers: [['<p>Personne n’avait touché à la lampe depuis l’hiver. Elle brûlait encore, toute petite, au bout du couloir.</p>', 1239, 1], ['<p>La lampe du couloir brûlait encore. Personne n’y avait touché.</p>', 1230, 26]].map(([h, m, il]) => ({ k: 'c2', h, m, le: Date.now() - il * 36e5 })) } },
  textes: [['n1', 'prive', 0, 'Une lampe qu’on se passe de main en main, d’une maison à l’autre.'], ['n2', 'prive', 2, 'Mama Rosa comptait les bateaux, jamais les jours.'], ['n3', 'prive', 5, 'Et si le narrateur mentait depuis le début ?'], ['m1', 'public', 9, 'J’écris pour que la lampe reste allumée.', 'mot', 'prune', 'La lumière']].map(([id, etat, j, t, c = 'uni', f = 'lilas', th = '']) => ({ id, etat, t, c, f, th, le: Date.now() - j * 864e5 - 36e5 })),
  opt: { notif: true, nLivres: true, nTextes: true, nReactions: false, wifi: true, prive: false, abonnes: false } };
let E; try { const l = JSON.parse(localStorage.getItem(CLE)), d = structuredClone(DEF); E = { ...d, ...l, regl: { ...d.regl, ...(l && l.regl) }, opt: { ...d.opt, ...(l && l.opt) }, ecrit: { ...d.ecrit, ...(l && l.ecrit) } }; } catch (e) { E = structuredClone(DEF); }
const garder = () => { try { localStorage.setItem(CLE, JSON.stringify(E)); } catch (e) {} };
const EASE = 'cubic-bezier(.2,.7,.2,1)', attends = (ms) => new Promise((r) => setTimeout(r, ms));

/* ── Calculs : la progression se compte en mots, jamais en pages affichées ── */
const C = LIVRE.chapitres;
const motsA = (p) => { const c = C[p.ch]; return c.avant + (c.debuts ? (c.debuts[p.b] + p.c) / c.signes * c.mots : 0); };
const pct = (p) => motsA(p) / LIVRE.mots * 100, pageDe = (p) => Math.max(1, Math.round(motsA(p) / 250));
const reste = (mots) => { const m = mots / 200; if (m < 60) return `${Math.max(1, Math.round(m))} min`; const t = Math.round(m / 10) * 10; return `${Math.floor(t / 60)} h ${String(t % 60).padStart(2, '0')}`; };
const affPct = (v) => (v > 0 && v < 1 ? 'Moins de 1' : Math.round(v)) + '\u00A0%';

/* « Moins de mouvements » vaut pour toutes les animations */
const ANIME = Element.prototype.animate; Element.prototype.animate = function (k, o) { return ANIME.call(this, k, E.opt.calme ? { ...(typeof o === 'number' ? {} : o), duration: 1, delay: 0 } : o); };

/* ── Accueil ── court : le reste est derrière « Voir tout » ── */
const VRAI = H.has('vrai') && !H.has('h'), heure = () => +(H.get('h') ?? (VRAI ? new Date().getHours() : 10)), montre = () => { $('#etat span').textContent = heure() + ':' + (VRAI ? String(new Date().getMinutes()).padStart(2, '0') : '30'); }, prenom = () => { const n = nom().trim(), m = n.split(/\s+/)[0]; return (m.length < 3 || /^(les|une|des|mon|mes|ton|son|nos)$/i.test(m) ? n : m).replace(/</g, '&lt;'); },   // le premier mot du nom ; « La plume noire » reste entier
  moment = () => { const h = heure(); return h < 5 || h >= 18 ? 'soir' : h < 12 ? 'matin' : 'midi'; }, SALUTS = { matin: 'Bonjour', midi: 'Bon après-midi', soir: 'Bonsoir' }, salut = () => SALUTS[moment()] + ', ' + prenom() + '.';
/* les rangées, dans l'ordre du serveur : jamais un nombre à côté. Le livre qu'on lit n'est pas une nouveauté. */
const LISTES = { recommandes: ['Recommandés', ['jardin', 'veilleuse', 'banc', 'large', 'figuier', 'pere']], nouveautes: ['Nouveautés', ['moissons', 'pere', 'figuier', 'matins', 'mer', 'banc', 'jardin', 'large', 'veilleuse', 'aube']], populaires: ['Populaires', ['aube', 'mer', 'matins', 'figuier', 'large', 'banc', 'pere', 'veilleuse', 'moissons', 'jardin']], foi: ['Sur la foi', ['banc', 'jardin', 'veilleuse', 'moissons']] };
const ordre = (k) => { const l = LISTES[k][1].filter((x) => !retire(x)); return k !== 'nouveautes' ? l : [...new Set([...miennesParues(), ...(E.pos.mer ? [] : ['mer']), ...l])]; };
const PENSEE = { lignes: ['Ta parole', 'est une lampe', 'à mes pieds'], de: 'Psaume 119.105' }, penseeTxt = () => '« ' + PENSEE.lignes.join(' ') + ' »\n' + PENSEE.de;
let rangee = 'nouveautes';
const COUPE = { mer: ['Ce que garde', 'la mer'], banc: ['Le dernier', 'banc'], moissons: ['Moissons'], figuier: ['Sous le', 'figuier'], pere: ['Lettres', 'à mon père'], aube: ['Avant', 'l’aube'], jardin: ['Au bord', 'du silence'], matins: ['Treize', 'matins'], large: ['Vers', 'le large'], veilleuse: ['La', 'veilleuse'], contre: ['Contre-jour'], the: ['Le thé', 'refroidit'] };
const titreDe = (id) => id === 'mer' ? [LIVRE.titre, LIVRE.auteur, LIVRE.genre] : AUTRES[id];
const signature = () => {   // une lumière violette part du Z et va jusqu'au livre
  const L = (y) => 1208 - .45 * (y - 340), R = (y) => L(y) + 195, a = 211, z = -2700, pos = 'translate(97 46) rotate(90) scale(.098)';
  return `<svg class="lumiere" width="360" height="494" viewBox="0 0 360 494" aria-hidden="true"><defs><linearGradient id="lu" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="757" y2="-2700"><stop offset="0" stop-color="#BF70D7" stop-opacity=".95"/><stop offset=".22" stop-color="#BF70D7" stop-opacity=".62"/><stop offset=".55" stop-color="#900F95" stop-opacity=".50"/><stop offset="1" stop-color="#900F95" stop-opacity="0"/></linearGradient></defs><g transform="${pos}"><polygon points="${L(757)},757 ${R(757)},757 ${R(z)},${z} ${L(z)},${z}" fill="url(#lu)"/></g></svg><div class="voile"></div><svg class="mot" style="left:0;top:0" width="110" height="250" viewBox="0 0 110 250" role="img" aria-label="SŌZŌ"><g transform="${pos}">${lettres()}</g></svg>`;
};
function enCours() {   // le plus récent d'abord
  if (H.has('vide') && !E.pos.mer) return [];
  const l = Object.keys(E.pos).filter((id) => !E.fini[id]).map((id) => { const p = E.pos[id]; return { id, titre: LIVRE.titre, auteur: LIVRE.auteur, pct: pct(p), ou: `Chapitre ${p.ch + 1}`, page: pageDe(p), pages: LIVRE.pages, reste: LIVRE.mots - motsA(p) }; });
  for (const id of ['banc', 'moissons']) { const [titre, auteur, , v, ou] = AUTRES[id]; l.push({ id, titre, auteur, pct: v, ou, page: Math.round(v * 1.8), pages: 180, reste: 45000 * (1 - v / 100) }); }
  return l.filter((x) => !(E.sorti?.[x.id] >= (E.pos[x.id] ? +new Date(E.pos[x.id].le) : 0)));
}
const blocReprise = (x) => `<section class="repr" id="acRep" data-lire="${x.id}"><button class="vig" data-livre="${x.id}" aria-label="La page du livre">${couv(x.id, 65.3)}</button><div class="d"><span class="etq">Reprendre</span><div class="geant" style="font-size:26px;margin-top:7px">${gt(COUPE[x.id])}</div><div class="duo" style="margin:auto 0 0;justify-content:flex-start;align-items:center;gap:9px"><div style="width:104px">${trait(x.pct)}</div><span>${affPct(x.pct)}</span></div></div>${rond('fleche', `data-lire="${x.id}" aria-label="Reprendre la lecture"`, '', '', 22, 2.2)}<button data-lectures style="position:absolute;right:15px;top:0;height:44px;font-size:13px;font-weight:650;text-decoration:underline;text-underline-offset:3px">Voir tout</button></section>`;
const blocDebut = () => `<section class="repr" id="acDeb" data-voir="foi"><div class="pile">${['moissons', 'jardin', 'banc'].map((id, i) => couv(id, 45 + i * 9)).join('')}</div><div class="d"><span class="etq">Pour commencer</span><div class="geant" style="font-size:26px;margin-top:7px">${gt(['Des livres', 'sur la foi'])}</div></div>${rond('fleche', 'data-voir="foi" aria-label="Des livres sur la foi, pour commencer"', '', '', 22, 2.2)}</section>`;
const rang = (ids, w = 120) => `<div class="rang" data-defile>${ids.map((id) => { const [t, a] = titreDe(id); return `<button data-livre="${id}" aria-label="${t}, de ${a}">${couv(id, w)}</button>`; }).join('')}</div>`;
const blocRangee = () => `<div class="tl"><div class="geant bascule">${['nouveautes', 'populaires'].map((k) => `<button data-rangee="${k}" class="${k === rangee ? 'on' : ''}" aria-pressed="${k === rangee}">${LISTES[k][0]}</button>`).join('')}</div><button class="tv" data-voir="${rangee}">Voir tout</button></div>${rang(ordre(rangee).slice(0, 4))}`;
function accueil() {
  inscrire();   // ses propres livres parus prennent leur place dans les rangées
  const x = enCours()[0], ou = $('#acDef') ? $('#acDef').scrollTop : 0;   // on retrouve l'accueil où on l'avait laissé
  $('#accueil').innerHTML = `<div class="def" id="acDef"><header class="une"><div class="ph" style="background-image:url(img/lecteur-violet.webp);background-position:62% 50%"></div>${signature()}<div class="outils">${rond('loupe', 'data-voir="" aria-label="Rechercher"', '', '', 21, 2)}${cloche(22, 1.8)}</div>
    <span class="salut">${salut()}</span><div class="geant tg">${gt(['Le livre', 'qu’on ne', 'rend pas'])}</div><div class="par">Livre du jour <span>· Nadia Kasongo</span></div>
    <div class="cote"><button class="rond" data-une aria-label="Favori">${ic('coeur', 21, 2, E.fav.mer ? 'var(--violet)' : '')}</button>${rond('fleche', 'data-livre="mer" aria-label="Voir le livre"', 'gd', '', 29)}</div></header>
    ${x ? blocReprise(x) : blocDebut()}
    <div class="tl"><div class="geant">Recommandés</div><button class="tv" data-voir="recommandes">Voir tout</button></div>${rang(ordre('recommandes').slice(0, 4))}${blocAuteurs()}
    <div id="acRg">${blocRangee()}</div>
    <section class="verset" data-pensee><div class="hp"><span class="etq">Pensée du jour</span><button data-pensee aria-label="Ouvrir dans Inspiration">${ic('fleche2', 23, 2.2)}</button></div><div class="geant">${gt(PENSEE.lignes)}</div><p><span>${PENSEE.de}</span><button data-partpensee aria-label="Partager">${ic('export', 22, 2)}</button></p></section>${blocTextes()}<div style="height:112px"></div></div>
    <div class="mini" id="acMini">${mot(27)}<span class="outils">${rond('loupe', 'data-voir="" aria-label="Rechercher"', '', '', 20, 2)}${cloche(21, 1.8)}</span></div>`;
  const d = $('#acDef'), f = () => { const s = d.scrollTop; $('#acMini').classList.toggle('on', s > 402); const im = $('.une>.ph'); if (s < 500) im.style.transform = `translateY(${(s * .32).toFixed(1)}px) scale(${(1 + s * .0003).toFixed(3)})`; barreEtat(); }; d.scrollTop = ou; d.addEventListener('scroll', f, { passive: true }); f();
}

/* ── Page du livre ── */
let livreOuvert = 'mer';
const etatTel = () => ({ non: ['telecharger', 'Télécharger'], cours: ['telecharger', '64 %'], oui: ['coche', 'Hors connexion'] }[E.tel[livreOuvert] || 'non']);
const aMoi = (id) => !fiche(id).prix || (AUTRES[id] || [])[3] != null || auteurDe(id) === 'moi';   // gratuit, déjà acheté, ou écrit par soi
const agir = (id) => { if (auteurDe(id) === 'moi') return `<button class="bouton v" data-oeuvre="${id}">Modifier</button>`; const p = E.pos[id], v = (AUTRES[id] || [])[3], [a, t] = !aMoi(id) ? ['acheter', 'Acheter · ' + prixDe(id)] : ['lire', id === 'mer' ? E.fini.mer ? 'Relire' : p ? `Continuer · ${affPct(pct(p))}` : 'Lire le livre' : v === 100 ? 'Relire' : v ? `Continuer · ${affPct(v)}` : 'Lire le livre']; return `<button class="bouton v" data-${a}="${id}">${t}</button>`; };
function actes() { const [i, t] = etatTel(), l = livreOuvert; return `<button data-acte="biblio" class="${E.biblio[l] ? 'on' : ''}">${ic(E.biblio[l] ? 'coche' : 'plus', 24, 2.1)}${E.biblio[l] ? 'Ajouté' : 'Bibliothèque'}</button><button data-acte="tel" class="${E.tel[l] ? 'on' : ''}">${ic(i, 24, 2.1)}${t}</button><button data-acte="aime" class="${E.aime[l] ? 'on' : ''}" aria-pressed="${!!E.aime[l]}">${ic('pouce', 24, 2, E.aime[l] ? 'currentColor' : '')}J’aime</button>`; }
const etoiles = (n, s = 34) => `<div class="etoiles" style="display:flex;gap:4px;margin-left:-5px">${[1, 2, 3, 4, 5].map((i) => `<button data-note="${i}" aria-label="${i} sur 5" style="width:${s + 12}px;height:46px;display:grid;place-items:center;color:var(--or)">${ic('etoile', s, 1.7, i <= n ? 'currentColor' : '')}</button>`).join('')}</div>`;
function livre(id = livreOuvert) {   // la même page pour tous ; ce que l'exemple ne sait pas d'un livre, elle ne l'invente pas
  livreOuvert = OUV.livre = id; const m = id === 'mer', [t, a, g] = titreDe(id), f = fiche(id), D = m ? LIVRE.desc : f.d || [], K = auteurDe(id), G = gens(K), n = G.livres.length, T = affiche(t, dl(328), 130, 62), note = E.note[id];
  $('#livre').innerHTML = `<div class="fond"><div class="couv" data-couv="${id}">${DESSIN[id]}</div></div><div class="voile"></div>
  <div class="def" id="lvDef"><div style="height:var(--H)"></div>
    <div class="lve"><div class="geant g dv" style="font-size:${T.s}px">${gt(T.l)}</div><button class="l dv" data-qui="${K}">${a}</button><div class="l2 dv">${etiquettePrix(id)}${g}<span>·</span>${f.pages} pages${m ? `<span>·</span>${ic('etoile', 16, 1.8, 'var(--or)')}<b style="font-weight:700;color:#fff">4,7</b>` : ''}</div></div>
    <div class="lvf"><div class="lit dv" style="font-weight:450;font-size:18.500px;line-height:1.55;letter-spacing:0">${D.map(sain).join('<br><span style="display:block;height:10px"></span>')}</div>
      <div class="actes dv" id="lvActes">${actes()}</div>
      <div class="carte dv" id="lvAu" style="margin-top:9px;align-items:center;background:var(--lilas)"><button data-qui="${K}" style="flex:1;min-width:0;display:flex;align-items:center;gap:13px;line-height:1.25">${vigAu(K)}<span style="min-width:0"><b style="display:block;font-weight:700;font-size:16px;white-space:nowrap">${a}</b><span style="font-size:13px">${n} ${n > 1 ? 'livres' : 'livre'}</span></span></button>${K === 'moi' ? '' : boutonSuivre(K)}</div>
      <div class="chiffres dv" style="margin-top:9px">${[[f.pages, 'pages'], [f.ch, 'chapitres'], [f.h, 'de lecture'], ...(m ? [['4,7', '128 avis']] : [])].map(([b, t]) => `<div><b>${b}</b><span>${t}</span></div>`).join('')}</div>
      ${m ? `<div class="dv" style="margin-top:28px"><div class="tl" style="margin:0 0 12px"><span class="geant">Chapitres</span><button class="tv" data-toutchap>Voir tout</button></div><div class="lignes som" id="lvSom">${sommaireLivre(4)}</div></div>` : ''}
      <div class="dv" style="margin-top:28px"><div class="tl" style="margin:0 0 12px"><span class="geant">Avis</span></div>${m ? '<div style="border-radius:26px;background:var(--tilleul);padding:18px 17px"><p class="lit" style="font-size:23px;line-height:1.24">Je l’ai lu en deux nuits. À la fin, j’ai appelé ma sœur.</p><p style="font-size:13.500px;font-weight:650;margin-top:14px">Mireille T.</p></div>' : ''}
        <div class="lignes" style="margin-top:9px">${K === 'moi' ? '' : `<div id="lvNote">${note ? etoiles(note) : '<button data-avis style="display:flex;align-items:center;gap:14px;width:100%;height:56px;font-size:15px;font-weight:650">' + ic('crayon', 21, 1.9) + 'Donner mon avis</button>'}</div>`}${[['export', 'Partager ce livre', `data-partager="livre:${id}"`], ...(K === 'moi' ? [] : [['drapeau', 'Signaler ce livre', 'data-signlivre']])].map(([i, t, a]) => `<button ${a} style="font-size:15px;font-weight:650">${ic(i, 21, 1.9)}${t}</button>`).join('')}</div></div></div></div>
  <div class="lvh">${rond('retour', 'data-retour aria-label="Retour"')}${K === 'moi' ? rond('export', `data-partager="livre:${id}" aria-label="Partager ce livre"`) : `<button class="rond" data-acte="fav" aria-label="Favori">${ic('coeur', 22, 2, E.fav[id] ? 'var(--violet)' : '')}</button>`}</div>
  <div class="lvi">${ic('bas', 26, 2.2)}</div><div class="lvt lit" style="font-size:16px">${t}</div><div class="lva">${agir(id)}</div>`;
  $('#lvDef').addEventListener('scroll', defLivre, { passive: true }); defLivre();
}
const sommaireLivre = (n) => C.slice(0, n).map((c, i) => `<button data-ouvrechap="${i}"><span class="geant n">${i + 1}</span><span class="lit">${c.t}</span></button>`).join('');
function defLivre() {   // la couverture s'efface à mesure que le livre se raconte
  const s = $('#lvDef').scrollTop, a = Math.min(1, s / 420), fond = $('#livre .fond');
  fond.style.filter = `blur(${(a * 16).toFixed(1)}px) saturate(${(1 - a * .25).toFixed(2)})`; fond.style.transform = `scale(${(1 + a * .09).toFixed(3)})`;
  $('#livre .voile').style.opacity = a.toFixed(3); $('#livre .fond .ti').style.opacity = Math.max(0, 1 - s / 190).toFixed(2);
  $('.lvi').style.opacity = Math.max(0, 1 - s / 90); $('.lva').classList.toggle('on', s > 260); $('.lvt').classList.toggle('on', s > 990); $('#lvDef').classList.toggle('plein', s > 990);
  $$('#livre .dv').forEach((e) => { if (e.getBoundingClientRect().top < 760) e.classList.add('on'); }); barreEtat();
}

/* ── Lecteur ── */
const POL = { livre: ['Literata', 'Livre'], nette: ['Archivo', 'Nette'], lisible: ['Verdana', 'Lisible'] };
const INT = { serre: 1.46, normal: 1.62, aere: 1.82 }, MAR = { etroite: 18, moyenne: 26, large: 38 }, REP = 112;
let Z, charges, tourne = 0, tenu = 0, auto = 0, tSauve, ancre, attendu;   // ancre : le mot sous les yeux. Seule la lecture la déplace, jamais un réglage.
const bloc = (b, i, prem) => { const d = `data-b="${i}"`, t = b[1]; switch (b[0]) {
  case 'h': return `<h3 ${d}>${t}</h3>`; case 'q': return `<blockquote ${d}>${t}${b[2] ? `<cite>${b[2]}</cite>` : ''}</blockquote>`;
  case 'i': return `<figure><div style="${ph(b[1], '50% 60%')}"></div><figcaption>${b[2]}</figcaption></figure>`; case 's': return '<div class="sep"><i></i><i></i><i></i></div>';
  default: if (prem) { const m = t.split(' ').slice(0, 4).join(' '); return `<p ${d} class="pr"><span class="pc">${m}</span>${t.slice(m.length)}</p>`; } return `<p ${d}${t.startsWith('—') ? ' class="dl"' : ''}>${t}</p>`; } };
const section = (ci) => `<section data-ch="${ci}"><header class="ouv"><span class="geant n">${ci + 1}</span><h2>${C[ci].t}</h2></header>${C[ci].b.map((b, i) => bloc(b, i, i === 0)).join('')}<div class="fin"><span>Fin du chapitre ${ci + 1}</span><span>${C[ci + 1] ? 'Suite : ' + C[ci + 1].t : ''}</span></div>${ci === C.length - 1 || H.has('fin') ? finLivre() : ''}</section>`;
const finLivre = () => `<div class="finl" id="finl">${H.get('fin') === 'suite' ? `<div class="geant g s">À suivre</div><div class="m">La suite paraît le 12 janvier.</div><button class="bouton o" data-prevenir>Me prévenir</button><button class="seul" data-finlu>Revenir à mes lectures</button>` : `<div class="geant g">Fin</div><div class="m">Rangé dans vos lectures terminées.</div><div id="finN">${etoiles(E.note.mer || 0)}</div><button class="bouton o" data-finlu style="margin-top:16px">Mes lectures</button>`}</div><i></i>`;
function lecteur(ci) {
  $('#lecteur').innerHTML = `<div class="def" id="lxDef"><article class="lx" id="lx" lang="fr">${section(ci)}</article><i class="cale"></i></div><i class="repere"></i><div class="lxv"></div><div class="lxh"></div>
  <div class="lxc">${rond('info', 'data-pn="livre" aria-label="Informations et réglages"', '', '', 21, 1.9)}${rond('retour', 'data-quitter aria-label="Retour"', '', '', 20, 2)}</div>
  <div class="lxb"><div class="duo"><span id="lxOu"></span><span id="lxPg"></span></div>${trait(0)}</div><div class="lxn"></div><div class="feuille pn" id="pn"></div>`;
  Z = $('#lxDef'); charges = [ci]; ancre = { ch: ci, b: 0, c: 0 }; attendu = [0, 0]; regler();
  for (const g of ['wheel', 'touchmove']) Z.addEventListener(g, () => { if (!$('#pn').classList.contains('on') && !$('#lecteur').classList.contains('nu')) { $('#lecteur').classList.add('nu'); barreEtat(); } }, { passive: true });
  let long, d0; const stop = () => clearTimeout(long); Z.addEventListener('pointerdown', (e) => { const x = e.clientX, y = e.clientY; d0 = [x, y]; tenu = 0; stop(); long = setTimeout(() => { tenu = 1; phrase(x, y); }, 480); });   // tenu : le geste qui ouvre le menu d'une phrase ne le referme pas en se levant
  Z.addEventListener('pointermove', (e) => { if (d0 && Math.hypot(e.clientX - d0[0], e.clientY - d0[1]) > 8) stop(); }); for (const g of ['pointerup', 'pointercancel']) Z.addEventListener(g, stop); Z.addEventListener('wheel', stop, { passive: true });
  let g0 = null; Z.addEventListener('pointerdown', (e) => { g0 = E.regl.defil === 'pages' ? { x: e.clientX, l: Math.round(Z.scrollLeft / EC.L), bord: $('.lxs') || $('#pn').classList.contains('on') ? 0 : e.clientX < EC.L / 4 ? -1 : e.clientX > EC.L * .75 ? 1 : 0 } : null; });
  Z.addEventListener('pointermove', (e) => { const d = g0 && g0.x - e.clientX; if (g0 && (g0.d || Math.abs(d) > 8)) { g0.d = d || .1; Z.scrollLeft = g0.l * EC.L + d; } });   // sous 8, le doigt tremble, il ne tire pas
  const lache = (e) => { if (g0 && !g0.d && g0.bord && !tenu && e.type === 'pointerup') { tourner(g0.bord); tourne = Date.now(); }   // la page tourne au lever du doigt : le navigateur avale parfois le clic qui suit un glissement
    if (g0 && g0.d) { versPage(g0.l + (Math.abs(g0.d) > 44 ? Math.sign(g0.d) : 0)); if (e.pointerType === 'mouse' && Math.abs(g0.d) > 8) tourne = Date.now(); } g0 = null; }; Z.addEventListener('pointerup', lache); Z.addEventListener('pointercancel', lache);
  Z.addEventListener('scroll', () => { suite(); if (attendu && Math.abs(Z.scrollLeft - attendu[0]) < 2 && Math.abs(Z.scrollTop - attendu[1]) < 2) return; attendu = null; if (E.regl.defil === 'pages' && Math.abs(Z.scrollLeft / EC.L - Math.round(Z.scrollLeft / EC.L)) > .01) return; ancre = position() || ancre; infos(); if (!tSauve) tSauve = setTimeout(() => { tSauve = 0; sauver(); }, 250); }, { passive: true });
}
// une page fait toujours la largeur du téléphone : on vise un numéro de page, jamais « là où l'on est, plus une largeur ». Deux touchers rapides en tournent donc deux.
let vise = 0, viseA = 0; const versPage = (n) => { vise = Math.max(0, Math.min(Math.round(Z.scrollWidth / EC.L) - 1, n)); viseA = performance.now(); Z.scrollTo({ left: vise * EC.L, behavior: 'smooth' }); };
const tourner = (s) => versPage((performance.now() - viseA < 700 ? vise : Math.round(Z.scrollLeft / EC.L)) + s);
function caler() {   // la dernière page garde sa marge de droite : sans cette cale, elle s'arrêterait trop tôt
  const c = $('.cale'), r = [...$('#lx').lastElementChild.getClientRects()].pop(); c.style.left = E.regl.defil === 'pages' ? Math.ceil((r.right + Z.scrollLeft - 1) / EC.L) * EC.L - 1 + 'px' : 0;
}
function suite() {   // le chapitre suivant arrive avant qu'on en ait besoin
  const pg = E.regl.defil === 'pages', loin = pg ? Z.scrollWidth - Z.scrollLeft : Z.scrollHeight - Z.scrollTop, n = charges.at(-1) + 1;
  if (loin < (pg ? 1100 : 2400) && C[n] && C[n].b) { charges.push(n); $('#lx').insertAdjacentHTML('beforeend', section(n)); caler(); }
}
function position() {   // le premier mot de la première ligne lue
  const pg = E.regl.defil === 'pages', x = MAR[E.regl.marge] + 1.5; let y = pg ? 96 : REP;
  for (; y < 800; y += 6) {
    const c = document.caretPositionFromPoint ? document.caretPositionFromPoint(x, y) : (() => { const r = document.caretRangeFromPoint(x, y); return r && { offsetNode: r.startContainer, offset: r.startOffset }; })();
    const n = c && c.offsetNode; if (!n) continue; const e = (n.nodeType === 3 ? n.parentElement : n).closest('#lx [data-b]'); if (!e) continue;
    const r = e.getBoundingClientRect(); if (y < r.top - 1 || y > r.bottom) continue;
    const g = document.createRange(); g.setStart(e, 0); g.setEnd(n, c.offset); const t = e.textContent, k = Math.min(g.toString().length, t.length - 1);
    return { ch: +e.closest('section').dataset.ch, b: +e.dataset.b, c: k, mots: t.slice(k, k + 32) };
  } return null;
}
function rectDe(p) {
  const e = $(`#lx section[data-ch="${p.ch}"] [data-b="${p.b}"]`); if (!e) return null; const w = document.createTreeWalker(e, 4); let n, k = p.c;
  while ((n = w.nextNode())) { if (k < n.length) { const g = document.createRange(); g.setStart(n, k); g.setEnd(n, k + 1); return g.getBoundingClientRect(); } k -= n.length; } return e.getBoundingClientRect();
}
function allerA(p, montre) {
  const r = rectDe(p); if (!r) return; if (E.regl.defil === 'pages') Z.scrollLeft = Math.floor((r.left + Z.scrollLeft) / EC.L) * EC.L;
  else Z.scrollTop += r.top - REP + (r.height - 2) * .35; suite(); ancre = p; attendu = [Z.scrollLeft, Z.scrollTop]; infos();
  if (montre) { const q = rectDe(p), m = $('.repere'); m.style.top = q.top - 1 + 'px'; m.style.height = q.height + 'px'; m.classList.remove('on'); void m.offsetWidth; m.classList.add('on'); }
}
function phrase(x, y) {
  const c = document.caretPositionFromPoint(x, y), n = c && c.offsetNode, e = n && (n.nodeType === 3 ? n.parentElement : n).closest('#lx [data-b]'); if (!e) return; const g = document.createRange(); g.setStart(e, 0); g.setEnd(n, c.offset);
  const t = e.textContent; let i = g.toString().length, j = i; while (i > 0 && !/[.!?…]/.test(t[i - 1])) i--; while (/\s/.test(t[i])) i++; while (j < t.length && !/[.!?…]/.test(t[j])) j++; j = Math.min(t.length, j + 1);
  const w = document.createTreeWalker(e, 4), r = document.createRange(); let s = 0, m; while ((m = w.nextNode())) { if (i >= s && i <= s + m.length && !r.debut) { r.setStart(m, i - s); r.debut = 1; } if (j <= s + m.length) { r.setEnd(m, j - s); break; } s += m.length; }
  CSS.highlights.set('phrase', new Highlight(r)); $('.lxs')?.remove(); const b = r.getBoundingClientRect(); let haut = b.top - 80; if (haut <= 96 || (y > haut - 12 && y < haut + 80)) haut = Math.max(b.bottom + 14, y + 40); haut = Math.min(haut, EC.H - 92); $('#lecteur').classList.add('nu'); barreEtat(); $('#lecteur').dataset.phrase = t.slice(i, j);
  $('#lecteur').insertAdjacentHTML('beforeend', `<div class="lxs" style="top:${haut}px">${[['marque', 'Garder'], ['noter', 'Noter'], ['export', 'Partager'], ['copier', 'Copier']].map(([k, l]) => `<button data-ph="${l}">${ic(k, 21, 1.8)}${l}</button>`).join('')}</div>`);
}
const lacher = () => { CSS.highlights.delete('phrase'); $('.lxs')?.remove(); };
const copier = async (t, dit = 'Copiée.') => { try { await navigator.clipboard.writeText(t); } catch (e) { const z = document.createElement('textarea'); z.value = t; z.style.cssText = 'position:fixed;opacity:0'; document.body.append(z); z.select(); document.execCommand('copy'); z.remove(); } dire(dit); };
const partager = async (t) => { if (navigator.share) { try { await navigator.share({ text: t }); return; } catch (e) { if (e.name === 'AbortError') return; } } copier(t, 'Copié, prêt à envoyer.'); };
const noter = (t) => { $('.avis-app')?.remove(); $('#lecteur').insertAdjacentHTML('beforeend', `<div class="ombre ntv" data-notenon></div><div class="feuille anime nt" style="z-index:53"><div class="tire"></div><div style="padding:16px 16px 22px"><p class="lit" style="font-weight:500;font-size:18px;line-height:1.4;letter-spacing:0;border-left:5px solid var(--violet);padding-left:14px">${t}</p><textarea id="ntT" rows="3" placeholder="Votre note" aria-label="Votre note"></textarea><button class="bouton v" data-notefin>Garder</button></div></div>`); };
/* chercher dans le livre, puis pouvoir revenir à la page qu'on lisait */
const plat = (t) => t.replace(/[\s\S]/g, (x) => x.normalize('NFD')[0]).toLowerCase().replace(/[’'\u00a0]/g, ' ');
function fouiller(q) { const m = plat(q.trim()), l = []; if (m.length < 2) return null; C.forEach((c, ch) => (c.b || []).forEach((b, i) => { if (!'pqh'.includes(b[0])) return; const t = plat(b[1]); for (let k = t.indexOf(m); k >= 0 && l.length < 40; k = t.indexOf(m, k + m.length)) l.push({ ch, b: i, c: k, avant: b[1].slice(Math.max(0, k - 34), k).replace(/^\S*\s/, (x) => (k > 34 ? '' : x)), mot: b[1].slice(k, k + m.length), apres: b[1].slice(k + m.length, k + m.length + 46).replace(/\s\S*$/, (x) => (k + m.length + 46 < b[1].length ? '…' : x)) }); })); return l; }
const trouvailles = (q) => { const l = fouiller(q); return !l ? '' : l.length ? `<div class="lignes" style="max-height:min(400px,calc(var(--H)*.88 - 190px));overflow-y:auto;scrollbar-width:none">${l.map((x) => `<button data-trouve="${x.ch},${x.b},${x.c}" style="min-height:68px;gap:12px"><span class="geant" style="font-size:27px;width:26px;flex:none">${x.ch + 1}</span><span class="lit" style="font-weight:450;font-size:15.500px;line-height:1.35;letter-spacing:0;padding:9px 0">${x.avant}<b style="font-weight:700;background:var(--lilas);border-radius:4px;padding:0 2px">${x.mot}</b>${x.apres}</span></button>`).join('')}</div>` : '<div class="geant" style="font-size:40px;padding:8px 2px">Pas dans ce livre.</div>'; };
let origine = null; function offrirRetour(de) {   // « Page 90 », douze secondes ; chaque bouton a son propre minuteur
  origine = de; $('.lxr')?.remove(); $('#lecteur').insertAdjacentHTML('beforeend', `<button class="lxr" data-revenir>${ic('annuler', 18, 2.2)}Page ${pageDe(de)}</button>`); const b = $('.lxr'); setTimeout(() => b.remove(), 12000);
}
function sauter(p) { const de = { ...ancre }; $('#pn').classList.remove('on'); if (!p.b && !p.c) { lecteur(p.ch); infos(); } else { if (!charges.includes(p.ch)) lecteur(p.ch); allerA(p, true); } sauver(); if (de && Math.abs(motsA(de) - motsA(p)) > 250) offrirRetour(de); }
async function ouvrirPassage(t) { for (let ch = 0; ch < C.length; ch++) for (let b = 0; b < (C[ch].b || []).length; b++) { const c = 'pqh'.includes(C[ch].b[b][0]) ? C[ch].b[b][1].indexOf(t.slice(0, 40)) : -1; if (c >= 0) { const de = E.pos.mer; E.pos.mer = { ch, b, c, mots: C[ch].b[b][1].slice(c, c + 32), le: new Date().toISOString(), appareil: 'ce téléphone' }; E.ailleurs = null; garder(); await lire(ici); if (de && Math.abs(motsA(de) - motsA(E.pos.mer)) > 250) offrirRetour(de); return; } } }
let proposee; function ailleurs(p) { proposee = p; $('.lxd')?.remove(); $('#lecteur').insertAdjacentHTML('beforeend', `<div class="lxd"><p>Sur ${p.appareil === 'ce téléphone' ? 'ce téléphone' : 'votre autre téléphone'}, vous étiez plus loin : page ${pageDe(p)}.</p><div><button class="simple noire" data-aller>Y aller</button><button class="simple" data-rester>Rester ici</button></div></div>`); }
function sauver() { if (!ancre) return; const e = $(`#lx section[data-ch="${ancre.ch}"] [data-b="${ancre.b}"]`); E.pos.mer = { ...ancre, mots: e ? e.textContent.slice(ancre.c, ancre.c + 32) : ancre.mots, part: C[ancre.ch].debuts ? (C[ancre.ch].debuts[ancre.b] + ancre.c) / C[ancre.ch].signes : 0, le: new Date().toISOString(), appareil: 'ce téléphone' }; garder(); }
function infos() { const f = $('#finl'); if (f && H.get('fin') !== 'suite' && f.getBoundingClientRect().top < 560 && !E.fini.mer) { E.fini.mer = Date.now(); garder(); } const p = ancre; if (!p || !$('#lxOu')) return; $('#lxOu').textContent = `Chapitre ${p.ch + 1} · ${affPct(pct(p))}`; $('#lxPg').textContent = `${pageDe(p)} sur ${LIVRE.pages}`; $('.lxb .trait b').style.width = pct(p) + '%'; if (E.fini.mer && f && H.get('fin') !== 'suite' && f.getBoundingClientRect().top < 560) { $('#lxOu').textContent = 'Terminé'; $('#lxPg').textContent = `${LIVRE.pages} sur ${LIVRE.pages}`; $('.lxb .trait b').style.width = '100%'; } }
function regler() {
  const r = E.regl, l = $('#lecteur'); l.dataset.theme = r.theme; l.style.setProperty('--lxt', r.taille + 'px'); l.style.setProperty('--lxp', POL[r.police][0]); l.style.setProperty('--lxi', INT[r.inter]); l.style.setProperty('--lxm', MAR[r.marge] + 'px');
  $('.lxn').style.opacity = (100 - r.lum) / 100 * .62; $('#lx').classList.toggle('pg', r.defil === 'pages'); l.classList.toggle('enpages', r.defil === 'pages'); Z.style.touchAction = r.defil === 'pages' ? 'none' : 'pan-y'; Z.style.overflowX = r.defil === 'pages' ? 'auto' : 'hidden'; Z.style.overflowY = r.defil === 'pages' ? 'hidden' : 'auto'; caler(); barreEtat();
}
function changer(k, v) { const p = ancre; E.regl[k] = v; garder(); regler(); if (p) allerA(p); }   // on change la forme, jamais l'endroit
function panneau(o) {
  const pn = $('#pn'), r = E.regl; if (!o) { pn.classList.remove('on'); if (r.defil === 'auto') defiler(true); return; } defiler(false); const h = { livre: 560, sommaire: 600, reglages: 540, chercher: 600 }[o];
  const cx = (k, l) => `<div class="cx ${k === 'theme' ? 'pages' : ''}">${l.map(([v, t, st]) => `<button data-regl="${k}" data-v="${v}" class="${String(r[k]) === String(v) ? 'on' : ''}" ${st ? `style="${st}"` : ''}>${t}</button>`).join('')}</div>`;
  const gl = (k, a, b, v) => `<div class="gl">${a}<div class="pi" data-gl="${k}"><b style="width:${v}%"></b><i style="left:${v}%"></i></div>${b}</div>`;
  const li = (e) => `<svg width="22" height="18" viewBox="0 0 22 18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round">${[0, 1, 2].map((i) => `<path d="M2 ${9 + (i - 1) * e}h18"/>`).join('')}</svg>`, ma = (m) => `<svg width="22" height="18" viewBox="0 0 22 18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M1 1v16M21 1v16" opacity=".45"/><path d="M${m} 5h${22 - 2 * m}M${m} 9h${22 - 2 * m}M${m} 13h${22 - 2 * m}"/></svg>`;
  const corps = {
    chercher: `<div class="champr"><input id="pnQ" placeholder="Un mot du livre" autocomplete="off" aria-label="Chercher dans le livre"><span class="rond v" style="width:44px;height:44px">${ic('loupe', 21, 2.3)}</span></div><div id="pnR" style="margin-top:12px"></div>`,
    livre: `<div style="display:flex;gap:15px">${couv('mer', 92)}<div style="flex:1;display:flex;flex-direction:column"><div class="geant" style="font-size:33px">${gt(['Ce que garde', 'la mer'])}</div><div style="margin-top:8px;font-weight:650">${LIVRE.auteur}</div><div class="pt" style="margin-top:auto">Récit · 300 pages<br>Paru le 14 octobre 2026</div></div></div><p class="lit" style="font-weight:450;font-size:16px;line-height:1.48;letter-spacing:0;margin:17px 0 0">${LIVRE.desc[0]} ${LIVRE.desc[1]}</p>
      <div class="actes" style="margin-top:17px;grid-template-columns:1fr 1fr"><button data-marque>${ic('marque', 23, 2)}Marquer</button><button data-cherche>${ic('loupe', 23, 2)}Chercher</button></div>`,
    sommaire: `<div class="lignes som" id="pnSom" style="position:relative;height:calc(min(600px,var(--H)*.88) - 100px);overflow-y:auto;scrollbar-width:none;border-radius:20px 20px 0 0;border-bottom:0">${C.map((c, i) => { const ici = (ancre || { ch: 0 }).ch === i; return `<button data-chap="${i}" class="${ici ? 'ici' : ''}"><span class="geant n">${i + 1}</span><span class="lit" style="flex:1">${c.t}</span><span class="pgn">${ici ? 'Ici' : Math.max(1, Math.round(c.avant / 250))}</span></button>`; }).join('')}</div>`,
    reglages: `<div style="margin-top:-6px"><div class="lgr"><span>Taille</span>${gl('taille', '<b style="font-size:14px;font-family:Literata">A</b>', '<b style="font-size:23px;font-family:Literata;line-height:1">A</b>', (r.taille - 15) / 11 * 100)}</div>
      <div class="lgr"><span>Police</span>${cx('police', Object.entries(POL).map(([k, [f, t]]) => [k, t, `font-family:${f};font-size:${k === 'lisible' ? 12.5 : 13.5}px`]))}</div><div class="lgr"><span>Interligne</span>${cx('inter', [['serre', li(4)], ['normal', li(5.5)], ['aere', li(7)]])}</div><div class="lgr"><span>Marges</span>${cx('marge', [['etroite', ma(4)], ['moyenne', ma(6)], ['large', ma(8)]])}</div>
      <div class="lgr"><span>Luminosité</span>${gl('lum', ic('soleil', 17, 1.7), ic('soleil', 24, 1.7), r.lum)}</div>
      <div class="lgr"><span>Page</span>${cx('theme', [['papier', 'Papier', 'background:#FBF8F1'], ['blanc', 'Blanc', 'background:#fff'], ['brun', 'Brun', 'background:#271211;color:#EADFE0'], ['noir', 'Noir', 'background:#181010;color:#EDE5DA']])}</div>
      <div class="lgr"><span>Défilement</span>${cx('defil', [['continu', 'Continu'], ['pages', 'Pages'], ['auto', 'Auto']])}</div></div>${r.defil === 'auto' ? `<div class="lgr"><span>Vitesse</span>${gl('vit', '<span class="pt">Lent</span>', `<span style="font-size:13px;font-weight:650">${r.vit} mots/min</span>`, (r.vit - 80) / 240 * 100)}</div>` : ''}` }[o];
  pn.style.height = Math.min(o === 'reglages' && r.defil === 'auto' ? 592 : h, EC.H * .88) + 'px'; pn.innerHTML = `<div class="tire"></div><div class="dansf"><div class="hautp"><div class="pil">${[['livre', 'Livre'], ['sommaire', 'Sommaire'], ['reglages', 'Réglages']].map(([k, t]) => `<button data-pn="${k}" class="${k === o || (k === 'livre' && o === 'chercher') ? 'on' : ''}">${t}</button>`).join('')}</div>${rond('croix', 'data-pn="" aria-label="Fermer"')}</div>${corps}</div>`;
  $('#lecteur').classList.remove('nu'); void pn.offsetWidth; pn.classList.add('on'); if (o === 'sommaire') { const z = $('#pnSom'), i = $('#pnSom .ici'); z.scrollTop = i.offsetTop - z.clientHeight / 2 + 29; }
}
let tPil; const veille = () => { clearTimeout(tPil); $('.lxa')?.classList.remove('dort'); tPil = setTimeout(() => $('.lxa')?.classList.add('dort'), 3000); };
function pauseAuto() { if (!auto) return defiler(true); cancelAnimationFrame(auto); auto = 0; clearTimeout(tPil); const b = $('[data-pause]'); b.innerHTML = ic('lire_', 18, 2.2); b.setAttribute('aria-label', 'Reprendre'); }
function defiler(marche) {
  cancelAnimationFrame(auto); auto = 0; clearTimeout(tPil); $('.lxa')?.remove(); if (!marche) return; let av = performance.now(), y = Z.scrollTop;
  const signes = $('#lx').textContent.length / $('#lx').offsetHeight, tour = (t) => { y += E.regl.vit * 5.9 / 60 / signes * (t - av) / 1000; av = t; Z.scrollTop = y; auto = requestAnimationFrame(tour); }; auto = requestAnimationFrame(tour);
  $('#lecteur').insertAdjacentHTML('beforeend', `<div class="lxa"><button data-vit="-20" aria-label="Moins vite">${ic('moins', 18, 2.2)}</button><span id="lxV">${E.regl.vit} mots/min</span><button data-vit="20" aria-label="Plus vite">${ic('plus', 18, 2.2)}</button><button data-pause aria-label="Pause">${ic('pause', 19, 2.4)}</button></div>`); veille();
}

/* ── Passer d'un écran à l'autre ── */
const SEUL = 'Dans cette maquette, un seul livre s’ouvre : « Ce que garde la mer ».';
const dire = (t, annuler) => { $('.avis-app')?.remove(); const e = document.createElement('div'), s = document.createElement('span'); e.className = 'avis-app'; e.setAttribute('role', 'status'); s.textContent = t; e.append(s); if (annuler) { const b = document.createElement('button'); b.textContent = 'Annuler'; b.style.cssText = 'flex:none;font-weight:750;color:var(--orchidee);margin:-12px -10px -12px 0;height:45px;padding:0 10px'; b.onclick = (x) => { x.stopPropagation(); e.remove(); annuler(); }; e.append(b); } $('#scene').append(e); setTimeout(() => e.remove(), annuler ? 6000 : 3200); };
let ici = 'accueil'; const PLEIN = new Set(['entree', 'livre', 'lecteur', 'nouvelle', 'oeuvre', 'editeur', 'apercu', 'auteur', 'affiches', 'court', 'pose', 'avis', 'bible', 'passage', 'arret']);
/* Les pages posées par-dessus un onglet : un livre, un auteur, un texte, une page blanche. Le chemin garde la place et le contenu de chacune : « retour » ramène exactement où l'on était. */
const OUV = {}, CHEMIN = [], DEPART = { v: 'accueil', s: 0 };
const place = () => { const d = $('#' + ici + ' .def'); return { v: ici, x: OUV[ici], s: d ? d.scrollTop : 0, volet: voletAu }; }, memePage = (e, v, x) => e && e.v === v && JSON.stringify(e.x) === JSON.stringify(x);
const poserPage = (v, x) => { OUV[v] = x; $('#' + v).innerHTML = ECRANS[v](x); if (APRES[v]) APRES[v](x); };
function remettre({ v, x, s, volet }) {
  if (v === 'lecteur') return;   // le livre est resté ouvert dessous, à sa place
  if (volet != null) voletAu = volet; if (v === 'livre') { livre(x); $$('#livre .dv').forEach((e) => { e.style.transition = 'none'; e.classList.add('on'); }); } else if (v in OUV) poserPage(v, x); else return redessiner(v);
  const d = $('#' + v + ' .def'); if (d) { d.scrollTop = s; d.dispatchEvent(new Event('scroll')); }
}
async function ouvrirPage(v, x, source, apres) {
  if (memePage(CHEMIN.at(-1), v, x)) return sortir();   // jamais deux fois la même page dans le chemin
  const e = $('#' + v), d = $('#' + ici), carte = source && source.matches('.vg') && !matchMedia('(prefers-reduced-motion:reduce)').matches; document.activeElement?.blur(); CHEMIN.push(place()); poserPage(v, x); if (apres) apres(); montrer(v); d.style.visibility = 'visible'; e.style.zIndex = 47;
  if (carte) await grandir(source, e); else await e.animate([{ opacity: 0, transform: 'translateY(26px)' }, { opacity: 1, transform: 'none' }], { duration: 280, easing: EASE }).finished; d.style.visibility = e.style.zIndex = '';
}
/* une petite affiche grandit jusqu'à remplir l'écran, puis le texte s'y pose */
async function grandir(carte, e) {
  const r = carte.getBoundingClientRect(), v = carte.cloneNode(true), P = e.querySelector('.pub[data-p="' + carte.dataset.voirtexte + '"]'); e.style.opacity = 0; P?.classList.remove('vu'); v.classList.add('envol'); $('#scene').append(v); carte.style.visibility = 'hidden';
  [...v.children].filter((c) => !c.matches('.fond,.voilep')).forEach((c) => c.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 140, fill: 'both' }));
  await v.animate([{ left: r.left + 'px', top: r.top + 'px', width: r.width + 'px', height: r.height + 'px', borderRadius: '14px' }, { left: 0, top: 0, width: EC.L + 'px', height: EC.H + 'px', borderRadius: 0 }], { duration: 380, easing: 'cubic-bezier(.3,.6,.1,1)', fill: 'both' }).finished; e.style.opacity = carte.style.visibility = ''; P?.classList.add('vu'); v.remove();
}
async function sortir() {
  if (ici === 'livre') return fermerLivre(); const de = CHEMIN.pop() || DEPART, e = $('#' + ici); document.activeElement?.blur(); remettre(de); montrer(de.v); if (ongletDe(de.v)) activer(ongletDe(de.v)); e.style.visibility = 'visible'; e.style.zIndex = 47;
  await e.animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(22px)' }], { duration: 230, easing: EASE }).finished; e.style.visibility = e.style.zIndex = '';
}
/* la recherche s'ouvre en rond depuis le doigt, et se referme dans la croix. Un tracé, pas circle() : avec circle(), Chrome et Edge oublient de dessiner l'écran du dessous */
const rondEn = (x, y, r) => ({ clipPath: `path("M${x - r} ${y}A${r} ${r} 0 1 0 ${x + r} ${y}A${r} ${r} 0 1 0 ${x - r} ${y}Z")` });
function ouvrirRech(m = '', source) {
  if (ici !== 'rechercher') rechDe = PLEIN.has(ici) ? (CHEMIN[0] || DEPART).v : ici; for (const k in RESTE) if (RESTE[k] === 'rechercher') delete RESTE[k]; const r = source && source.offsetWidth ? source.getBoundingClientRect() : { left: 298, top: 42, width: 46, height: 46 }, x = r.left + r.width / 2, y = r.top + r.height / 2;
  const e = $('#rechercher'), dessous = $('#' + rechDe); montrerEcran('rechercher', m); dessous.style.visibility = 'visible'; e.style.zIndex = 31;
  e.animate([rondEn(x, y, 1), rondEn(x, y, 900)], { duration: 420, easing: 'cubic-bezier(.35,.1,.25,1)' }).finished.finally(() => { dessous.style.visibility = ''; e.style.zIndex = ''; });
}
async function fermerRech() {
  const v = rechDe, e = $('#rechercher'), t = $('#rcDef'); document.activeElement?.blur(); redessiner(v); const y = 65 - Math.min(0, t.scrollTop); montrer(v); activer(ongletDe(v)); e.style.visibility = 'visible'; e.style.zIndex = 31;
  await e.animate([rondEn(321, y, 900), rondEn(321, y, 1)], { duration: 340, easing: 'cubic-bezier(.4,0,.3,1)' }).finished; e.style.visibility = e.style.zIndex = '';
}
const montrerEcran = (v, m) => { noterChapitre(); if (v === 'nouvelle') OUV.nouvelle = m; const meme = ici === v && $('#' + v + ' .def'), s = meme ? meme.scrollTop : 0; $('#' + v).innerHTML = ECRANS[v](m); if (APRES[v]) APRES[v](m); const d = $('#' + v + ' .def'); if (s && d && m !== 'textes') { d.scrollTop = s; d.dispatchEvent(new Event('scroll')); } if (/menu|tri|chapitres|options/.test(m || '')) $('#' + v + ' .feuille')?.classList.add('anime'); montrer(v); activer(ongletDe(v) || 'plume'); if (!/^(editeur|apercu)$/.test(v)) CHEMIN.length = 0; if (!/menu|tri/.test(m || '')) MODE[v] = m; const f = /menu|tri/.test(m || ''); $('.cinq').style.visibility = $('.sous').style.visibility = f ? 'hidden' : '';  };
const FOND = { notes: 'var(--noir)' }, RACINE = { accueil: 'accueil', inspiration: 'inspiration', plume: 'ecrire', notes: 'notes', profil: 'profil' }, MODE = {}, RESTE = {};
let rechDe = 'accueil';   // Rechercher s'ouvre depuis un onglet, et y reste : la croix ramène au même endroit
const ongletDe = (v) => Object.keys(RACINE).find((k) => RACINE[k] === (v === 'rechercher' ? rechDe : v));
function activer(k) {   // la lumière violette glisse au-dessus de l'onglet choisi
  const c = $('.cinq'), s = $('.sous'); $$('.cinq button').forEach((b) => b.classList.toggle('on', b.dataset.onglet === k)); c.style.setProperty('--x', MQ[k] + 'px'); $('.mq').style.opacity = k === 'plume' ? 0 : 1; c.style.background = k === 'notes' ? '#2D2622' : ''; for (const e of [c, s]) e.style.setProperty('--fond', FOND[k] || 'var(--papier)');
}
function barreEtat() {
  const s = (i) => { const d = $(i); return d ? d.scrollTop : 0; }, clair = { entree: 1, accueil: 1, notes: 1, profil: s('#pfDef') < 264, livre: s('#lvDef') >= 300 ? s('#lvDef') < 990 : /#FCFAF5/.test(DESSIN[livreOuvert]), auteur: auClair(), court: TX && TX.f in SOMBRE, editeur: !!E.ecrit.nuit || H.get('m') === 'nuit', lecteur: /brun|noir/.test(E.regl.theme), passage: /brun|noir/.test(E.regl.theme), arret: !!$('#arret [data-clair]') }[ici];
  const cr = 'var(--papier)', B = { accueil: ['#acDef', 330, '#181010', '#181010'], ecrire: ['#ecDef', 262, 'var(--lilas)', cr], rechercher: ['#rcDef', 190, 'var(--tilleul)', cr], notes: ['#ntDef', 1e9, 'var(--noir)'], profil: ['#pfDef', 262, 'var(--violet)', cr], avis: ['#avDef', 246, 'var(--or)', cr], oeuvre: ['#oeDef', 270, 'var(--lilas)', cr], bible: ['#biDef', 240, 'var(--tilleul)', cr] }[ici], y = B ? s(B[0]) : 0;
  const affiche_ = teindre();
  $('#vh').style.opacity = y > 6 ? 1 : 0; if (B) $('#vh').style.setProperty('--c', y < B[1] ? B[2] : B[3]);   // rien ne passe jamais sous l'heure
  $('#etat').style.color = !$('#bj:not(.va)') && (affiche_ ?? clair) ? '#fff' : 'var(--encre)'; $('#etat').style.opacity = ici === 'lecteur' && $('#lecteur').classList.contains('nu') ? 0 : 1;
}
function montrer(v) { ici = v; $$('.vue').forEach((e) => e.classList.toggle('on', e.id === v)); const p = PLEIN.has(v); $('.cinq').style.transform = p ? 'translateY(calc(100% + 44px))' : ''; $('.sous').style.opacity = p ? 0 : 1; barreEtat(); }
function redessiner(v) {   // le contenu peut avoir changé pendant qu'on était ailleurs ; la place, elle, ne bouge pas
  const d = $('#' + v + ' .def'), s = d ? d.scrollTop : 0; if (v === 'accueil') return accueil(); if (v === 'rechercher' && d) return; if (/inspiration|affiches/.test(v) && d) return majFil();
  if (v === 'livre') livre(); else { const m = v in OUV ? OUV[v] : MODE[v]; $('#' + v).innerHTML = ECRANS[v](m); if (APRES[v]) APRES[v](m); } const n = $('#' + v + ' .def'); if (s && n) { n.scrollTop = s; n.dispatchEvent(new Event('scroll')); }
}
function allerOnglet(k) {   // chaque onglet garde sa place ; toucher celui qui est ouvert ramène à son premier écran, puis en haut
  $('.cinq').style.visibility = $('.sous').style.visibility = ''; CHEMIN.length = 0; const de = ongletDe(ici), r = RACINE[k]; let v = RESTE[k] || r;
  if (de === k) { if (ici === r && !MODE[r]) { const f = $('#' + r + ' .def'); if (f.scrollTop > 2400) f.scrollTop = 1600; f.scrollTo({ top: 0, behavior: 'smooth' }); return; } v = r; delete MODE[r]; } else if (de) RESTE[de] = ici;
  delete RESTE[k]; redessiner(v); montrer(v); activer(k);
}
async function ouvrirLivre(source, id = 'mer') {   // la petite couverture grandit jusqu'à remplir l'écran
  if (sansReseau(connu('livre', id), 'La page de ce livre n’est pas encore sur ce téléphone.', () => ouvrirLivre(source, id))) return; voir('livre', id);
  if (memePage(CHEMIN.at(-1), 'livre', id)) return sortir(); CHEMIN.push(place()); livre(id); const r = source.getBoundingClientRect(), v = source.matches('.couv') ? source.cloneNode(true) : document.createRange().createContextualFragment(couv(id, 62)).firstChild; if (!source.matches('.couv')) v.style.borderRadius = '50%'; v.querySelector('.vid')?.remove(); Object.assign(v.style, { position: 'absolute', zIndex: 45, left: r.left + 'px', top: r.top + 'px', width: r.width + 'px', height: r.height + 'px', aspectRatio: 'auto' }); $('#scene').append(v); source.style.visibility = 'hidden';
  $('.cinq').style.transform = 'translateY(calc(100% + 44px))'; await v.animate([{}, { left: 0, top: 0, width: EC.L + 'px', height: EC.H + 'px', borderRadius: 0 }], { duration: 460, easing: 'cubic-bezier(.3,.6,.1,1)', fill: 'forwards' }).finished; montrer('livre'); v.remove(); source.style.visibility = '';
}
async function fermerLivre() {   // le chemin inverse : le texte s'efface, la couverture redevient nette et retourne à sa place
  const f = $('#livre .fond'), o = { duration: 200, easing: EASE, fill: 'forwards' }, loin = $('#lvDef').scrollTop > 0; $('.lva').classList.remove('on'); $('.lvt').classList.remove('on'); $('.lvi').style.opacity = 0;
  $('.lvh').animate([{ opacity: 1 }, { opacity: 0 }], o); if (loin) { $('#lvDef').animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(56px)' }], o); $('#livre .voile').animate([{ opacity: getComputedStyle($('#livre .voile')).opacity }, { opacity: 0 }], o); $('#livre .fond .ti').animate([{ opacity: 0 }, { opacity: 1 }], o); await f.animate([{ filter: f.style.filter, transform: f.style.transform }, { filter: 'blur(0px) saturate(1)', transform: 'scale(1)' }], o).finished; }
  const v = f.querySelector('.couv').cloneNode(true); v.querySelector('.ti').style.opacity = 1; Object.assign(v.style, { position: 'absolute', zIndex: 45, left: 0, top: 0, width: EC.L + 'px', height: EC.H + 'px', aspectRatio: 'auto', borderRadius: 0 }); $('#scene').append(v);
  const de = CHEMIN.pop() || DEPART; remettre(de); montrer(de.v); const c = $$('#' + de.v + ' [data-couv="' + livreOuvert + '"]').find((e) => { const r = e.getBoundingClientRect(); return r.top > 0 && r.top < 700 && r.left < 300; });
  if (c) { const r = c.getBoundingClientRect(); c.style.visibility = 'hidden'; await v.animate([{}, { left: r.left + 'px', top: r.top + 'px', width: r.width + 'px', height: r.height + 'px', borderRadius: '9px' }], { duration: 400, easing: 'cubic-bezier(.3,.6,.1,1)', fill: 'forwards' }).finished; c.style.visibility = ''; }
  else await v.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 240, easing: EASE, fill: 'forwards' }).finished; v.remove();
}
async function lire(depuis) {
  let p = E.pos.mer; const neuf = !p; const deux = POSITION.choisir(p, E.ailleurs, motsA); p = deux.garder; if (p) p = { ...p, ...POSITION.retrouver(p, C) }; const venu = ici, sLivre = venu === 'livre' ? $('#lvDef').scrollTop : 0; lecteur(p ? p.ch : 0); const l = $('#lecteur'); l.dataset.s = sLivre; l.classList.add('on'); l.style.zIndex = 46; const t = $('#lxDef'); t.style.opacity = 0;
  $('.cinq').style.transform = 'translateY(calc(100% + 44px))'; if (p) allerA(p); await l.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 260, easing: 'ease-out' }).finished; t.style.opacity = ''; montrer('lecteur'); l.style.zIndex = '';
  await t.animate([{ opacity: 0, transform: 'translateY(12px)' }, { opacity: 1, transform: 'none' }], { duration: 520, easing: EASE }).finished; if (p) allerA(p, true); infos(); sauver(); l.dataset.venu = venu; if (E.regl.defil === 'auto') defiler(true); if (deux.proposer) ailleurs(deux.proposer); return neuf;
}
async function quitter() {
  sauver(); defiler(false); const l = $('#lecteur'), v = l.dataset.venu || 'accueil', avant = +(l.dataset.avant || 0); if (v === 'livre') { livre(); $('#lvDef').scrollTop = +l.dataset.s || 0; $$('#livre .dv').forEach((e) => { if (e.getBoundingClientRect().top < EC.H) { e.style.transition = 'none'; e.classList.add('on'); } }); defLivre(); } else redessiner(v);
  montrer(v); const b = $('#acRep .trait b, #ntDef .trait b'), w = b && b.style.width; if (b && v !== 'livre') { b.style.transition = 'none'; b.style.width = avant + '%'; void b.offsetWidth; b.style.transition = ''; }
  l.classList.add('on'); l.style.zIndex = 46; await l.animate([{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(18px)' }], { duration: 260, easing: EASE }).finished; l.classList.remove('on'); l.style.zIndex = ''; if (b) b.style.width = w;
}
document.addEventListener('pointerdown', () => { tenu = 0; }, true);   // le doigt qui se lève après un appui long n'appuie sur rien
document.addEventListener('click', async (e) => {
  if (tenu) return;
  const d = (s) => e.target.closest(s); let b; for (const f of TOUCHES) if (f(d, e)) return;
  if ((b = d('[data-va]'))) return montrerEcran(b.dataset.va, b.dataset.m || undefined); if ((b = d('[data-onglet]'))) return allerOnglet(b.dataset.onglet);
  if ((b = d('[data-voir]'))) { if (b.closest('.bas')) fermerBas(); return ouvrirRech(b.dataset.voir, b); } if (d('[data-croix]')) return fermerRech();
  if ((b = d('[data-rangee]'))) { if (b.dataset.rangee === rangee) return; rangee = b.dataset.rangee; $('#acRg').innerHTML = blocRangee(); $('#acRg .rang').classList.add('arrive'); return; }
  
  if ((b = d('[data-lire]'))) { const l = b.dataset.lire; if (sansReseau(lisible(l), 'Ce livre n’est pas encore sur ce téléphone.', () => b.click())) return; return l === 'mer' ? lire(ici) : dire(SEUL); }
  if ((b = d('[data-livre]'))) { if (b.closest('.bas')) fermerBas(); return ouvrirLivre(b.querySelector('.couv') || b, b.dataset.livre); }
  if (d('[data-retour]')) return fermerLivre(); if (d('[data-quitter]')) return quitter();
  if (d('[data-finlu]')) { partie = 'lectures'; rayon.lectures = E.fini.mer ? 'finis' : 'encours'; CHEMIN.length = 0; delete RESTE.notes; $('#lecteur').dataset.venu = 'notes'; activer('notes'); return quitter(); }
  if ((b = d('[data-filtre]'))) { filtre = b.dataset.filtre; return montrerEcran('ecrire'); } if ((b = d('[data-tri]'))) { tri = b.dataset.tri; return montrerEcran('ecrire'); }
 
  if (d('[data-une]')) { b = d('[data-une]'); if (E.fav.mer) delete E.fav.mer; else E.fav.mer = Date.now(); garder(); b.innerHTML = ic('coeur', 21, 2, E.fav.mer ? 'var(--violet)' : ''); b.classList.remove('bat'); void b.offsetWidth; b.classList.add('bat'); return; }
  if ((b = d('[data-note]'))) { const l = ici === 'livre' ? livreOuvert : 'mer'; E.note[l] = +b.dataset.note; garder(); b.closest('.etoiles').outerHTML = etoiles(E.note[l]); return; } if (d('[data-prevenir]')) { d('[data-prevenir]').textContent = 'C’est noté'; return; }
  if (d('[data-marque]')) { garderNote({ q: 'Marque-pages', page: pageDe(ancre), ch: ancre.ch, b: ancre.b, c: ancre.c }); d('[data-marque]').classList.add('on'); d('[data-marque]').innerHTML = ic('coche', 23, 2.4) + 'Marquée'; return; }
  if (d('[data-toutchap]')) { const n = $('#lvSom button').length; $('#lvSom').innerHTML = sommaireLivre(n > 4 ? 4 : C.length); d('[data-toutchap]').textContent = n > 4 ? 'Voir tout' : 'Réduire'; return; }
  if ((b = d('[data-ouvrechap]'))) { const i = +b.dataset.ouvrechap; if (!C[i].b) return dire('Ce chapitre n’est pas écrit dans la maquette.'); E.pos.mer = { ch: i, b: 0, c: 0, le: new Date().toISOString(), appareil: 'ce téléphone' }; garder(); return lire('livre'); }
  if ((b = d('[data-forme]'))) { e.preventDefault(); const f = b.dataset.forme, t = $('#edT'); if (/^(un|re)do$/.test(f)) return revenir(f === 'undo' ? -1 : 1); if (f === 'removeFormat' && getSelection().isCollapsed) return dire('Choisissez d’abord des mots.'); if (!t.contains(document.activeElement) && document.activeElement !== t) t.focus(); if (BLOCS[f]) document.execCommand('formatBlock', false, blocIci() === BLOCS[f] ? 'p' : BLOCS[f]); else document.execCommand(f); etatForme(); return; }
  if ((b = d('[data-pn]'))) return panneau(b.closest('.lxc') && $('#pn').classList.contains('on') ? '' : b.dataset.pn);   // « i » ouvre, et referme
  if ((b = d('[data-chap]'))) { const i = +b.dataset.chap; if (!C[i].b) return dire('Ce chapitre n’est pas écrit dans la maquette.'); return sauter({ ch: i, b: 0, c: 0 }); }
  if ((b = d('[data-regl]'))) { changer(b.dataset.regl, b.dataset.v); return panneau('reglages'); }
  if ((b = d('[data-gl]'))) { const r = b.getBoundingClientRect(), v = Math.min(1, Math.max(0, (e.clientX - r.left) / r.width)), k = b.dataset.gl; changer(k, k === 'taille' ? Math.round((15 + v * 11) * 2) / 2 : k === 'lum' ? Math.round(v * 100) : Math.round((80 + v * 240) / 10) * 10); return panneau('reglages'); }
  if ((b = d('[data-vit]'))) { E.regl.vit = Math.min(320, Math.max(80, E.regl.vit + +b.dataset.vit)); garder(); return defiler(true); } if (d('[data-pause]')) return pauseAuto();
  if (d('[data-ph]')) { const l = d('[data-ph]').dataset.ph, t = $('#lecteur').dataset.phrase; lacher(); if (l === 'Garder') { garderNote({ ch: ancre.ch, texte: t }); dire('Gardée dans Notes.'); } if (l === 'Copier') copier(t); if (l === 'Partager') { PHRASE = { t, ch: ancre.ch }; menuPartager('texte', 'phrase'); } if (l === 'Noter') noter(t); return; }
  if (d('[data-notefin]')) { const t = $('#ntT').value.trim(); garderNote({ ch: ancre.ch, texte: $('#lecteur').dataset.phrase, note: t || undefined }); $('.nt').remove(); $('.ntv').remove(); return dire('Gardée dans Notes.'); } if (d('[data-notenon]')) { $('.nt').remove(); $('.ntv').remove(); return; }
  if (d('[data-cherche]')) return panneau('chercher'); if ((b = d('[data-trouve]'))) { const [ch, bl, c] = b.dataset.trouve.split(',').map(Number); return sauter({ ch, b: bl, c }); }
  if (d('[data-revenir]')) { const p = origine; $('.lxr').remove(); origine = null; if (!charges.includes(p.ch)) lecteur(p.ch); allerA(p, true); sauver(); return; }
  if ((b = d('[data-passage]'))) return ouvrirPassage(b.dataset.passage); if (d('[data-avis]')) { $('#lvNote').innerHTML = etoiles(E.note[livreOuvert] || 0); return; }
  if (d('[data-aller]')) { const q = { ...proposee, ...POSITION.retrouver(proposee, C) }; $('.lxd').remove(); if (!charges.includes(q.ch)) lecteur(q.ch); allerA(q, true); sauver(); return; } if (d('[data-rester]')) { $('.lxd').remove(); E.ailleurs = null; garder(); return; }
  if ((b = d('[data-acte]'))) { const k = b.dataset.acte, l = livreOuvert; if (k === 'tel') { if (E.tel[l]) return; if (sansReseau(false, 'Télécharger demande Internet.', () => b.click())) return; if (!aMoi(l)) return menuAcheter(l); E.tel[l] = 'cours'; $('#lvActes').innerHTML = actes(); await attends(700); E.tel[l] = 'oui'; } else if (E[k][l]) delete E[k][l]; else E[k][l] = Date.now();
    garder(); $('#lvActes').innerHTML = actes(); if (k === 'fav') { b.innerHTML = ic('coeur', 22, 2, E.fav[l] ? 'var(--violet)' : ''); b.classList.remove('bat'); void b.offsetWidth; b.classList.add('bat'); } return; }
  if (d('#lxDef')) { if (Date.now() - tourne < 350) return; if ($('.lxs')) { lacher(); return; } if ($('#pn').classList.contains('on')) return panneau(''); if (auto && $('.lxa.dort')) { veille(); return; } if (E.regl.defil === 'pages' && (e.clientX < 90 || e.clientX > 270)) { tourner(e.clientX > 180 ? 1 : -1); return; } $('#lecteur').classList.toggle('nu'); barreEtat(); return; }
  if ((b = d('button')) && !b.closest('form,.cx,#entree')) dire('Ce bouton est dessiné, pas encore branché.');   // jamais un bouton muet
});
document.addEventListener('mousedown', (e) => { if (e.target.closest('[data-forme]')) e.preventDefault(); });
document.addEventListener('input', (e) => { const t = e.target; if (t.id === 'rcQ') { liste = ''; majRech(t.value); } if (t.id === 'pnQ') $('#pnR').innerHTML = trouvailles(t.value); if (t.id === 'edT') { $('#edT .fant')?.remove(); $('#edT .cur')?.remove(); t.dataset.vide = ''; const s = $('#edE'); s.textContent = '…'; clearTimeout(s.t); s.t = setTimeout(() => { noterChapitre(); s.innerHTML = ic('coche', 14, 3) + 'Enregistré'; }, 500); } });
document.addEventListener('focusin', (e) => { const t = e.target; if (t.id !== 'edT') return; $('.cur', t)?.remove(); $('.fant', t)?.remove(); document.execCommand('defaultParagraphSeparator', false, 'p'); if (!t.innerHTML.trim()) { t.innerHTML = '<p><br></p>'; const r = document.createRange(); r.setStart(t.firstChild, 0); r.collapse(true); const s = getSelection(); s.removeAllRanges(); s.addRange(r); } });
document.addEventListener('submit', (e) => { if (e.target.id !== 'idee') return; e.preventDefault(); const t = e.target.elements.t.value.trim(); if (!t) return e.target.elements.t.focus(); E.textes.unshift({ id: 't' + Date.now(), etat: 'prive', t, f: 'lilas', le: Date.now() }); garder(); montrerEcran('ecrire', 'textes'); });

/* ── Départ ── */
document.body.innerHTML = `<div class="ecran" id="scene">${['entree', 'accueil', 'inspiration', 'rechercher', 'ecrire', 'notes', 'profil', 'nouvelle', 'oeuvre', 'editeur', 'apercu', 'livre', 'lecteur', 'auteur', 'affiches', 'court', 'pose', 'avis', 'bible', 'passage', 'arret'].map((v) => `<section class="vue" id="${v}"></section>`).join('')}<div class="vh" id="vh"></div>${cinq('accueil')}${etat().replace('class="etat"', 'class="etat" id="etat"')}</div>`;
/* tout ce qui s'affiche passe par là, y compris ce que les personnes écrivent ; jamais ce qu'elles sont en train d'écrire */
const coller = (e) => { if (e.nodeType === 3) e = e.parentElement; if (!e || e.nodeType !== 1 || e.closest('[contenteditable],textarea,svg')) return; const w = document.createTreeWalker(e, 4); let t; while ((t = w.nextNode())) if (/ [;:!?»]|« /.test(t.data) && !t.parentElement.closest('[contenteditable],textarea')) t.data = fr(t.data); };
new MutationObserver((l) => l.forEach((m) => m.addedNodes.forEach(coller))).observe($('#scene'), { childList: true, subtree: true });
document.documentElement.classList.add(E.compte && E.compte.ouvert ? 'av-clair' : 'av-noir');   // comme l'écran de démarrage d'Android : noir, ou clair si un compte est ouvert
function depart() { document.documentElement.classList.remove('av-clair', 'av-noir'); CHEMIN.length = 0; $$('.bas').forEach((e) => e.remove()); calmer(); document.documentElement.classList.toggle('fige', H.has('fige'));   // pour les images : #v=ecran&…
  const n = (k, d = 0) => +(H.get(k) ?? d); if (H.has('neuf')) { E = structuredClone(DEF); garder(); } const seul = !H.has('v'), v = seul ? (E.compte && E.compte.ouvert ? 'accueil' : 'entree') : H.get('v') === 'bonjour' ? 'accueil' : H.get('v'); montre(); $('#bj')?.remove(); $('.fen')?.remove(); const pied = [$('.cinq'), $('.sous')]; for (const e of pied) e.style.transition = 'none'; requestAnimationFrame(() => requestAnimationFrame(() => { for (const e of pied) e.style.transition = ''; }));   // au premier instant, rien ne glisse
  if (v !== 'entree' && !(E.compte && E.compte.ouvert)) { E.compte = { nom: 'Naomi Kalala', email: 'naomi@exemple.cd', ouvert: true }; garder(); }
  if (v === 'entree') { const m = H.get('m') || (seul && !E.vuIntro ? 'intro' : 'connexion'), fin = m === 'bienvenue' || m === 'retour'; entree(fin || m === 'intro' ? 'inscription' : m, m === 'intro'); if (H.get('mo') === 'nuit' || m === 'retour') { V.p = 0; dessiner(); } montrer('entree'); if (H.has('p')) { V.p = n('p'); V.sens = n('sens', 1); dessiner(); } if (H.has('rempli') || H.has('clav')) poser(); if (fin) bienvenue(H.get('nom') || 'Naomi', m === 'bienvenue'); if (m === 'intro') intro(); if (H.has('fen')) fenetreGoogle(); if (m === 'expiree') connexionExpiree(); if (window.apresDepart) apresDepart(); return; }
  if (H.has('ex')) E.pos.mer = { ch: 3, b: 8, c: 0, le: new Date().toISOString() }; if (H.has('vide') && !E.pos.mer) Object.assign(E, { fav: {}, biblio: {}, tel: {}, garde: [], textes: [], charte: 0 }); if (H.has('photo')) E.moi.photo = H.get('photo'); if (H.has('centres')) E.centres = H.get('centres').split(','); if (H.has('p')) partie = H.get('p'); if (H.has('r')) rayon[partie] = H.get('r'); for (const k of ['fav', 'biblio', 'aime']) if (H.has(k)) E[k].mer = Date.now(); if (H.has('suit')) for (const k of H.get('suit').split(',')) E.suivis[k] = 1; if (H.has('tel')) E.tel.mer = 'oui'; for (const k of ['theme', 'defil', 'police', 'inter', 'marge']) if (H.has(k)) E.regl[k] = H.get(k); for (const k of ['taille', 'lum', 'vit']) if (H.has(k)) E.regl[k] = n(k); inscrire();
  if (H.has('sansplume')) E.sansPlume = 1; if (H.has('reponse')) repondre(H.get('reponse') === 'oui'); if (H.has('prevue')) poserEtat(H.get('prevue'), { s: 'prevue', pour: matin(7) });
  if (!envoyerAttente() && !echoir() && !enLigne()) dire('Hors ligne. Ce qui est sur ce téléphone reste ouvert.');
  accueil(); if (v === 'accueil') { montrer('accueil'); activer('accueil'); $('#acDef').scrollTop = n('s'); if (seul || H.get('v') === 'bonjour') bonjour(); }
  if (v === 'court' || v === 'pose') { activer('plume'); TX = { id: 'essai', etat: '', t: H.get('t') || 'On ne garde que ce que l’on a donné.', c: 'uni', f: 'lilas' }; poserPage(v); montrer(v); if (window.apresDepart) apresDepart(); return; }
  if (H.has('lien')) { montrer('accueil'); activer('accueil'); ouvrirLien(H.get('lien'))?.then?.(() => window.apresDepart && apresDepart()); return; }
  if (v === 'auteur' || v === 'affiches') { activer('accueil'); if (H.has('volet')) voletAu = H.get('volet'); poserPage(v, v === 'affiches' ? H.get('x').split(',') : H.get('x') || 'nadia'); montrer(v); $$('.pub').forEach((e) => e.classList.add('vu')); $('#' + v + ' .def').scrollTop = n('s'); if (H.has('part')) menuPartager(...H.get('part').split(':')); if (window.apresDepart) apresDepart(); return; }
  if (v === 'passage' || v === 'bible') { activer('accueil'); if (H.has('t')) testament = H.get('t'); if (H.has('bib')) E.bib = refBible(H.get('bib')); poserPage(v, v === 'passage' ? H.get('x') || 'Jean 3' : undefined); montrer(v); if (H.has('s')) $('#' + v + ' .def').scrollTop = n('s'); if (H.has('pris')) bibleTexte().then(() => { PRIS = H.get('pris').split(',').map(Number); majPris(); }); if (window.apresDepart) apresDepart(); return; }
  if (v === 'livre') { livre(H.get('x') || 'mer'); montrer('livre'); $('#lvDef').scrollTop = n('s'); defLivre(); if (H.has('part')) menuPartager(...H.get('part').split(':')); if (H.has('achat')) menuAcheter(livreOuvert); }
  if (v === 'lecteur') { const p = { ch: n('ch', 3), b: n('b'), c: n('c') }; lecteur(p.ch); montrer('lecteur'); if (H.has('b')) allerA(p, H.has('rep')); else if (H.has('s')) Z.scrollTop = n('s'); infos(); if (H.has('nu')) { $('#lecteur').classList.add('nu'); barreEtat(); } if (H.has('pn')) panneau(H.get('pn')); if (H.has('ph')) phrase(...H.get('ph').split(',').map(Number)); if (H.has('ailleurs')) ailleurs({ ch: 4, b: 1, c: 0 }); if (H.has('auto')) { $('#lecteur').classList.add('nu'); barreEtat(); defiler(true); } }
  if (ECRANS[v]) { montrerEcran(v, H.get('m') || undefined); if (v === 'inspiration') departFil(n('s')); else if (H.has('s')) { const d = $('#' + v + ' .def'); if (d) d.scrollTop = n('s'); } } if (H.has('attente')) poserAttente(v); if (H.has('panne')) rate('Nos serveurs ne répondent pas. Rien n’est perdu.', null, false); if (H.has('sansreseau')) rate('Ce livre n’est pas encore sur ce téléphone.', null, true); if (window.apresDepart) apresDepart();
}
Promise.all(['400 18px Literata', '600 18px Literata', 'italic 500 18px Literata', '500 15px Archivo', '900 30px Archivo'].map((f) => document.fonts.load(f).catch(() => []))).then(() => document.fonts.ready).then(depart);   // aucune mesure avant les polices
if (VRAI) setInterval(montre, 5000);   // « essayer.html » suit l'heure de l'ordinateur ; les images et les essais restent à 10 h 30
