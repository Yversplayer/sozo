// Reprend dans la maquette ce qui doit rester identique : photos, icônes, textes légaux, logo.
// Lancer depuis mobile/ : node outils/preparer.mjs
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';

const racine = path.resolve('..');
const maquette = path.join(racine, 'docs/maquettes/neo/source');
const copier = (de, vers) => fs.copyFileSync(de, vers);

// 1. Les photos de l'accueil et d'Inspiration. Les vignettes prennent la version de 480 de large.
const photos = ['couv-mer', 'foi-bancs-rouges', 'foi-champ-dore', 'foi-fleurs-claires', 'couv-capuche', 'hero-crepuscule', 'tasse-fenetre', 'foi-bougie-nuit', 'foi-soleil-mer', 'foi-croix-lac', 'portrait-boucles', 'portrait-sourire', 'portrait-bureau', 'lectrice-fleurs', 'pere-enfant', 'portrait-couloir', 'couv-fenetre-rouge', 'couv-marais', 'couv-silhouette', 'couv-eventail', 'foi-porte-eglise', 'couv-cafe-nuit', 'lectrice-foret', 'foi-aube-bras', 'trail-notes'];
const grandes = ['trail-ecriture', 'trail-fenetre', 'foi-chapelle', 'lecteur-penombre'];   // celles qu'on voit en grand
for (const n of photos) {
  const petite = path.join(racine, `images/${n}-480.webp`);
  copier(fs.existsSync(petite) ? petite : path.join(racine, `images/${n}.webp`), `assets/images/${n}.webp`);
}
for (const n of grandes) copier(path.join(racine, `images/${n}.webp`), `assets/images/${n}.webp`);
for (const n of ['lecteur-violet', 'portrait-hugo', 'portrait-augustin', 'portrait-foucauld', 'priere-nuit', 'priere-nuit-flou', 'priere-violet', 'priere-violet-flou']) copier(path.join(maquette, `img/${n}.webp`), `assets/images/${n}.webp`);
for (const n of ['ovale', 'vague', 'plume']) copier(path.join(racine, `docs/logo/calques/${n}.png`), `assets/logo/${n}.png`);

// 2. Les icônes : les tracés de la maquette, sans rien redessiner.
const base = fs.readFileSync(path.join(maquette, 'base.js'), 'utf8');
const P = {};
for (const m of base.matchAll(/([a-z0-9_]+):'(M?m?[^']*)'/gi)) if (/^[Mm]\d|^[Mm]\s?-?\d|^m\d/.test(m[2])) P[m[1]] ??= m[2];
Object.assign(P, vm.runInNewContext('({' + fs.readFileSync(path.join(maquette, 'entree.js'), 'utf8').match(/Object\.assign\(P, \{([\s\S]*?)\}\);/)[1] + '})', { P }));
// Les trois points sont des ronds pleins : un tracé, comme les autres.
const points = (l) => l.map(([x, y]) => `M${x - 1.9} ${y}a1.9 1.9 0 1 0 3.8 0 1.9 1.9 0 1 0-3.8 0z`).join('');
P.entrer_ = fs.readFileSync(path.join(maquette, 'finir.js'), 'utf8').match(/entrer_: '([^']+)'/)[1];
P.points = points([[5.3, 12], [12, 12], [18.7, 12]]);
P.pointsv = points([[12, 5.3], [12, 12], [12, 18.7]]);
const voulues = { maison: 0, citation: 0, note: 0, personne: 0, loupe: 0, cloche: 0, coeur: 0, fleche: 0, fleche2: 0, export: 0, retour: 0, coche: 0, croix: 0, courriel: 0, cadenas: 0, oeil: 0, oeilbarre: 0, pouce: 0, bulle: 0, lien: 0, image: 0, chevron: 0, plus: 0, points: 0, pointsv: 0, livre: 0, crayon: 0, copier: 0, archive: 0, corbeille: 0, entrer_: 0, soleil: 0, tel: 0, info: 0, annuler: 0, retablir: 0, chapitres: 0, puces: 0, numeros: 0, gomme: 0, aligner: 0, centrer: 0, droite: 0, justifier: 0, separe: 0, clavier_: 0, poignee: 0, reglages: 0, focus: 0, cible: 0, stats: 0 };
for (const k in voulues) if (!P[k]) throw new Error('Icône introuvable : ' + k);
fs.writeFileSync('lib/noyau/style/icones_donnees.dart', `// Écrit par outils/preparer.mjs : les tracés de la maquette. Ne pas modifier à la main.\nconst icones = <String, String>{\n${Object.keys(voulues).map((k) => `  '${k}':\n      '${P[k]}',`).join('\n')}\n};\n`);

// 3. Les conditions et la confidentialité : les projets du site, mot pour mot.
const LOIS = vm.runInNewContext(fs.readFileSync(path.join(maquette, 'lois.js'), 'utf8').replace('const LOIS', 'var LOIS') + ';LOIS');
const net = (t) => t.replace(/&nbsp;/g, '\u00A0').replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&#39;|&rsquo;/g, '’');
const morceaux = (h) => {   // [texte, genre] : '' ordinaire, 'm' à compléter, 'b' en gras
  const l = []; let genre = '';
  for (const x of h.split(/(<[^>]+>)/)) {
    if (/^<mark/.test(x)) genre = 'm'; else if (/^<(strong|b)>/.test(x)) genre = 'b'; else if (/^<\/(mark|strong|b)>/.test(x)) genre = '';
    else if (!x.startsWith('<') && x) l.push([net(x), genre]);
  }
  return l;
};
const lois = {};
for (const k of ['cgu', 'confidentialite']) {
  const L = LOIS[k], blocs = [];
  for (const m of L.h.matchAll(/<(h2|h3|p|li)[^>]*>([\s\S]*?)<\/\1>/g)) blocs.push([m[1], morceaux(m[2])]);
  const lus = blocs.flatMap((b) => b[1].map((x) => x[0])).join('').replace(/\s/g, ''), attendus = net(L.h.replace(/<[^>]+>/g, '')).replace(/\s/g, '');
  if (lus !== attendus) throw new Error(`Texte légal incomplet : ${k}, ${lus.length} signes sur ${attendus.length}`);
  lois[k] = { titre: k === 'cgu' ? 'Conditions' : 'Confidentialité', date: L.date, avis: net(L.avis[0]), blocs };
}
fs.writeFileSync('assets/textes/lois.json', JSON.stringify(lois));
console.log(`${photos.length + grandes.length + 8} images, ${Object.keys(voulues).length} icônes, ${Object.keys(lois).length} textes`);
