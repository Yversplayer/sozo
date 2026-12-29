// node fabrique.mjs : refait tous les fichiers du logo dans le dossier parent, en une vingtaine de secondes.
import fs from 'node:fs'; import path from 'node:path'; import { fork } from 'node:child_process'; import { fileURLToPath } from 'node:url'; import { rendre, ecrire, svgIcone, svgMarque } from './logo.mjs';
const ici = fileURLToPath(import.meta.url), D = path.join(path.dirname(ici), '..'), va = (f) => { const p = path.join(D, f); fs.mkdirSync(path.dirname(p), { recursive: true }); return p; };
const png = (f, t, o = {}, alpha = true) => ecrire(va(f), t, rendre(t, { interne: t < 100 ? 600 : 1024, ...o }), alpha), DENSITES = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };

const TACHES = {
  montrer() { png('sozo-icone-1024.png', 1024, { coins: .17, interne: 2048 }); },
  boutiques() { png('ios/Icon-App-1024x1024@1x.png', 1024, {}, false); png('android/play-store-512.png', 512); },
  iphone() { for (const [pt, x] of [[20, 1], [20, 2], [20, 3], [29, 1], [29, 2], [29, 3], [40, 1], [40, 2], [40, 3], [60, 2], [60, 3], [76, 1], [76, 2], [83.5, 2]]) png(`ios/Icon-App-${pt}x${pt}@${x}x.png`, pt * x, {}, false); },   // carré plein, sans transparence : l'iPhone arrondit lui-même
  android() {
    for (const [d, x] of Object.entries(DENSITES)) {
      png(`android/res/mipmap-${d}/ic_launcher.png`, 48 * x, { coins: .17 });                                                              // anciens Android
      png(`android/res/drawable-${d}/ic_stat_sozo.png`, 24 * x, { mono: '#FFFFFF', pour: 40, echelle: 1.1 });                                // barre de notification : blanc sur rien
    }
  },
  calques() { for (const [d, x] of Object.entries(DENSITES)) png(`android/res/mipmap-${d}/ic_launcher_foreground.png`, 108 * x, { fond: false, echelle: 2 / 3, pour: 60 * x }); },   // le téléphone affiche les deux tiers du centre
  mono() { for (const [d, x] of Object.entries(DENSITES)) png(`android/res/mipmap-${d}/ic_launcher_monochrome.png`, 108 * x, { mono: '#FFFFFF', echelle: 2 / 3, pour: 160, nervure: 30 }); },
  textes() {
    fs.writeFileSync(va('sozo-icone.svg'), svgIcone()); fs.writeFileSync(va('sozo-marque-violet.svg'), svgMarque('#900F95')); fs.writeFileSync(va('sozo-marque-noir.svg'), svgMarque('#000000')); fs.writeFileSync(va('sozo-marque-blanc.svg'), svgMarque('#FFFFFF'));
    fs.writeFileSync(va('android/res/values/ic_launcher_background.xml'), '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#000000</color>\n</resources>\n');
    fs.writeFileSync(va('android/res/mipmap-anydpi-v26/ic_launcher.xml'), '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n    <background android:drawable="@color/ic_launcher_background" />\n    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n</adaptive-icon>\n');
  },
};
if (process.argv[2]) TACHES[process.argv[2]](); else for (const t of Object.keys(TACHES)) fork(ici, [t]);
