/* Les derniers écrans : chercher dans ses textes, reprendre un manuscrit, faire un livre de ses textes, choisir le jour de parution, ce qui demande Plume,
   un lien vers ce qui n'existe plus, l'application à mettre à jour, le service arrêté, la connexion expirée. */
LIB.prevue = 'Prévue';
Object.assign(P, { calend: 'M5.200 6.200h13.600a1.200 1.200 0 0 1 1.200 1.200v11a1.200 1.200 0 0 1-1.200 1.200H5.200A1.200 1.200 0 0 1 4 18.400v-11a1.200 1.200 0 0 1 1.200-1.200zM4 10.400h16M8.300 4v3.600M15.700 4v3.600', entrer_: 'M12 4v10.600M7.700 10.500 12 14.800l4.300-4.300M4.500 15.600V18a1.700 1.700 0 0 0 1.700 1.700h11.600a1.700 1.700 0 0 0 1.700-1.700v-2.400' });
const jourDit = (t) => new Date(t).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', ...(Math.abs(t - Date.now()) > 26e9 ? { year: 'numeric' } : {}) }).replace(/^1 /, '1er ');

/* ── Une page entière pour ce qui arrête ── une photo, une phrase géante, un chemin pour repartir ── */
const rienDe = { t: ['Ce texte', 'n’est plus', 'là.'], livre: ['Ce livre', 'n’est plus', 'là.'], auteur: ['Cette page', 'n’est plus', 'là.'] };
const ARRETS = {
  maj: () => ({ f: 'violet', im: ['foi-aube-bras', '50% 50%'], t: ['Nouvelle', 'version.'], d: 'Celle de ce téléphone ne marche plus. Vos textes et vos livres restent sur ce téléphone.', b: '<button class="bouton t" data-magasin>Mettre à jour</button>' }),
  panne: () => ({ f: 'noir', im: ['foi-bougie-nuit', '50% 60%'], t: ['SŌZŌ', 'revient', 'bientôt.'], d: 'Rien n’est perdu. Ce qui est sur ce téléphone reste ouvert.', b: '<button class="bouton v" data-reveil>Réessayer</button><button class="simple" data-surtel>Mes livres téléchargés</button>' }),
  perdu: (k, qui) => ({ f: 'lilas', im: ['trail-fenetre', '50% 74%'], t: rienDe[k] || rienDe.auteur, d: k === 'auteur' ? 'Le lien ne mène plus à personne.' : 'La personne qui l’a écrit l’a retiré.', b: `${qui && GENS[qui] ? `<button class="bouton v" data-qui="${qui}">Voir ${GENS[qui].nom}</button>` : '<button class="bouton v" data-onglet="inspiration">Lire autre chose</button>'}<button class="simple" data-onglet="accueil">Aller à l’Accueil</button>` }),
};
ECRANS.arret = (m = 'maj') => { const [k, ...x] = String(m).split(':'), A = (ARRETS[k] || ARRETS.perdu)(...x); return `<div class="arret"${A.f === 'lilas' ? '' : ' data-clair'} style="background:var(--${A.f});color:${/lilas/.test(A.f) ? 'var(--encre)' : '#FCFAF5'}"><span class="ph" style="${photoDe(A.im)}"></span><div class="geant">${gt(A.t)}</div><p>${A.d}</p><div class="arb">${A.b}</div></div>`; };
/* un lien reçu ouvre la bonne page, ou dit simplement que ce n'est plus là */
function ouvrirLien(u) {
  let p; try { p = new URL(u).pathname.split('/').filter(Boolean).map(decodeURIComponent); } catch (e) { p = []; } const [k, id] = p, perdu = (q) => { activer('accueil'); ouvrirPage('arret', `perdu:${k}${q ? ':' + q : ''}`); };
  if (k === 't') { const x = texteFil(id); return x && visible(x) ? ouvrirPage('affiches', [id]) : perdu(FIL.find((y) => y.id === id)?.de); }
  if (k === 'livre') { const l = AUTRES[id] || id === 'mer'; if (!l || retire(id) && oeuvre(id)) return perdu(); return ouvrirLivre($('#vh'), id); }
  if (k === 'auteur') return GENS[id] && !E.bloques[id] ? ouvrirPage('auteur', id) : perdu(); if (k === 'bible' && id) return ouvrirPage('passage', id.replace(/-(\d+)(?:-(\d+))?$/, (_, a, b) => ' ' + a + (b ? '.' + b : '')).replace(/-/g, ' '));
  return perdu();
}
/* le compte a été fermé ailleurs, ou la connexion a trop vieilli : on revient à la porte, avec une phrase et son adresse déjà écrite */
function connexionExpiree() { entree('connexion'); $('#fCo label').insertAdjacentHTML('beforebegin', '<p class="aide expire mont" role="status">Reconnectez-vous. Tout est gardé sur ce téléphone.</p>'); $('#fCo [name=email]').value = courriel(); voiler(); montrer('entree'); }

