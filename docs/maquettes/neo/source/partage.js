/* Les panneaux du bas, et le partage : la même façon de faire pour un texte, un livre et un auteur. */
function panneauBas(corps, a = '') { $$('.bas').forEach((e) => e.remove()); $$('.avis-app').forEach((e) => e.classList.add('dessous'));   // l'avis d'avant reste avec l'écran d'avant
  $('#scene').insertAdjacentHTML('beforeend', `<div class="ombre bas" data-ferme></div><div class="feuille anime bas" role="dialog" aria-modal="true"${a}><div class="tire"></div><div class="dedans">${corps}</div></div>`); const d = $('.feuille.bas .dedans'); if (d.scrollHeight > d.clientHeight + 2) d.dataset.defileY = ''; }
async function fermerBas() { const f = $('.feuille.bas'), o = $('.ombre.bas'); if (!f || f.dataset.fin) return; f.dataset.fin = 1; o.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200, fill: 'forwards' }); await f.animate([{ transform: f.style.transform || 'none' }, { transform: 'translateY(102%)' }], { duration: 220, easing: 'cubic-bezier(.4,0,.8,.4)', fill: 'forwards' }).finished; f.remove(); o.remove(); }
/* tirer le panneau vers le bas le ferme ; un petit geste le laisse revenir */
let tireBas = null, tireFini = 0;
document.addEventListener('pointerdown', (e) => { const f = e.target.closest('.feuille.bas'); if (f && !f.dataset.fin && !e.target.closest('[data-defile-y]')) tireBas = { f, y: e.clientY, x: e.clientX, d: 0, t: performance.now() }; });
document.addEventListener('pointermove', (e) => { if (!tireBas) return; const d = e.clientY - tireBas.y; if (!tireBas.d && (Math.abs(d) < 8 || Math.abs(e.clientX - tireBas.x) > Math.abs(d))) return; tireBas.d = Math.max(.1, d); tireBas.f.style.transform = `translateY(${tireBas.d}px)`; });
for (const g of ['pointerup', 'pointercancel']) document.addEventListener(g, () => { if (!tireBas) return; const { f, d, t } = tireBas; tireBas = null; if (!d) return; tireFini = Date.now(); if (d > 96 || (d > 30 && d / (performance.now() - t) > .5)) return void fermerBas(); f.style.transform = ''; f.animate([{ transform: `translateY(${d}px)` }, { transform: 'none' }], { duration: 220, easing: EASE }); });
const titreBas = (t, s = 46) => `<div class="titreb"><div class="geant" style="font-size:${s}px">${t}</div>${rond('croix', 'data-ferme aria-label="Fermer"')}</div>`;
const choix = (i, t, a, st = '') => `<button ${a} style="${st}">${ic(i, 23)}<b>${t}</b></button>`;

