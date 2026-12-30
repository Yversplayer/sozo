// L'application Flutter, menu par menu : ce que le serveur doit lui répondre.
// (L'application n'est pas encore reliée au serveur : ce sont les routes qu'elle appellera.)
//   k6 run -e MODE=fumee application.js                      une personne, toutes les fonctions
//   k6 run -e MODE=charge -e PALIER=50 -e DUREE=60s application.js
import { check } from 'k6';
import exec from 'k6/execution';
import http from 'k6/http';
import { BASE, ENV, connecter, envoyer, fuites, get, hasard, pause } from './commun.js';

const FUMEE = (__ENV.MODE || 'fumee') === 'fumee', PALIER = +(__ENV.PALIER || 50);
const MENUS = ['entree', 'accueil', 'inspiration', 'lecture', 'notes', 'plume', 'recherche', 'profil'];
const seuils = { checks: [FUMEE ? 'rate==1.00' : 'rate>0.99'], erreurs_500: ['count==0'], fuites_contenu_protege: ['count==0'], refus_limitation_429: ['count>=0'] };
MENUS.forEach((m) => { seuils[`http_req_duration{menu:${m}}`] = ['p(95)<60000']; });     // larges : pour les lire dans le résumé
export const options = {
  scenarios: { personnes: FUMEE ? { executor: 'per-vu-iterations', vus: 1, iterations: 1, exec: 'fumee' }
    : { executor: 'constant-vus', vus: PALIER, duration: __ENV.DUREE || '60s', gracefulStop: '15s', exec: 'charge' } },
  thresholds: seuils, noCookiesReset: true, summaryTrendStats: ['avg', 'med', 'p(90)', 'p(95)', 'p(99)', 'max'],
};
const JOUR = 'Une phrase du matin, écrite pour cet essai.', MOTS = ['paix', 'père', 'matin', 'grâce'];
const menu = (m) => { exec.vu.tags.menu = m; };
const dit = (r, quoi, ...bons) => check(r, { [quoi]: (x) => (bons.length ? bons : [200]).includes(x.status) }) || (FUMEE && console.error(`${quoi} : ${r.status} ${String(r.body).slice(0, 200)}`), false);
const libres = ENV.livres.filter((l) => l.gratuites.length >= 3);

