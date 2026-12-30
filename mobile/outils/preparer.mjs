// Reprend dans la maquette ce qui doit rester identique : photos, icônes, textes légaux, logo.
// Lancer depuis mobile/ : node outils/preparer.mjs
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';

const racine = path.resolve('..');
const maquette = path.join(racine, 'docs/maquettes/neo/source');
const copier = (de, vers) => fs.copyFileSync(de, vers);

// 1. Les photos de l'accueil. Les vignettes prennent la version de 480 de large.
const photos = ['couv-mer', 'foi-bancs-rouges', 'foi-champ-dore', 'foi-fleurs-claires', 'couv-capuche', 'hero-crepuscule', 'tasse-fenetre', 'foi-bougie-nuit', 'foi-soleil-mer', 'foi-croix-lac', 'portrait-boucles', 'portrait-sourire', 'portrait-bureau', 'lectrice-fleurs', 'pere-enfant', 'portrait-couloir', 'trail-fenetre', 'trail-ecriture'];
for (const n of photos) {
  const petite = path.join(racine, `images/${n}-480.webp`);
  copier(fs.existsSync(petite) ? petite : path.join(racine, `images/${n}.webp`), `assets/images/${n}.webp`);
}
for (const n of ['lecteur-violet', 'portrait-hugo', 'priere-nuit', 'priere-nuit-flou', 'priere-violet', 'priere-violet-flou']) copier(path.join(maquette, `img/${n}.webp`), `assets/images/${n}.webp`);
for (const n of ['ovale', 'vague', 'plume']) copier(path.join(racine, `docs/logo/calques/${n}.png`), `assets/logo/${n}.png`);

// 2. Les icônes : les tracés de la maquette, sans rien redessiner.
const base = fs.readFileSync(path.join(maquette, 'base.js'), 'utf8');
const P = {};
for (const m of base.matchAll(/([a-z0-9_]+):'(M?m?[^']*)'/gi)) if (/^[Mm]\d|^[Mm]\s?-?\d|^m\d/.test(m[2])) P[m[1]] ??= m[2];
Object.assign(P, vm.runInNewContext('({' + fs.readFileSync(path.join(maquette, 'entree.js'), 'utf8').match(/Object\.assign\(P, \{([\s\S]*?)\}\);/)[1] + '})', { P }));
const voulues = { maison: 0, citation: 0, note: 0, personne: 0, loupe: 0, cloche: 0, coeur: 0, fleche: 0, fleche2: 0, export: 0, retour: 0, coche: 0, croix: 0, courriel: 0, cadenas: 0, oeil: 0, oeilbarre: 0 };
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
console.log(`${photos.length + 6} images, ${Object.keys(voulues).length} icônes, ${Object.keys(lois).length} textes`);