/* ── Partager ── l'image est l'affiche elle-même, au format d'un statut (9 sur 16) ── */
const lienDe = (type, id) => id === 'phrase' ? lienDe('livre', 'mer') : id === 'verset' ? 'https://sozo.example/bible/' + serre(VERSET.ref.split(',')[0].replace(/[ .]/g, '-')) : `https://sozo.example/${{ texte: 't', livre: 'livre', auteur: 'auteur' }[type]}/${id}`;   // une adresse d'exemple : la vraie est celle du site
const motsDe = (type, id) => type === 'livre' ? titreDe(id)[0] + ', de ' + titreDe(id)[1] : type === 'auteur' ? gens(id).nom + ', sur SŌZŌ' : enTexte(texteFil(id));
const enTexte = (p) => { const corps = p.recit ? p.recit.join('\n') : p.vers ? p.vers.join('\n') : p.p ? p.p.join('\n') : p.t, chapeau = p.titre || (p.recit ? p.t : ''), qui = nomFil(p), src = p.livre ? `${titreDe(p.livre)[1]}, ${titreDe(p.livre)[0]}` : p.src ? (p.de === 'sozo' ? p.src : qui + ', ' + p.src) : qui; return chapeau ? `${chapeau}\n\n${corps}\n${src}` : `« ${corps} »\n${src}`; };
const encres = (f) => { const i = document.createElement('i'); i.className = 't-' + f; $('#scene').append(i); const s = getComputedStyle(i), r = Object.fromEntries(['fd', 'tx', 'ti', 'a', 'bl', 'bt', 'l'].map((k) => [k, s.getPropertyValue('--' + k).trim()])); i.remove(); return r; };
const enGeant = (g, s) => Object.assign(g, { font: `900 ${s}px Archivo`, fontStretch: 'extra-condensed', letterSpacing: `${-.016 * s}px`, wordSpacing: `${.07 * s}px` });
const enPetit = (g, s = 11, w = 700) => Object.assign(g, { font: `${w} ${s}px Archivo`, fontStretch: 'normal', letterSpacing: s < 12 ? '.4px' : '0px', wordSpacing: '0px' });
const poserGeant = (g, a, x, y) => { enGeant(g, a.s); const n = a.l.length, pas = n > 1 ? (enEm(a.l) - .87) / (n - 1) : 0; a.l.forEach((t, i) => g.fillText(t.toUpperCase(), x, y + (.769 + i * pas) * a.s)); return y + enEm(a.l) * a.s; };   // les mêmes lignes qu'à l'écran, au même écart
const couvrir = (g, i, x, y, w, h, pos = '50% 50%') => { const k = Math.max(w / i.width, h / i.height), [a, b] = pos.split(' ').map((v) => parseFloat(v) / 100); g.save(); g.beginPath(); g.rect(x, y, w, h); g.clip(); g.drawImage(i, x + (w - i.width * k) * a, y + (h - i.height * k) * (b ?? .5), i.width * k, i.height * k); g.restore(); };
const charger = (src) => new Promise((r, non) => { const i = new Image(); i.onload = () => r(i); i.onerror = non; setTimeout(non, 4000); i.src = src; });
const voile = (g, y, h, l) => { const v = g.createLinearGradient(0, y, 0, y + h); l.forEach(([a, b]) => v.addColorStop(a, `rgba(24,16,16,${b})`)); g.fillStyle = v; g.fillRect(0, y, 360, h); };
async function enImage(type, id, photo = true) {
  const c = Object.assign(document.createElement('canvas'), { width: 1080, height: 1920 }), g = c.getContext('2d'), sceau = (C) => { g.save(); g.translate(16, 23); g.scale(.0198, .0198); Object.assign(g, { font: '900 1000px Archivo', fontStretch: 'extra-condensed', letterSpacing: '0px', wordSpacing: '0px', fillStyle: C.tx }); g.fillText('SOZO', 0, 833); g.fillStyle = C.a; for (const x of [598, 1587]) g.fillRect(x, -14, 296, 88); g.restore(); };
  const aDroite = (t, y) => { g.textAlign = 'right'; g.fillText(t, 344, y); g.textAlign = 'left'; }, fil = (y, col) => { g.save(); g.fillStyle = col; g.globalAlpha = .5; g.fillRect(16, y, 328, .7); g.restore(); }; g.scale(3, 3); g.textBaseline = 'alphabetic';
  /* si le navigateur refuse d'exporter une photo (page ouverte depuis un fichier), la couleur prend sa place */
  const photoSure = async (n, ...a) => { const i = await charger(img(n)); couvrir(g, i, ...a); g.getImageData(0, 0, 1, 1); };
  try {
    if (type === 'livre') { const C = encres('prune'), a = affiche(titreDe(id)[0], 328, 190, 84); g.fillStyle = C.fd; g.fillRect(0, 0, 360, 640); sceau(C); const k = DESSIN[id].match(/images\/([\w-]+)\.webp\);background-position:([^;]+);/); if (photo && k) { await photoSure(k[1], 0, 57, 360, 330, k[2]); } g.fillStyle = C.ti; const y = photo && k ? 407 : 70; poserGeant(g, a, 16, y); g.fillStyle = C.tx; fil(578, C.tx); enGeant(g, 23); g.fillText(titreDe(id)[1].toUpperCase(), 16, 612); return c; }
    if (type === 'auteur') { const G = gens(id), C = encres(G.ton in SOMBRE ? G.ton : 'noir'), D = G.im && photo, a = affiche(G.nom, 328, 230, 112), haut = 566 - enEm(a.l) * a.s; g.fillStyle = C.fd; g.fillRect(0, 0, 360, 640); if (D) { await photoSure(G.im[0], 0, 0, 360, 640, G.im[1]); voile(g, 0, 640, [[0, .64], [.08, .54], [.26, 0], [(haut - 90) / 640, 0], [haut / 640, .52], [1, .92]]); } sceau(C); g.fillStyle = D ? '#FCFAF5' : C.ti; poserGeant(g, a, 16, D ? haut : 70); g.fillStyle = C.tx; fil(578, C.tx); enPetit(g, 13, 600); g.fillText((G.th || []).slice(0, 3).join('  ·  '), 16, 607); return c; }
    const p = texteFil(id), k = compoDe(p), P = p.im && k === 'photo' && photo, f = P ? 'noir' : p.im && k === 'photo' ? 'violet' : p.f, C = encres(f), G = gens(p.de), bas = 578; let tx = C.tx; g.fillStyle = C.fd; g.fillRect(0, 0, 360, 640);
    if (P) { await photoSure(p.im[0], 0, 0, 360, 640, p.im[1]); voile(g, 0, 640, [[0, .72], [.42, .42], [.66, .08], [.86, .72], [1, .92]]); } sceau(C); g.fillStyle = C.tx; enPetit(g); aDroite(p.n.toUpperCase(), 38);
    const bloc = (y) => { g.fillStyle = C.bl; g.fillRect(0, y, 360, 640 - y); g.fillStyle = tx = C.bt; }, ti = P ? '#FCFAF5' : C.ti; let H = 500; g.fillStyle = ti;
    if (p.livre) { const a = affiche(titreDe(p.livre)[0], 300, 100, 48), y = bas - enEm(a.l) * a.s - 50; bloc(y); enPetit(g); g.fillText(etqLivre(p).toUpperCase(), 16, y + 25); poserGeant(g, a, 16, y + 35); H = y - 78; }
    if (k === 'blocs' && !p.livre) { const [u, v] = deuxTemps(p.t), b = affiche(v, 328, 262, 112), h = enEm(b.l) * b.s, y = bas - h - 36; g.fillStyle = ti; poserGeant(g, affiche(u, 328, y - 78, 112), 16, 62); bloc(y); poserGeant(g, b, 16, y + 17); }
    else if (k === 'mot' && !p.livre) { const [r, d] = dernierMot(p.t), s = Math.min(310, 250, 362 / large(d) * 100); g.fillStyle = ti; poserGeant(g, affiche(r, 328, 500 - s * .92, 94), 16, 62); enGeant(g, s); g.fillText(d.toUpperCase(), 16 - .02 * s, bas - 16); }
    else if (k === 'page') { let y = 62; g.fillStyle = ti; if (p.titre) y = poserGeant(g, affiche(p.titre, 328, 150, 76), 16, y) + 20; g.save(); const L = p.vers || corpsTexte(p), s = p.vers ? tailleVers(p.vers, 328, 37) : tailleLit(L, 328, (p.livre ? H + 60 : 566) - y, 33, 12); enLit(s, g, p.vers ? 550 : 500); if (!p.vers) g.fillStyle = C.tx; for (const q of L) { for (const x of p.vers ? [q] : enLignes(q, 326, g)) { g.fillText(x, 16, y + s); y += (p.vers ? 1.3 : 1.36) * s; } if (!p.vers) y += .56 * s; } g.restore(); }
    else { g.fillStyle = ti; poserGeant(g, affiche(p.t, 328, k === 'portrait' && photo ? 270 : p.num ? 330 : Math.min(H, 470), k === 'portrait' ? 98 : 124), 16, 62); if (p.num) { g.save(); g.beginPath(); g.rect(0, 0, 360, bas); g.clip(); g.fillStyle = C.a; enGeant(g, 286); g.textAlign = 'right'; g.fillText(p.num, 366, bas + 6); g.restore(); } }
    if (k === 'portrait' && G.im && photo) { const i = await charger(img(G.im[0])), z = document.createElement('canvas'); z.width = 1080; z.height = 690; const h = z.getContext('2d'); couvrir(h, i, 0, 0, 1080, 690, G.im[1]); const D = h.getImageData(0, 0, 1080, 690), hx = (x) => [1, 3, 5].map((n) => parseInt(x.slice(n, n + 2), 16)), a = hx(p.f === 'lilas' ? '#390B3E' : p.f === 'brun' ? '#271211' : '#181010'), b = hx(p.f === 'lilas' ? '#CDB5EA' : p.f === 'brun' ? '#EBB93F' : '#F3EEE5'); for (let q = 0; q < D.data.length; q += 4) { const v = D.data[q] / 255; for (let m = 0; m < 3; m++) D.data[q + m] = a[m] + (b[m] - a[m]) * v; } h.putImageData(D, 0, 0); g.drawImage(z, 0, bas - 230, 360, 230); }
    g.fillStyle = tx; fil(bas, tx); enGeant(g, 23); const nom_ = p.qui || (p.de === 'sozo' ? p.src || 'SŌZŌ' : G.nom); g.fillText(nom_.toUpperCase(), 16, 612); enPetit(g, 12.5, 550); if (p.ex) aDroite('Exemple', 611); else if (figure(p.de)) { aDroite(G.qui, 603); aDroite(p.src, 619); } else if (p.de === 'sozo' && p.src) aDroite('Louis Segond', 611); return c;
  } catch (e) { if (!photo) throw e; return enImage(type, id, false); }
}
let imagePrete;   // la promesse de l'image ouverte : « Image » l'attend, et n'envoie jamais celle d'avant
async function menuPartager(type, id) {
  const p = type === 'texte' && texteFil(id), mien = p && p.de === 'moi', petit = (t, a) => `<button ${a}>${t}</button>`;
  panneauBas(titreBas('Partager') + `<div class="partage"><div class="apercu"></div><div class="lignes">${[['bulle', 'WhatsApp', 'whatsapp'], ['lien', 'Copier le lien', 'lien'], ['image', 'Image', 'image'], ['export', 'Applications', 'autres']].map(([i, t, k]) => `<button data-envoi="${k}">${ic(i, 23)}<b>${t}</b></button>`).join('')}</div></div>${p ? `<div class="aussi">${petit('Copier le texte', 'data-envoi="texte"')}${id === 'phrase' ? petit('En faire un texte', `data-entexte="mer" data-t="${sain(p.t)}"`) : id === 'verset' ? petit('En faire un texte', `data-enverset data-t="${sain(p.t)}" data-ref="${p.src}"`) : mien ? petit('Modifier', 'data-montexte="modifier"') + petit('Retirer', 'data-montexte="retirer"') : petit('Signaler', 'data-fil="signaler"') + (GENS[p.de]?.rang || p.de === 'mireille' ? petit('Bloquer', 'data-fil="bloquer"') : '')}</div>` : ''}`, ` data-part="${type}:${id}"${p ? ` data-p="${id}"` : ''}`);
  const z = $('.feuille.bas .apercu'), i = await (imagePrete = enImage(type, id)); i.setAttribute('role', 'img'); i.setAttribute('aria-label', 'L’image à partager'); if (z.isConnected) z.append(i);
}
async function envoyer(k) {
  const [type, id] = $('.feuille.bas').dataset.part.split(':'), lien = lienDe(type, id), t = motsDe(type, id); fermerBas(); if (k === 'texte') return copier(t, 'Texte copié.'); if (k === 'lien') return copier(lien, 'Lien copié.');
  if (k === 'whatsapp') return void window.open('https://wa.me/?text=' + encodeURIComponent(t + '\n' + lien), '_blank', 'noopener');
  const i = await imagePrete, b = await new Promise((r) => i.toBlob(r, 'image/png')), f = new File([b], 'sozo.png', { type: 'image/png' });
  if (k === 'autres') { const d = { text: t, url: lien }; if (navigator.canShare && navigator.canShare({ ...d, files: [f] })) d.files = [f]; if (navigator.share) { try { await navigator.share(d); return; } catch (e) { if (e.name === 'AbortError') return; } } return copier(t + '\n' + lien, 'Copié, prêt à envoyer.'); }
  try { await navigator.clipboard.write([new ClipboardItem({ 'image/png': b })]); dire('Image copiée, prête à coller.'); } catch (e) { const a = document.createElement('a'); a.href = URL.createObjectURL(b); a.download = 'sozo.png'; a.click(); dire('Image enregistrée.'); }
}
const MOTIFS = ['Propos blessants', 'Texte copié sans accord', 'Phrase mal attribuée', 'Publicité', 'Autre raison'];
const menuSignaler = (p) => panneauBas(titreBas('Signaler') + `<div class="lignes">${MOTIFS.map((m) => `<button data-motif="${m}"><b>${m}</b>${ic('chevron', 18, 2.2)}</button>`).join('')}</div>`, ` data-p="${p.id}"`);
const lireHistoire = (p) => panneauBas(`<div class="titreb"><div class="geant" style="font-size:38px">${gt(affiche(p.t, dl(262), 130, 40).l)}</div>${rond('croix', 'data-ferme aria-label="Fermer"')}</div><div class="recit lit" data-defile-y>${p.recit.map((x) => `<p>${x}</p>`).join('')}<p class="sig">${p.qui} <span class="exemple">Exemple</span></p></div>`);