function accueil() {
  menu('accueil');
  const c = get('/api/catalogue', 'accueil : livres');
  check(c, { 'Accueil : les livres sont là': (r) => r.status === 200 && r.json('books').length > 10 });
  dit(get('/api/bible/jour', 'accueil : pensée du jour'), 'Accueil : la pensée du jour');
  dit(get('/api/ecrits', 'accueil : derniers textes'), 'Accueil : les derniers textes');
  dit(get('/api/notifications?compte=1', 'accueil : cloche'), 'Accueil : la cloche');
}
function inspiration() {
  menu('inspiration');
  const a = get('/api/ecrits', 'fil'); if (!dit(a, 'Inspiration : le fil')) return;
  const suite = a.json('suite');
  if (suite) check(get(`/api/ecrits?avant=${suite}`, 'fil : la suite'), { 'Inspiration : la suite du fil, sans doublon': (r) => r.status === 200 && !r.json('ecrits').some((e) => e.id >= suite) });
  const e = hasard(a.json('ecrits'));
  pause(FUMEE ? 0 : 2, FUMEE ? 0 : 5);
  dit(get(`/api/ecrits/${e.id}`, 'ouvrir un texte'), 'Inspiration : ouvrir un texte');
  if (FUMEE || Math.random() < 0.4) {
    dit(envoyer('POST', `/api/ecrits/${e.id}/jaime`, {}, 'j’aime'), 'Inspiration : j’aime', 200, 201);
    dit(envoyer('POST', `/api/ecrits/${e.id}/garde`, {}, 'garder un texte'), 'Inspiration : garder', 200, 201);
  }
  if (FUMEE || Math.random() < 0.1) dit(envoyer('POST', `/api/ecrits/${e.id}/commentaires`, { texte: 'Merci pour ce texte.' }, 'commenter'), 'Inspiration : commenter', 201);
}
function lecture(moi, auteur) {
  menu('lecture');
  const achete = moi && moi.achete && ENV.livres.find((l) => l.slug === moi.achete), livre = (achete && Math.random() < 0.5) ? achete : hasard(libres);
  const pages = livre === achete ? achete.payantes : livre.gratuites;
  dit(get(`/api/livres/${livre.slug}/avis`, 'avis d’un livre'), 'Lecture : la page du livre');
  for (let i = 0; i < 3; i++) {
    const n = pages[i % pages.length], r = get(`/api/livres/${livre.slug}/pages/${n}`, 'lire une page');
    check(r, { 'Lecture : la page s’ouvre avec son texte': (x) => x.status === 200 && x.json('contenu').length > 50 });
    dit(envoyer('PUT', '/api/moi/progression', { livre: livre.slug, n }, 'retenir la page'), 'Lecture : la page est retenue');
    pause(FUMEE ? 0 : 3, FUMEE ? 0 : 6);
  }
  const ferme = hasard(ENV.livres.filter((l) => l.payantes.length && l.slug !== (moi && moi.achete) && !(auteur && auteur.livres.includes(l.slug))));
  const r = get(`/api/livres/${ferme.slug}/pages/${ferme.payantes[0]}`, 'page payante');
  check(r, { 'Lecture : une page payante reste fermée, sans son texte': (x) => x.status === 402 && !x.json('contenu') });
  // code 0 : une demande coupée à la fin de l'essai, pas une fuite
  if (r.status && (r.status !== 402 || r.json('contenu'))) { fuites.add(1); console.error(`FUITE ? ${(moi || auteur || {}).email} achat=${moi && moi.achete} livre=${ferme.slug} page=${ferme.payantes[0]} ${r.status}`); }
  return { livre, n: pages[0] };
}
function notes(lu) {
  menu('notes');
  dit(get('/api/versets', 'versets gardés'), 'Notes : les versets'); dit(get('/api/epingles', 'passages gardés'), 'Notes : les passages');
  dit(get('/api/signets', 'marque-pages'), 'Notes : les marque-pages'); dit(get('/api/ecrits/gardes', 'textes gardés'), 'Notes : les textes gardés');
  if (!FUMEE && Math.random() > 0.3) return;
  const v = envoyer('POST', '/api/versets', { b: 19, c: 23, v1: 1 }, 'garder un verset');
  dit(v, 'Notes : garder un verset', 201);
  const s = envoyer('POST', '/api/signets', { livre: lu.livre.slug, n: lu.n }, 'poser un marque-page');
  dit(s, 'Notes : poser un marque-page', 201);
  const texte = get(`/api/livres/${lu.livre.slug}/pages/${lu.n}`, 'lire une page').json('contenu').replace(/[\u200b-\u200f\u2060-\u2064\ufeff]/g, '');
  const p = envoyer('POST', '/api/epingles', { livre: lu.livre.slug, n: lu.n, extrait: texte.slice(0, 40).trim(), note: 'à relire' }, 'garder un passage');
  dit(p, 'Notes : garder un passage', 200, 201);
  if (FUMEE) {
    dit(envoyer('DELETE', `/api/versets/${v.json('id')}`, {}, 'retirer un verset'), 'Notes : retirer un verset');
    dit(envoyer('DELETE', `/api/signets/${s.json('id')}`, {}, 'retirer un marque-page'), 'Notes : retirer un marque-page');
  }
}
function plumeTextes() {
  menu('plume');
  const c = envoyer('POST', '/api/ecrits', { nature: 'pensee', titre: 'Essai', texte: JOUR }, 'nouveau brouillon');
  if (!dit(c, 'Plume : un brouillon', 201)) return;
  const id = c.json('ecrit.id');
  dit(envoyer('PATCH', `/api/ecrits/${id}`, { texte: `${JOUR} Corrigée.` }, 'enregistrer un texte'), 'Plume : enregistrer');
  dit(envoyer('POST', `/api/ecrits/${id}/publier`, {}, 'publier un texte'), 'Plume : publier un texte');
  dit(get('/api/mes-ecrits', 'mes textes'), 'Plume : mes textes');
  return id;
}
function plumeOeuvres(auteur) {
  menu('plume');
  const slug = hasard(auteur.livres), n = 37 + Math.floor(Math.random() * 4);
  dit(get('/api/studio', 'mes œuvres'), 'Plume : mes œuvres'); dit(get(`/api/studio/livres/${slug}`, 'une œuvre'), 'Plume : une œuvre');
  const p = get(`/api/studio/livres/${slug}/pages/${n}`, 'ouvrir un chapitre');
  if (dit(p, 'Plume : ouvrir un chapitre')) dit(envoyer('PUT', `/api/studio/livres/${slug}/pages/${n}`, { contenu: `${p.json('contenu').slice(0, 1500)}\nAjout ${Date.now()}`, version_attendue: p.json('version') }, 'enregistrer un chapitre'), 'Plume : enregistrer un chapitre', 200, 409);
}
function recherche() {
  menu('recherche');
  const q = encodeURIComponent(hasard(MOTS));
  dit(get(`/api/ecrits?q=${q}`, 'chercher un texte'), 'Recherche : les textes'); dit(get('/api/profils?q=Auteur', 'chercher un auteur'), 'Recherche : les auteurs');
  dit(get(`/api/bible/recherche?q=${q}`, 'chercher dans la Bible'), 'Recherche : la Bible');
  if (FUMEE || Math.random() < 0.3) dit(get(`/api/livres/${hasard(libres).slug}/recherche?q=pluie`, 'chercher dans un livre'), 'Recherche : dans un livre');
}
function profil(auteur) {
  menu('profil');
  dit(get('/api/moi', 'qui suis-je'), 'Profil : mon compte'); dit(get('/api/abonnements', 'personnes suivies'), 'Profil : les personnes suivies');
  dit(get('/api/notifications', 'notifications'), 'Profil : les notifications'); dit(get('/api/notifications/preferences', 'réglage des notifications'), 'Profil : le réglage des notifications');
  const auteurs = get('/api/profils?q=Auteur', 'chercher un auteur').json('auteurs').filter((x) => !auteur || x.nom !== `Auteur de charge ${auteur.email.match(/\d+/)[0]}`);   // on ne se suit pas soi-même
  if (auteurs.length) {
    const u = String(hasard(auteurs).id).slice(1);
    dit(get(`/api/profils/${u}`, 'page d’un auteur'), 'Profil : la page d’un auteur');
    if (FUMEE || Math.random() < 0.2) dit(envoyer('POST', `/api/profils/${u}/abonnement`, {}, 'suivre un auteur'), 'Profil : suivre', 200, 201);
  }
}
const charte = () => dit(envoyer('POST', '/api/moi/charte', { version: __ENV.CHARTE || '2026-10-21' }, 'accepter la charte'), 'Entrée : accepter la charte');

