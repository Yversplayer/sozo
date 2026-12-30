/* Le réseau, l'erreur, l'attente : décidés une seule fois, les mêmes partout.
   Sans réseau, on lit, on écrit, on garde et on aime comme d'habitude. Ce qui doit partir attend, et part seul au retour. */
const enLigne = () => navigator.onLine && !H.has('hors');
/* ce que le téléphone a déjà : les livres téléchargés, commencés ou gardés, ce qu'on a écrit, ce qu'on a déjà ouvert */
const lisible = (id) => E.tel[id] === 'oui' || !!E.pos[id] || auteurDe(id) === 'moi';
const connu = (v, id) => !!E.vus[v + ':' + id] || id === 'moi' || (v === 'livre' ? lisible(id) || !!E.biblio[id] || !!E.fav[id] : !!suit(id));
const voir = (v, id) => { if (!E.vus[v + ':' + id]) { E.vus[v + ':' + id] = 1; garder(); } };

/* ── Un seul panneau pour ce qui n'a pas marché ── ce qui manque, réessayer, et ce qu'on a quand même ── */
let refaire = null;
function rate(texte, f, reseau = !enLigne()) { refaire = f; panneauBas(titreBas(reseau ? 'Pas de<br>réseau' : 'Ça n’a pas<br>marché', 64) + `<p class="lit ratep">${texte}</p><button class="bouton v" data-refaire>Réessayer</button><button class="simple" data-surtel>Mes livres téléchargés</button>`); }
const sansReseau = (ok, texte, f) => { if (ok || enLigne()) return false; rate(texte, f); return true; };
TOUCHES.push((d) => {
  if (d('[data-refaire]')) { if (!enLigne()) { dire('Toujours pas de réseau.'); return true; } const f = refaire; refaire = null; fermerBas(); if (f) f(); return true; }
  if (d('[data-surtel]')) { fermerBas(); ouvrirNotes('lectures', 'tel'); return true; }
  return false;
});

/* ── Ce qui attend le réseau ── un texte publié hors ligne reste privé jusqu'au retour, puis part seul ── */
function envoyerAttente() {
  const L = E.textes.filter((x) => x.part); if (!L.length || !enLigne()) return 0;
  let bons = 0; for (const x of L) { const v = relire((x.rev || x).t); delete x.part; if (v) { if (v.doute && x.etat !== 'public') x.lu = 1; continue; } if (x.rev) Object.assign(x, x.rev); delete x.rev; x.etat = 'public'; x.le = Date.now(); bons++; } garder();
  if (ici === 'notes') majNotes(); if (bons < L.length) { const l = L.some((x) => x.lu); dire(l ? 'Bien reçu. Une personne le lit avant de le publier.' : 'Un texte est à corriger avant de paraître.'); return L.length; } dire(L.length > 1 ? `${L.length} textes publiés.` : 'Votre texte est publié.'); return L.length;
}
addEventListener('offline', () => dire('Hors ligne. Ce qui est sur ce téléphone reste ouvert.'));
addEventListener('online', () => { if (!envoyerAttente()) dire('De retour en ligne.'); });

/* ── L'attente ── la forme de la page, en blocs pleins qui respirent. Le titre, les boutons et la barre sont déjà là. Jamais de roue qui tourne ── */
const barre_ = (l, h, st = '') => `<i class="barre" style="width:${l}px;height:${h}px;${st}"></i>`, pile_ = (L, h, e) => L.map((l) => barre_(l, h, `margin-bottom:${e}px`)).join('');
const ATTENTES = {
  inspiration: () => `<div class="def pile"><article class="pub t-lilas vu attente"><div class="hp">${mot(17, 'currentColor', 'var(--a)')}</div><div class="corps">${pile_([316, 262, 328, 198, 296], 66, 14)}</div><div class="pied"><div class="lg qui">${barre_(150, 20)}</div><div class="lg gestes">${GESTES.map(([k, i, t]) => `<button disabled>${ic(i, 21, 1.9)}<span>${t}</span></button>`).join('')}</div></div></article></div>`,
  accueil: () => `<div class="def attente"><header class="une" style="background:var(--brun)">${signature()}<div class="outils">${rond('loupe', '', '', '', 21, 2)}${rond('cloche', '', '', '', 22, 1.8)}</div><span class="salut">${salut()}</span><div style="position:absolute;left:17px;top:300px">${pile_([214, 176, 238], 44, 9)}</div></header><div class="tl"><div class="geant">Recommandés</div></div><div class="rang" style="overflow:hidden">${['lilas', 'tilleul', 'or', 'sable'].map((c) => `<i class="barre plein" style="flex:none;width:118px;height:177px;border-radius:3px 7px 7px 3px;background:var(--${c})"></i>`).join('')}</div></div>`,
  notes: () => ECRANS.notes().replace(/<div id="ntL">[\s\S]*$/, `<div id="ntL" class="attente"><div class="pilen">${['lilas', 'tilleul', 'or'].map((c) => `<article class="carte"><i class="barre plein" style="flex:none;width:62px;height:93px;border-radius:3px 6px 6px 3px;background:var(--${c})"></i><div class="d">${pile_([170, 118], 17, 10)}</div></article>`).join('')}</div></div></div>`),
};
const poserAttente = (v) => { $('#' + v).innerHTML = (ATTENTES[v] || ATTENTES.notes)(); };