/* ── Les touchers du fil, du partage et des panneaux ── vrai quand le geste est fait ici ── */
const boutonSuivre = (k) => `<button class="suivre${suit(k) ? ' on' : ''}" data-suivre="${k}" aria-pressed="${suit(k)}">${suit(k) ? 'Suivi' : 'Suivre'}</button>`;
function suivre(k) { const on = !suit(k); if (on) E.suivis[k] = Date.now(); else delete E.suivis[k]; garder(); return on; }
const TOUCHES = [];
function gesteFil(d) {
  let b; const de = (e) => texteFil(e.closest('[data-p]').dataset.p); if (Date.now() - tireFini < 90) return true;   // on vient de tirer un panneau, pas de toucher un bouton
  if (d('[data-ferme]')) { fermerBas(); return true; } if (d('[data-recul]')) { sortir(); return true; }
  if ((b = d('[data-suivre]'))) { const k = b.dataset.suivre; suivre(k); $$(`[data-suivre="${k}"]`).forEach((x) => { x.outerHTML = x.matches('.bandeau') ? bandeauSuivre(k) : boutonSuivre(k); }); if (ici === 'auteur' && OUV.auteur === k) $('.sousnom').innerHTML = sousNom(k); return true; }
  if ((b = d('[data-qui]'))) { fermerBas(); ouvrirAuteur(b.dataset.qui, b); return true; }
  if ((b = d('[data-voirtexte]'))) { ouvrirAffiches(b.dataset.voirtexte, b); return true; }
  if (d('[data-ecrirefil]')) { ouvrirCourt(); return true; }
  if ((b = d('[data-partager]'))) { menuPartager(...b.dataset.partager.split(':')); return true; }
  if ((b = d('[data-motif]'))) { const p = de(b); E.signales[p.id] = b.dataset.motif; fermerBas(); retirerFil([p.id], 'Merci. Nous allons le relire.', () => { delete E.signales[p.id]; }); return true; }
  if ((b = d('[data-envoi]'))) { envoyer(b.dataset.envoi); return true; }
  if (d('[data-partpensee]')) { menuPartager('texte', 'pensee'); return true; } if (d('[data-pensee]')) { ouvrirPensee(d('.verset')); return true; }
  if (!(b = d('[data-fil]'))) return false; const p = de(b), k = b.dataset.fil, s = { aimer: 'tAime', garder: 'tFav' }[k];
  if (s) { if (E[s][p.id]) delete E[s][p.id]; else E[s][p.id] = Date.now(); garder(); const c = b.closest('[data-p]'); majFil(p.id); c.querySelector(`[data-fil="${k}"]`).classList.add('bat'); if (k === 'garder' && E.tFav[p.id] && !E.vuGarde) { E.vuGarde = 1; garder(); dire('Gardé dans Notes.'); } }
  if (k === 'partager') menuPartager('texte', p.id); if (k === 'signaler') menuSignaler(p); if (k === 'lire') lireHistoire(p);
  if (k === 'bloquer') { fermerBas(); E.bloques[p.de] = true; retirerFil(tousFil().filter((x) => x.de === p.de).map((x) => x.id), 'Compte bloqué.', () => { delete E.bloques[p.de]; }); }
  return true;
}
TOUCHES.push(gesteFil);