let pret = false;
export function charge() {
  const auteur = __VU % 10 === 0 ? ENV.auteurs[(__VU / 10) % ENV.auteurs.length] : null, moi = auteur || ENV.lecteurs[(__VU + +(__ENV.DECALAGE || 0)) % ENV.lecteurs.length];
  if (!pret) { pause(0, 12); menu('entree'); if (!connecter(moi.email)) { pause(2, 4); return; } charte(); pret = true; }
  const p = () => pause(1, 4);
  accueil(); p(); inspiration(); p(); const lu = lecture(auteur ? null : moi, auteur); p(); notes(lu); p();
  if (auteur) { plumeOeuvres(auteur); p(); } else if (Math.random() < 0.3) { plumeTextes(); p(); }
  recherche(); p(); profil(auteur); p();
}

export function fumee() {
  menu('entree');
  const email = `nouveau${Date.now()}@charge.test`, mdp = ENV.mdp;
  const i = envoyer('POST', '/api/comptes', { nom: 'Personne Neuve', email, mot_de_passe: mdp, cgu: true }, 'créer un compte');
  dit(i, 'Entrée : créer un compte', 201);
  check(get('/api/moi', 'qui suis-je'), { 'Entrée : le compte est ouvert': (r) => r.status === 200 && /Personne Neuve/.test(r.body) });
  check(envoyer('POST', '/api/ecrits', { nature: 'pensee', texte: JOUR, publier: true }, 'publier sans charte'), { 'Entrée : pas de publication sans la charte': (r) => r.status >= 400 && r.status < 500 });
  charte();
  dit(envoyer('DELETE', '/api/sessions/courante', {}, 'se déconnecter'), 'Entrée : se déconnecter');
  dit(get('/api/moi', 'après la déconnexion'), 'Entrée : après la déconnexion, le compte est fermé', 401);
  dit(envoyer('POST', '/api/sessions', { email, mot_de_passe: 'pas-le-bon-mot' }, 'mauvais mot de passe'), 'Entrée : un mauvais mot de passe est refusé', 401, 400, 403);
  connecter(email);

  // Plume : la première œuvre, écrite, enregistrée puis publiée
  menu('plume');
  const l = envoyer('POST', '/api/studio/livres', { titre: 'Mon premier livre', categorie: 'Foi', mode: 'progressive', acces: 'free' }, 'nouvelle œuvre');
  dit(l, 'Plume : nouvelle œuvre', 201);
  const slug = l.json('livre.id'), s = `/api/studio/livres/${slug}`;
  dit(envoyer('POST', `${s}/pages`, { contenu: 'Le premier chapitre commence ici, au bord du fleuve.' }, 'nouveau chapitre'), 'Plume : nouveau chapitre', 201);
  dit(envoyer('PUT', `${s}/pages/1`, { contenu: 'Le premier chapitre commence ici, au bord du grand fleuve.', version_attendue: 1 }, 'enregistrer un chapitre'), 'Plume : enregistrer un chapitre');
  dit(envoyer('PUT', `${s}/pages/1`, { contenu: 'Écrit ailleurs.', version_attendue: 1 }, 'conflit'), 'Plume : deux appareils, le second est prévenu', 409);
  dit(envoyer('POST', `${s}/pages/1/versions/1/restaurer`, {}, 'reprendre une version'), 'Plume : reprendre une ancienne version');
  dit(get(`/api/studio/livres/${ENV.auteurs[0].livres[0]}`, 'œuvre d’autrui'), 'Plume : l’œuvre d’un autre reste fermée', 404);
  const ecrit = plumeTextes();
  dit(envoyer('POST', `${s}/pages/lot`, { pages: [1], action: 'publier' }, 'publier une œuvre'), 'Plume : publier une œuvre');
  if (__ENV.CONTROLE) {        // le contrôle automatique des messages (serveur à partir de la version 18)
    check(envoyer('POST', '/api/ecrits', { nature: 'pensee', texte: 'Appelez-moi au 081 234 56 78', publier: true }, 'texte refusé'), { 'Plume : un numéro de téléphone est refusé, avec la raison': (r) => r.status === 400 && r.json('code') === 'controle' });
    check(envoyer('POST', `/api/ecrits/${ecrit}/commentaires`, { texte: 'Tu es un menteur' }, 'message gardé'), { 'Inspiration : un message douteux est gardé': (r) => r.status === 409 && r.json('code') === 'attente' });
  }
  accueil(); inspiration();

  const lecteur = ENV.lecteurs.find((x) => x.achete);
  menu('entree'); connecter(lecteur.email); charte();
  menu('lecture');
  dit(get(`/api/livres/${slug}/pages/1`, 'lire une page'), 'Lecture : l’œuvre publiée se lit chez les autres');
  dit(envoyer('PUT', `/api/livres/${slug}/avis`, { note: 5, texte: 'Un beau début.' }, 'donner son avis'), 'Lecture : donner son avis');
  dit(envoyer('POST', `/api/livres/${slug}/pages/1/commentaires`, { texte: 'Merci.' }, 'petit mot'), 'Lecture : laisser un petit mot', 201);
  dit(envoyer('POST', `/api/suivis/${slug}`, {}, 'suivre un livre'), 'Lecture : suivre un livre', 200, 201);
  const achete = ENV.livres.find((x) => x.slug === lecteur.achete);
  check(get(`/api/livres/${achete.slug}/pages/${achete.payantes[0]}`, 'page achetée'), { 'Lecture : la page achetée s’ouvre': (r) => r.status === 200 && r.json('contenu').length > 50 });
  notes(lecture(lecteur)); recherche(); profil();
  menu('profil');
  dit(get('/api/moi/donnees', 'emporter ses données'), 'Profil : emporter ses données');
  dit(envoyer('PATCH', '/api/compte', { nom: 'Lecteur Renommé' }, 'changer son nom'), 'Profil : changer son nom');
  dit(envoyer('POST', '/api/moi/sessions/autres', {}, 'fermer les autres appareils'), 'Profil : fermer les autres appareils');
  connecter(email);
  check(get('/api/notifications', 'notifications'), { 'Profil : l’auteur est prévenu de l’avis et du mot': (r) => r.status === 200 && /avis/i.test(JSON.stringify(r.json())) && /laissé un mot/.test(JSON.stringify(r.json())) });
  dit(http.post(`${BASE}/api/ecrits`, JSON.stringify({ nature: 'pensee', texte: 'x' }), { headers: { 'Content-Type': 'application/json' } }), 'Entrée : un envoi sans jeton est refusé', 400, 401, 403);
}