/* ── Ce qui demande Plume ── on le dit au moment où on le demande. Aucun prix, aucun lien d'achat : les boutiques l'interdisent ── */
const avecPlume = () => !E.sansPlume; let apresPlume = null;
const PLUMEQ = { prix: ['Mettre un prix se fait avec Plume. Publier gratuitement est libre.', 'Publier gratuitement'], maj: ['Corriger un livre déjà paru se fait avec Plume. Votre correction est gardée ici.', 'D’accord'] };
function panneauPlume(k, f) { apresPlume = f || null; panneauBas(titreBas('Avec Plume', 56) + `<div class="gplume">${plume(230, 'droite')}</div><p class="notep gn">${PLUMEQ[k][0]}</p><button class="bouton v" data-plumeok style="margin-top:18px;height:58px;border-radius:29px">${PLUMEQ[k][1]}</button>`); }

/* ── Avant de paraître ── le serveur lit chaque texte (règles acceptées par le propriétaire). Refusé : on dit quel passage. Un doute : une personne le lit d'abord.
   Ici, quelques règles imitées, pour montrer les deux écrans ; les vraies listes sont dans backend/controle.py. « garde » dans l'adresse force le doute ── */
const CLAIR = [[/(?:\+?\d[\s.-]?){9,}/, 'un numéro de téléphone'], [/[\w.+-]+@[\w-]+\.\w{2,}/, 'une adresse e-mail'], [/(?:https?:\/\/|www\.)(?!sozo\.example)\S+/i, 'un lien vers un autre site']], DOUTE = /\b(?:promo(?:tion)?s?|devenez riche|investissez|gagnez de l['’]argent)\b/i, PEINE = /\b(?:envie de mourir|je veux mourir)\b/i;
const SOUTIEN = 'Si vous traversez un moment très dur, ne le gardez pas pour vous : parlez-en dès aujourd’hui à un proche, à votre pasteur ou à un médecin.';
function relire(t) { if (PEINE.test(t)) return { doute: 1, peine: 1, p: t.match(PEINE)[0] }; for (const [r, d] of CLAIR) { const m = t.match(r); if (m) return { refus: d, p: m[0].trim() }; } if (DOUTE.test(t) || H.has('garde')) return { doute: 1, p: (t.match(DOUTE) || [t.slice(0, 24)])[0] }; return null; }
const panneauCorriger = (v, enligne) => panneauBas(titreBas('À corriger', 56) + `<p class="lit passagev">« ${sain(v.p)} »</p><p class="notep gn">${v.refus ? `Votre texte contient ${v.refus}. Retirez ce passage, puis publiez de nouveau.` : 'L’équipe de SŌZŌ doit d’abord lire ce passage. Changez-le, ou retirez votre texte et publiez-le de nouveau.'}${enligne ? ' Les autres lisent toujours l’ancien.' : ''}</p><button class="bouton v" data-acorriger style="margin-top:18px;height:58px;border-radius:29px">Corriger</button>`);
const panneauRecu = (v) => panneauBas(titreBas('Bien reçu', 56) + `<p class="notep gn">Une personne de SŌZŌ le lit avant de le publier. Une notification vous dira sa réponse.</p>${v.peine ? `<p class="notep gn soutien">${SOUTIEN}</p>` : ''}<button class="bouton v" data-recu style="margin-top:18px;height:58px;border-radius:29px">D’accord</button>`);
/* la réponse arrive dans « Quoi de neuf ? ». La maquette l'imite : « reponse=oui » ou « reponse=non » */
function repondre(oui) { const x = E.textes.find((y) => y.lu); if (!x) return; delete x.lu; x.etat = oui ? 'public' : 'brouillon'; if (oui) x.le = Date.now(); (E.reponses ||= []).unshift({ id: x.id, oui: oui ? 1 : 0, le: Date.now(), m: oui ? '' : 'Trop proche d’une publicité' }); garder(); }

/* ── Choisir le jour de parution ── le livre part seul ce matin-là, à 6 h, avec ce qu'on aura corrigé d'ici là ── */
let QUAND = 0; const matin = (j) => { const d = new Date(); d.setHours(6, 0, 0, 0); d.setDate(d.getDate() + j); return +d; }, isoJ = (t) => { const d = new Date(t); return [d.getFullYear(), d.getMonth() + 1, d.getDate()].map((x) => String(x).padStart(2, '0')).join('-'); };
const choixQuand = () => { const L = [[0, 'Maintenant'], [matin(1), 'Demain'], [matin(7), 'Dans 7 jours']], autre = QUAND && !L.some(([t]) => t === QUAND); return `<p class="etiqp">Parution</p><div class="choixs" id="qdC">${L.map(([t, n]) => `<button data-quand="${t}" class="${t === QUAND ? 'on' : ''}" aria-pressed="${t === QUAND}">${n}</button>`).join('')}<label class="jour${autre ? ' on' : ''}">${ic('calend', 19, 2)}<span>${autre ? jourDit(QUAND) : 'Un autre jour'}</span><input type="date" id="qdJ" min="${isoJ(matin(1))}" value="${QUAND ? isoJ(QUAND) : ''}" aria-label="Choisir le jour"></label></div>`; };
const boutonParaitre = () => QUAND ? `Publier le ${jourDit(QUAND)}` : `Publier maintenant ${ic('fleche', 25, 2.6)}`;
function majQuand() { const c = $('#qdC'); c.previousElementSibling.remove(); c.outerHTML = choixQuand(); $('.bas [data-paru]').innerHTML = boutonParaitre(); }
function programmer(id) { poserEtat(id, { s: 'prevue', pour: QUAND, modif: 0 }); fermerBas(); redessiner(ici); dire(`Il paraîtra le ${jourDit(QUAND)}.`); }
const menuPrevu = (id) => { const o = oeuvre(id); OE = CHAMP = menuDe = id; panneauBas(titreBas('Prévue') + `<div class="achat">${couvOe(o, 96)}<div><b class="geant" style="color:var(--violet)">${gt(affiche(jourDit(o.pour), dl(206), 90, 44).l)}</b><p>À 6 h du matin.</p><p class="pt">Ce que vous corrigez d’ici là paraîtra aussi.</p></div></div><button class="bouton v" data-jour="maintenant" style="margin-top:20px;height:58px;border-radius:29px">Publier maintenant</button><button class="simple" data-jour="autre" style="margin-top:10px">Changer le jour</button><button class="supp" data-jour="non">Ne plus la publier</button>`); };
/* à l'ouverture, et au retour du réseau : ce qui devait paraître est paru */
function echoir() { const L = toutesOe().filter((o) => o.s === 'prevue' && o.pour <= Date.now() && !E.caches.includes(o.id)); if (!L.length || !enLigne()) return 0; for (const o of L) poserEtat(o.id, { s: 'publiee', parue: o.pour, pour: 0, modif: 0, pub: instantane(o) }); dire(L.length > 1 ? `${L.length} livres sont parus.` : `« ${L[0].t} » est paru.`); return L.length; }
addEventListener('online', () => { if (echoir()) redessiner(ici); });

/* ── Chercher dans ce qu'on a écrit ── les titres et les mots, livres et textes ensemble ── */
const plier_ = (t) => { const s = [], de = []; [...t].forEach((c, i) => { for (const x of c.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/œ/g, 'oe').replace(/’/g, "'")) { s.push(x); de.push(i); } }); return { s: s.join(''), de, L: [...t] }; };
function extraitDe(t, q) { const p = plier_(t), i = p.s.indexOf(plier_(q).s); if (i < 0) return ''; const a = p.de[i], z = p.de[i + plier_(q).s.length - 1] + 1, d = Math.max(0, a - 34), avant = p.L.slice(d, a).join(''); return `${d ? '…' + sain(avant.replace(/^\S*\s/, '')) : sain(avant)}<mark>${sain(p.L.slice(a, z).join(''))}</mark>${sain(p.L.length > z + 58 ? p.L.slice(z, z + 58).join('').replace(/\s\S*$/, '') + '…' : p.L.slice(z).join(''))}`; }
const lisse = (h) => { const e = new DOMParser().parseFromString(h.replace(/<\/(p|h3|li|blockquote|cite|figcaption)>|<br>/g, '$& '), 'text/html').body; return e.textContent.replace(/\s+/g, ' ').trim(); };
function trouverMoi(q) {
  q = q.trim(); if (plier_(q).s.length < 2) return ''; const R = [], n = (x) => R.push(x);
  for (const o of OEUVRES()) { const e = extraitDe(o.t, q); if (e) n(`<button class="versb" data-mene="${o.id}"><b>Œuvre</b><span class="lit">${e}</span></button>`); o.ch.forEach((c, i) => { const h = texteOe(o, c), x = extraitDe(titreCh(c), q) || extraitDe(lisse(h), q); if (x) n(`<button class="versb" data-mene="${o.id}/${i}"><b>${sain(o.t)}, chapitre ${i + 1}</b><span class="lit">${x}</span></button>`); }); }
  for (const x of E.textes) { const e = extraitDe(x.t, q); if (e) n(`<button class="versb" data-mene="texte/${x.id}"><b>${x.etat === 'public' ? 'Texte publié' : 'Texte pour moi'}</b><span class="lit">${e}</span></button>`); }
  return R.length ? R.slice(0, 40).join('') : '<p class="geant rienr">Rien trouvé.</p>';
}
function menuChercherMoi() { panneauBas(titreBas('Chercher') + `<div class="champr"><input id="moQ" placeholder="Un titre, un mot" autocomplete="off" aria-label="Chercher dans mes textes"><span class="rond v">${ic('loupe', 21, 2.3)}</span></div><div class="trouvei" id="moR" data-defile-y></div>`); $('#moQ').focus({ preventScroll: true }); }
/* on arrive au bon chapitre, le mot sous les yeux */
async function menerA(x, q) {
  const [id, i] = x.split('/'); fermerBas(); if (id === 'texte') return ouvrirCourt(i); if (i == null) return ouvrirPage('oeuvre', id); const o = oeuvre(id), c = o.ch[+i]; if (c.m && !texteOe(o, c)) return dire('Ce chapitre n’est pas écrit dans la maquette.'); poserEtat(id, { ouvert: +i }); await ouvrirPage('editeur', id);
  const w = document.createTreeWalker($('#edT'), 4), z = $('#edS'); let n; while ((n = w.nextNode())) { const p = plier_(n.data), k = p.s.indexOf(plier_(q).s); if (k < 0) continue; const r = document.createRange(); r.setStart(n, p.de[k]); r.setEnd(n, p.de[k + plier_(q).s.length - 1] + 1); z.scrollTop += r.getBoundingClientRect().top - z.getBoundingClientRect().top - 90; if (window.Highlight) { CSS.highlights.set('mot', new Highlight(r)); setTimeout(() => CSS.highlights.delete('mot'), 2600); } break; }
}

/* ── Remplacer un mot partout dans l'œuvre ── on voit combien avant de toucher, et on peut annuler ── */
const jeterRe = (t) => new RegExp('(?<![\\p{L}\\d])' + t.replace(/[.*+?^${}()|[\]\\]/g, '\\$&').replace(/['’]/g, "['’]") + '(?![\\p{L}\\d])', 'gu');
function remplacerDans(h, q, par) { const D = new DOMParser().parseFromString(h, 'text/html'), w = D.createTreeWalker(D.body, 4), R = jeterRe(q); let n, k = 0; while ((n = w.nextNode())) n.data = n.data.replace(R, (m) => { k++; return par ?? m; }); return [k, D.body.innerHTML]; }
const compterMot = (q) => { const o = oeuvre(OE); return !q.trim() ? 0 : o.ch.reduce((s, c) => s + remplacerDans(texteOe(o, c), q.trim())[0], 0); };
OUTILS.remplacer = () => { noterChapitre(); formBas('Remplacer', 'remplacer', champB('v', 'Le mot', 'text', '', 'maxlength="60" autocomplete="off" autocapitalize="off" id="rmQ"') + champB('par', 'Par', 'text', '', 'maxlength="60" autocomplete="off" autocapitalize="off"') + '<p class="pt" id="rmN" role="status">Dans toute l’œuvre.</p>', 'Remplacer partout'); };
document.addEventListener('input', (e) => { if (e.target.id === 'moQ') { const q = e.target.value; clearTimeout(menuChercherMoi.t); menuChercherMoi.t = setTimeout(() => { if ($('#moR')) $('#moR').innerHTML = trouverMoi(q); }, 120); } if (e.target.id === 'rmQ') { const n = compterMot(e.target.value); $('#rmN').textContent = e.target.value.trim() ? n ? `${n} fois dans l’œuvre.` : 'Il n’y est pas.' : 'Dans toute l’œuvre.'; } });
FORMES.remplacer = (v, non) => {
  const q = v.v.trim(), par = propre(v.par), o = oeuvre(OE); if (!q) return non('v', 'Écrivez le mot à remplacer.'); if (!compterMot(q)) return non('v', 'Ce mot n’y est pas.'); const avant = { tx: o.tx || {}, ch: o.ch }, tx = { ...o.tx }; let k = 0;
  const ch = o.ch.map((c) => { const h = texteOe(o, c), [n, neuf] = remplacerDans(h, q, sain(par).replace(/&amp;/g, '&')); if (!n) return c; k += n; tx[c.k] = neuf; const d = motsDans(brut(neuf)) - motsDans(brut(h)); return { ...c, m: Math.max(0, c.m + d) }; });
  retoucher(OE, { tx, ch }); fermerBas(); const voir_ = () => { const t = $('#edT'); if (t) { const x = oeuvre(OE), c = x.ch[x.ouvert]; t.innerHTML = texteOe(x, c); } }; voir_(); montrerEcran('editeur', 'clair'); dire(`${k} ${k > 1 ? 'mots remplacés' : 'mot remplacé'}.`, () => { retoucher(OE, avant); voir_(); if (ici === 'editeur') montrerEcran('editeur', 'clair'); });
};

/* ── Reprendre un manuscrit ── Word, EPUB ou texte simple. Les titres deviennent des chapitres ── */
async function dezipper(f) {
  const o = new Uint8Array(await f.arrayBuffer()), v = new DataView(o.buffer), F = new Map(); let i = o.length - 22; while (i >= 0 && v.getUint32(i, true) !== 0x06054b50) i--; if (i < 0) throw Error('zip'); let p = v.getUint32(i + 16, true), total = 0;
  for (let n = v.getUint16(i + 10, true); n--;) { const m = v.getUint16(p + 10, true), t = v.getUint32(p + 20, true), g = v.getUint32(p + 24, true), l = v.getUint16(p + 28, true), nom_ = new TextDecoder().decode(o.subarray(p + 46, p + 46 + l)), d = v.getUint32(p + 42, true), s = d + 30 + v.getUint16(d + 26, true) + v.getUint16(d + 28, true); if (/\.(xml|x?html?|opf)$/i.test(nom_) && (total += g) < 4e7) F.set(nom_, m ? new Blob([o.subarray(s, s + t)]).stream().pipeThrough(new DecompressionStream('deflate-raw')) : new Blob([o.subarray(s, s + t)])); p += 46 + l + v.getUint16(p + 30, true) + v.getUint16(p + 32, true); }
  return async (n) => F.has(n) ? new Response(F.get(n)).text() : '';
}
const enXml = (t) => new DOMParser().parseFromString(t, 'application/xml'), tous = (e, n) => [...e.getElementsByTagName('*')].filter((x) => x.localName === n);
const motB = (x) => { let t = sain(x.t).replace(/\n/g, '<br>'); if (x.i) t = `<i>${t}</i>`; if (x.b) t = `<b>${t}</b>`; if (x.u) t = `<u>${t}</u>`; return t; };
/* la page de titre ne devient pas un chapitre : on n'ôte que des lignes qui répètent le titre ou le nom, jamais autre chose */
function sansPageDeTitre({ B, t, qui }) { const r = [t, qui].map(nu).filter(Boolean), dit_ = (b) => nu(b.r.map((x) => x.t).join('')); let i = 0; while (i < B.length && r.includes(dit_(B[i]))) i++; return i && (!B[i] || B[i].k === 'T') ? B.slice(i) : B; }
function chapitresDe(B) {   // une suite de blocs, coupée à chaque grand titre
  const C = []; let c = null, li = 0; const ferme = () => { if (li) c.h += `</${li}>`; li = 0; };
  for (const b of B) { const t = b.r.map(motB).join('').trim(), nu_ = b.r.map((x) => x.t).join('').replace(/\s+/g, ' ').trim(); if (b.k === 'T') { if (c) ferme(); C.push(c = { t: propre(nu_).slice(0, 60), h: '' }); continue; } if (!c) C.push(c = { t: '', h: '' }); if (b.k === 'l') { const k = b.n ? 'ol' : 'ul'; if (li !== k) { ferme(); c.h += `<${k}>`; li = k; } c.h += `<li>${t}</li>`; continue; } ferme(); if (b.k === 's') c.h += '<hr>'; else if (t) c.h += b.k === 'h' ? `<h3>${t}</h3>` : b.k === 'q' || b.k === 'c' ? `<blockquote>${t}</blockquote>` : `<p>${t}</p>`; }
  if (c) ferme(); return C.filter((x, i) => x.h || x.t && i);
}
async function lireWord(lis) {
  const D = enXml(await lis('word/document.xml')), S = new Map(tous(enXml(await lis('word/styles.xml') || '<a/>'), 'style').map((s) => [s.getAttribute('w:styleId'), (tous(s, 'name')[0]?.getAttribute('w:val') || '').toLowerCase()])), B = []; let titre = '';
  for (const p of tous(D, 'p')) { const id = tous(p, 'pStyle')[0]?.getAttribute('w:val') || '', st = (S.get(id) || id).toLowerCase(), r = []; for (const x of tous(p, 'r')) { const pr = tous(x, 'rPr')[0], a = (n) => { const e = pr && tous(pr, n)[0]; return e && !/^(0|false|none)$/.test(e.getAttribute('w:val') || '') ? 1 : 0; }; let t = ''; for (const y of x.children) t += y.localName === 't' ? y.textContent : y.localName === 'br' ? '\n' : y.localName === 'tab' ? ' ' : ''; if (t) r.push({ t, b: a('b'), i: a('i'), u: a('u') }); }
    if (!r.length) continue; if (/^(title|titre)$/.test(st) && !titre) { titre = r.map((x) => x.t).join(''); continue; } const n = +(st.match(/^(?:heading|titre) ?(\d)/) || [])[1]; if (n) r.forEach((x) => { x.b = x.i = 0; }); B.push({ k: n === 1 ? 'T' : n ? 'h' : tous(p, 'numPr').length ? 'l' : /quote|citation/.test(st) ? 'q' : /^\s*\*\s*\*\s*\*\s*$/.test(r.map((x) => x.t).join('')) ? 's' : 'p', r }); }
  const K = enXml(await lis('docProps/core.xml') || '<a/>'); return { t: titre || tous(K, 'title')[0]?.textContent || '', qui: tous(K, 'creator')[0]?.textContent || '', B, im: tous(D, 'drawing').length };
}
async function lireEpub(lis) {
  const opf = tous(enXml(await lis('META-INF/container.xml')), 'rootfile')[0].getAttribute('full-path'), O = enXml(await lis(opf)), base = opf.replace(/[^/]*$/, ''), M = new Map(tous(O, 'item').map((x) => [x.getAttribute('id'), x])), B = []; let im = 0;
  for (const r of tous(O, 'itemref')) { const it = M.get(r.getAttribute('idref')); if (!it || /\bnav\b/.test(it.getAttribute('properties') || '')) continue; const u = new URL(decodeURI(it.getAttribute('href')), 'http://x/' + base).pathname.slice(1), h = await lis(decodeURIComponent(u)); if (!h) continue; const e = new DOMParser().parseFromString(h, 'text/html').body; im += e.querySelectorAll('img').length; e.querySelectorAll('.num,script,style').forEach((x) => x.remove()); const tt = e.querySelector('h1,h2'); if (tt && e.textContent.trim().length > tt.textContent.length + 3) { B.push({ k: 'T', r: [{ t: tt.textContent }] }); tt.remove(); B.push(...blocsDe(e.innerHTML).filter((b) => b.k !== 'i')); } else if (!tt && e.textContent.trim().length > 200) B.push(...blocsDe(e.innerHTML).filter((b) => b.k !== 'i')); }
  return { t: tous(O, 'title')[0]?.textContent || '', qui: tous(O, 'creator')[0]?.textContent || '', B, im };
}
const lireTexte = (t) => ({ t: '', im: 0, B: t.replace(/\r/g, '').split(/\n\s*\n/).map((p) => p.trim()).filter(Boolean).map((p) => /^(#\s+|chapitre\b|chapter\b|mokapo\b)/i.test(p) && p.length < 90 ? { k: 'T', r: [{ t: p.replace(/^#\s+/, '') }] } : { k: /^\*\s*\*\s*\*$/.test(p) ? 's' : 'p', r: [{ t: p }] }) });
function importer() { $('#imF')?.remove(); $('#scene').insertAdjacentHTML('beforeend', '<input type="file" id="imF" accept=".docx,.epub,.txt,.md" hidden>'); $('#imF').click(); }
async function reprendreFichier(f) {
  const x = (f.name.match(/\.(\w+)$/) || [])[1]?.toLowerCase(); fermerBas(); if (!/^(docx|epub|txt|md)$/.test(x || '')) return dire('Choisissez un fichier Word, EPUB ou texte.'); if (f.size > 2e7) return dire('Ce fichier est trop lourd : 20 Mo au plus.');
  try { const r = x === 'docx' ? await lireWord(await dezipper(f)) : x === 'epub' ? await lireEpub(await dezipper(f)) : lireTexte(await f.text()), C = chapitresDe(sansPageDeTitre(r)); if (!C.length) return dire('Aucun texte dans ce fichier.'); if (C.reduce((s, c) => s + c.h.length, 0) > 15e5) return dire('Trop long pour la maquette. L’application le prendra.');
    const id = 'o' + Date.now(), tx = {}, ch = C.map((c, i) => { const k = 'c' + i; tx[k] = c.h; return { k, t: c.t, m: motsDans(brut(c.h)) }; }); E.neuves.unshift({ ...neuveOe(), id, t: propre(r.t || f.name.replace(/\.\w+$/, '').replace(/[-_]+/g, ' ')).slice(0, 60) || 'Sans titre', s: 'encours', ch, tx, le: Date.now() }); garder(); filtre = 'toutes'; montrerEcran('ecrire'); await ouvrirPage('oeuvre', id); dire(`${ch.length} ${ch.length > 1 ? 'chapitres repris' : 'chapitre repris'}.${r.im ? ' Les images sont à reposer.' : ''}`); }
  catch (e) { dire('Ce fichier ne s’ouvre pas.'); }
}
document.addEventListener('change', (e) => { if (e.target.id === 'imF' && e.target.files[0]) reprendreFichier(e.target.files[0]); if (e.target.id === 'qdJ' && e.target.value) { const [a, m, j] = e.target.value.split('-').map(Number), t = +new Date(a, m - 1, j, 6); if (t > Date.now()) QUAND = t; majQuand(); } });

/* ── Un livre avec ses textes ── on touche ses textes dans l'ordre du livre ; chacun devient un chapitre ── */
let CHOIX = []; const titreT = (t) => { const l = t.split(/\n|[.!?…]/)[0].trim(); return l.length <= 38 ? l : l.slice(0, 38).replace(/\s\S*$/, '') + '…'; };
const rangsChoix = () => E.textes.map((x) => { const n = CHOIX.indexOf(x.id) + 1; return `<button data-prendre="${x.id}" aria-pressed="${!!n}" class="${n ? 'on' : ''}"><span class="geant nch">${n || ''}</span><span class="lit">${sain(reduireT(x.t.replace(/\s+/g, ' '), 72))}</span></button>`; }).join('');
function menuAssembler() { CHOIX = []; panneauBas(titreBas('Un livre', 56) + `<p class="notep" style="margin:-6px 0 12px">Touchez vos textes dans l’ordre du livre.</p><div class="lignes assemb" id="asL" data-defile-y>${rangsChoix()}</div><button class="bouton v" data-assembler style="margin-top:14px;height:58px;border-radius:29px" id="asB">Faire le livre</button>`); }
function assembler() { if (!CHOIX.length) return dire('Touchez au moins un texte.'); const id = 'o' + Date.now(), tx = {}, ch = CHOIX.map((i, n) => { const x = E.textes.find((y) => y.id === i), k = 'c' + n, h = x.t.split(/\n+/).filter((l) => l.trim()).map((l) => `<p>${sain(l)}</p>`).join(''); tx[k] = h; return { k, t: propre(titreT(x.t)), m: motsDans(x.t) }; }); fermerBas(); E.neuves.unshift({ ...neuveOe(), id, t: 'Mes textes', g: 'Recueil', s: 'encours', ch, tx, le: Date.now() }); garder(); ouvrirPage('oeuvre', id).then(() => dire('Vos textes restent aussi à leur place.')); }

/* ── Les jours de suite ── rien à perdre, rien à payer : un nombre, quand il y en a un ── */
const noterJour = () => { const j = isoJ(Date.now()); if (E.jours?.at(-1) !== j) E.jours = [...(E.jours || []), j].slice(-400); };
const joursSuite = () => { const J = new Set(E.jours || []); let n = 0, d = new Date(); d.setHours(12); if (!J.has(isoJ(d))) d.setDate(d.getDate() - 1); while (J.has(isoJ(d))) { n++; d.setDate(d.getDate() - 1); } return n; };

/* ── Retirer un livre d'« En cours » ── appui long sur la carte. La place reste gardée ── */
let tCarte = 0; document.addEventListener('pointerdown', (e) => { clearTimeout(tCarte); const c = e.target.closest('#ntL .carte'), l = c && c.querySelector('[data-lire]'); if (!l || partie !== 'lectures' || rayon.lectures !== 'encours') return; tCarte = setTimeout(() => { tenu = 1; menuLecture(l.dataset.lire); }, 520); });
for (const g of ['pointerup', 'pointercancel', 'pointermove']) document.addEventListener(g, (e) => { if (g !== 'pointermove' || Math.hypot(e.movementX, e.movementY) > 3) clearTimeout(tCarte); });
document.addEventListener('scroll', () => clearTimeout(tCarte), true);
const menuLecture = (id) => { const [t, a] = titreDe(id); panneauBas(`<div class="moe">${couv(id, 64)}<div><div class="lit" style="font-size:22px">${t}</div><div class="pt">${a}</div></div>${rond('croix', 'data-ferme aria-label="Fermer"')}</div><div class="lignes">${ligne('fleche', 'Continuer', '', ` data-lire="${id}"`)}${ligne('livre', 'La page du livre', '', ` data-livre="${id}"`)}${ligne('croix', 'Retirer d’En cours', 'Votre place reste gardée', ` data-pluslire="${id}"`)}</div>`); };

/* ── Être prévenu, l'application fermée ── on explique d'abord ; le téléphone pose ensuite sa propre question ── */
const demandeSys = () => E.opt.notif && E.opt.sys === undefined ? '<div class="suggere" id="avSys" style="background:var(--tilleul)"><p class="lit">Vous prévenir même quand SŌZŌ est fermé ?</p><button class="bouton v" data-sys="1">Oui, prévenez-moi</button><button class="simple" data-sys="" style="margin-top:9px;background:transparent">Pas maintenant</button></div>' : '';

TOUCHES.unshift((d) => {
  let b; if ((b = d('[data-prixp],[data-pose="prix"]')) && !avecPlume() && +(b.dataset.prixp ?? b.dataset.v)) { const de = !!$('.bas [data-paru]'), id = CHAMP; panneauPlume('prix', () => { CHAMP = id; poserChamp({ prix: 0 }); if (de) menuParaitre(); else fermerBas(); }); return true; }
  if ((b = d('[data-paraitre]')) && oeuvre(b.dataset.paraitre)?.s === 'prevue') { noterChapitre(); menuPrevu(b.dataset.paraitre); return true; }
  if ((b = d('[data-paru]')) && QUAND) { const id = CHAMP; if (!sansReseau(false, 'Choisir un jour demande Internet. Tout est gardé.', () => paraitre(id))) programmer(id); return true; }
  if ((b = d('[data-lire],[data-livre]')) && b.closest('.bas .lignes')) { const id = b.dataset.lire || b.dataset.livre, s = $('.bas .couv'); fermerBas(); if (b.dataset.livre) ouvrirLivre(s, id); else $(`#ntL [data-lire="${id}"]`)?.click(); return true; }
  return false;
});
TOUCHES.push((d) => {
  let b; if (d('[data-acorriger]')) { fermerBas(); if (ici === 'pose') sortir(); return true; } if (d('[data-recu]')) { fermerBas(); ouvrirNotes('ecrits', 'brouillons'); return true; }
  if (d('[data-magasin]')) { dire('Le magasin d’applications s’ouvrirait ici.'); return true; } if (d('[data-reveil]')) { if (!enLigne()) dire('Toujours pas de réseau.'); else { allerOnglet('accueil'); dire('De retour.'); } return true; }
  if (d('[data-plumeok]')) { const f = apresPlume; apresPlume = null; if (f) f(); else fermerBas(); return true; }
  if ((b = d('[data-quand]'))) { QUAND = +b.dataset.quand; majQuand(); return true; } if (d('.jour')) { try { $('#qdJ').showPicker(); } catch (e) {} return true; }
  if ((b = d('[data-jour]'))) { const id = CHAMP, k = b.dataset.jour; if (k === 'non') { const p = oeuvre(id).pour; poserEtat(id, { s: 'terminee', pour: 0 }); fermerBas(); redessiner(ici); dire('Elle ne paraîtra pas.', () => { poserEtat(id, { s: 'prevue', pour: p }); redessiner(ici); }); return true; } if (k === 'autre') { QUAND = oeuvre(id).pour; menuParaitre(true); return true; } QUAND = 0; poserEtat(id, { pour: 0 }); paru($('.bas .couv')); return true; }
  if (d('[data-cherchermoi]')) { menuChercherMoi(); return true; } if ((b = d('[data-mene]'))) { menerA(b.dataset.mene, $('#moQ').value.trim()); return true; }
  if (d('[data-importer]')) { importer(); return true; } if (d('[data-unlivre]')) { menuAssembler(); return true; } if (d('[data-assembler]')) { assembler(); return true; }
  if ((b = d('[data-prendre]'))) { const i = CHOIX.indexOf(b.dataset.prendre); if (i < 0) CHOIX.push(b.dataset.prendre); else CHOIX.splice(i, 1); const l = $('#asL'), s = l.scrollTop; l.innerHTML = rangsChoix(); l.scrollTop = s; $('#asB').textContent = CHOIX.length ? `Faire le livre (${CHOIX.length})` : 'Faire le livre'; return true; }
  if ((b = d('[data-tailleim]'))) { FIGURE_.classList.remove('ip', 'ig'); if (b.dataset.tailleim) FIGURE_.classList.add(b.dataset.tailleim); $$('[data-tailleim]').forEach((x) => { x.classList.toggle('on', x === b); x.setAttribute('aria-pressed', x === b); }); notee(); return true; }
  if ((b = d('[data-pluslire]'))) { const id = b.dataset.pluslire; E.sorti = { ...E.sorti, [id]: Date.now() }; garder(); fermerBas(); majNotes(); dire('Retiré. Votre place reste gardée.', () => { delete E.sorti[id]; garder(); if (ici === 'notes') majNotes(); }); return true; }
  if ((b = d('[data-sys]'))) { E.opt.sys = !!b.dataset.sys; garder(); $('#avSys').remove(); dire(E.opt.sys ? 'Le téléphone vous demandera son accord ici.' : 'Vous pourrez changer d’avis dans Mon profil.'); return true; }
  return false;
});
