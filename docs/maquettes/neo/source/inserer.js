/* Dans l'éditeur : une image, un lien, un verset. Et les textes à lire avant d'accepter, ouverts sur place. */
let RETENU = null, POSE = null;   // l'endroit du texte où l'on écrivait : le temps d'un panneau, et quand la page se redessine
const reperer = (t, n, o) => { if (n === t) return [o, 0]; let b = n; while (b.parentNode !== t) b = b.parentNode; const r = document.createRange(); r.setStart(b, 0); r.setEnd(n, o); return [[...t.childNodes].indexOf(b), r.toString().length]; };
const situer = (t, [i, l]) => { const b = t.childNodes[i]; if (!b) return [t, t.childNodes.length]; const w = document.createTreeWalker(b, 4); let n, d = null; while ((n = w.nextNode())) { d = n; if (l <= n.length) return [n, l]; l -= n.length; } return d ? [d, d.length] : [b, 0]; };
document.addEventListener('selectionchange', () => { const s = getSelection(), t = $('#edT'); if (!t || !s.rangeCount || !t.isContentEditable) return; const r = s.getRangeAt(0); if (t.contains(r.startContainer) && t.contains(r.endContainer)) POSE = { de: t.dataset.de, a: reperer(t, r.startContainer, r.startOffset), z: reperer(t, r.endContainer, r.endOffset) }; });
function remettrePose() { const t = $('#edT'); if (!t || !t.isContentEditable || !POSE || POSE.de !== t.dataset.de) return; const r = document.createRange(), s = getSelection(); r.setStart(...situer(t, POSE.a)); r.setEnd(...situer(t, POSE.z)); s.removeAllRanges(); s.addRange(r); }
const retenir = () => { const s = getSelection(), t = $('#edT'); if (!s.rangeCount || !t.contains(s.anchorNode)) remettrePose(); RETENU = s.rangeCount && t.contains(s.anchorNode) ? s.getRangeAt(0).cloneRange() : null; };
function reprendreIci() { const t = $('#edT'), s = getSelection(); let r = RETENU; t.focus({ preventScroll: true }); if (!r || !t.contains(r.startContainer)) { r = document.createRange(); r.selectNodeContents(t.lastElementChild || t); r.collapse(false); } s.removeAllRanges(); s.addRange(r); return r; }
const notee = () => $('#edT').dispatchEvent(new Event('input', { bubbles: true }));
/* Annuler, Rétablir : la page se souvient elle-même de ses états, car le navigateur oublie ce qu'il n'a pas tapé. Une frappe suivie compte pour un pas. */
const HIS = {}; let revient = false;
const etatEd = () => { const t = $('#edT').cloneNode(true); t.querySelectorAll('.cur,.fant').forEach((e) => e.remove()); return t.innerHTML; };
const hisIci = () => { const t = $('#edT'); return t && t.isContentEditable ? HIS[t.dataset.de] ||= { L: [{ h: etatEd(), p: null }], i: 0, le: 0 } : null; };
function noterHis(frappe) { const x = hisIci(); if (!x || revient) return; const h = etatEd(), p = POSE && { a: POSE.a, z: POSE.z }; if (h === x.L[x.i].h) return; x.L.length = x.i + 1; if (frappe && x.suite && x.i && Date.now() - x.le < 900) x.L[x.i] = { h, p }; else { x.L.push({ h, p }); x.i++; if (x.L.length > 80) { x.L.shift(); x.i--; } } x.suite = frappe; x.le = Date.now(); voirHis(); }
function voirHis() { const x = hisIci(); if (!x) return; for (const [f, on] of [['undo', x.i > 0], ['redo', x.i < x.L.length - 1]]) { const b = $(`#editeur [data-forme=${f}]`); if (b) { b.style.opacity = on ? 1 : .36; b.setAttribute('aria-disabled', !on); } } }
function revenir(n) { const x = hisIci(), t = $('#edT'); if (!x) return; if (!x.L[x.i + n]) return dire(n < 0 ? 'Rien à annuler.' : 'Rien à rétablir.'); const p = (n < 0 ? x.L[x.i - 1] : x.L[x.i + 1]).p; x.i += n; x.suite = false; revient = true; t.innerHTML = x.L[x.i].h || '<p><br></p>'; notee(); revient = false; if (p) { POSE = { de: t.dataset.de, ...p }; remettrePose(); } voirHis(); }
document.addEventListener('beforeinput', (e) => { if (e.target.id !== 'edT') return; hisIci(); if (/^history/.test(e.inputType)) { e.preventDefault(); revenir(e.inputType === 'historyUndo' ? -1 : 1); } });
document.addEventListener('keydown', (e) => { if (!e.ctrlKey || e.target.id !== 'edT' || !/^[zy]$/i.test(e.key)) return; e.preventDefault(); revenir(/y/i.test(e.key) || e.shiftKey ? 1 : -1); });
document.addEventListener('input', (e) => { if (e.target.id === 'edT') noterHis(/^(insertText|insertCompositionText|deleteContent)/.test(e.inputType || '')); });

/* une image ou un verset se pose après le paragraphe où l'on est, et l'on continue dessous */
function poserBloc(h) {
  const r = reprendreIci(), t = $('#edT'); let b = r.startContainer; while (b && b.parentNode !== t) b = b.parentNode; const neuf = document.createRange().createContextualFragment(h).firstElementChild; if (b) b.after(neuf); else t.append(neuf); if (b && b.matches?.('p') && !b.textContent.trim() && !b.querySelector('img')) b.remove();
  let p = neuf.nextElementSibling; if (!p) { p = document.createElement('p'); p.innerHTML = '<br>'; neuf.after(p); } const s = getSelection(), q = document.createRange(); q.setStart(p, 0); q.collapse(true); s.removeAllRanges(); s.addRange(q); montrerBloc(neuf); notee(); dire({ FIGURE: 'Image posée.', BLOCKQUOTE: 'Verset posé.' }[neuf.nodeName], () => { neuf.remove(); notee(); });
}
/* ce qu'on vient de poser reste sous les yeux, même quand l'image prend sa place un instant après */
async function montrerBloc(e) { const i = $('img', e), z = $('#edS'); if (i) await i.decode().catch(() => {}); if (!e.isConnected) return; const r = e.getBoundingClientRect(), y = z.getBoundingClientRect(); z.scrollTop += r.top - y.top - Math.max(8, (y.height - r.height) / 2); }
async function poserImage(f) { try { const u = await reduire(f, 640); if (ici === 'editeur') poserBloc(`<figure contenteditable="false"><img src="${u}" alt=""></figure>`); } catch (e) { dire('Cette image ne s’ouvre pas.'); } }
let FIGURE_ = null, LIEN_ = null;
const menuImage = (f) => { FIGURE_ = f; formBas('Image', 'image', champB('v', 'Légende', 'text', $('figcaption', f)?.textContent || '', 'maxlength="90" autocomplete="off"') + `<div class="cx" style="margin:4px 0 14px">${[['ip', 'Petite'], ['', 'Moyenne'], ['ig', 'Bord à bord']].map(([k, t]) => `<button type="button" data-tailleim="${k}" aria-pressed="${(f.className.match(/\bi[pg]\b/) || [''])[0] === k}" class="${(f.className.match(/\bi[pg]\b/) || [''])[0] === k ? 'on' : ''}">${t}</button>`).join('')}</div>` + '<button type="button" class="supp" data-oterimage style="margin:0 auto 4px">Retirer l’image</button>', 'Garder'); };
FORMES.image = (v) => { const t = propre(v.v), i = $('img', FIGURE_); $('figcaption', FIGURE_)?.remove(); i.alt = t; if (t) { const c = document.createElement('figcaption'); c.textContent = t; FIGURE_.append(c); } fermerBas(); notee(); };
/* une adresse web, et rien d'autre : « exemple.org » devient https://exemple.org */
const adresse = (x) => { x = x.trim(); if (!x || /\s/.test(x)) return ''; if (!/^[a-z][a-z\d+.-]*:/i.test(x)) x = 'https://' + x; try { const u = new URL(x); return /^https?:$/.test(u.protocol) && /[^.]\.[^.]{2,}$/.test(u.hostname) && !u.username ? u.href : ''; } catch (e) { return ''; } };
const menuLien = (a) => { LIEN_ = a || null; if (!a) retenir(); const mots = a ? a.textContent : RETENU ? RETENU.toString() : ''; formBas('Lien', 'lien', champB('mots', 'Les mots', 'text', mots, 'maxlength="120" autocomplete="off"') + champB('v', 'L’adresse', 'url', a ? a.getAttribute('href') : '', 'autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="exemple.org"') + (a ? '<button type="button" class="supp" data-oterlien style="margin:0 auto 4px">Retirer le lien</button>' : ''), 'Garder'); $('.fbas').elements[mots ? 'v' : 'mots'].focus({ preventScroll: true }); };
FORMES.lien = (v, non) => {
  const u = adresse(v.v), m = propre(v.mots) || u.replace(/^https?:\/\/|\/$/g, ''); if (!u) return non('v', 'Cette adresse ne semble pas valide.'); fermerBas(); if (LIEN_) { LIEN_.setAttribute('href', u); if (LIEN_.textContent !== m) LIEN_.textContent = m; return notee(); }
  const r = reprendreIci(); if (r.toString() && r.toString() === m) document.execCommand('createLink', false, u); else document.execCommand('insertHTML', false, `<a href="${sain(u)}">${sain(m)}</a>\u00A0`); notee();
};
const menuVerset = () => { retenir(); panneauBas(titreBas('Verset') + `<div class="champr"><input id="ivQ" placeholder="Jean 3.16, ou un mot" autocomplete="off" aria-label="Une référence ou un mot"><span class="rond v">${ic('loupe', 21, 2.3)}</span></div><div class="trouvei" id="ivR" data-defile-y></div>`); $('#ivQ').focus({ preventScroll: true }); bibleTexte().catch(() => {}); };
let tI = 0; document.addEventListener('input', (e) => { if (e.target.id !== 'ivQ') return; const q = e.target.value; clearTimeout(tI); tI = setTimeout(async () => { try { const h = refBible(q) || nu(q).length > 2 ? await trouverB(q, 'data-poserverset') : ''; if ($('#ivQ')?.value === q) $('#ivR').innerHTML = h; } catch (x) { dire('Le texte de la Bible ne s’est pas ouvert.'); } }, 160); });
const INSERER = { image: () => { retenir(); $('#edI')?.remove(); $('#editeur').insertAdjacentHTML('beforeend', '<input type="file" id="edI" accept="image/*" hidden>'); $('#edI').click(); }, lien: () => menuLien(), verset: menuVerset };
document.addEventListener('change', (e) => { if (e.target.id === 'edI' && e.target.files[0]) poserImage(e.target.files[0]); });
document.addEventListener('mousedown', (e) => { if (e.target.closest('[data-insere]')) e.preventDefault(); });

/* ── Conditions, confidentialité, charte ── le texte du site, lu sans quitter ce qu'on faisait ── */
const ouvrirLoi = (k, accepter) => { const L = LOIS[k]; panneauBas(titreBas({ cgu: 'Conditions', confidentialite: 'Confidentialité', charte: 'La charte' }[k], k === 'confidentialite' ? 40 : 46) + `<div class="loi" data-defile-y tabindex="0"><p class="projet"><b>${L.avis[0]}</b>${L.date}</p>${L.h}</div>${accepter ? '<button class="bouton v" data-accepter style="height:58px;border-radius:29px;margin-top:14px">J’accepte</button>' : ''}`); };

TOUCHES.push((d, e) => {
  let b; if ((b = d('[data-insere]'))) { INSERER[b.dataset.insere](); return true; }
  if ((b = d('[data-poserverset]'))) { const ref = b.dataset.poserverset; texteRef(refBible(ref)).then((t) => { fermerBas(); poserBloc(`<blockquote>${sain(t)}<br><cite>${ref}</cite></blockquote>`); }); return true; }
  if (d('[data-oterimage]')) { const f = FIGURE_, s = f.nextSibling, p = f.parentNode; f.remove(); fermerBas(); notee(); dire('Image retirée.', () => { p.insertBefore(f, s); notee(); }); return true; }
  if (d('[data-oterlien]')) { LIEN_.replaceWith(...LIEN_.childNodes); fermerBas(); notee(); return true; }
  if ((b = d('#edT figure'))) { menuImage(b); return true; } if ((b = d('#edT a'))) { e.preventDefault(); menuLien(b); return true; } if (d('.apT a')) { e.preventDefault(); return true; }
  if ((b = d('[data-loi]'))) { ouvrirLoi(b.dataset.loi, !!$('.bas [data-accepter]')); return true; }
  if ((b = d('[data-chdoubler]'))) { const o = oeuvre(OE), i = o.ch.findIndex((c) => c.k === b.dataset.chdoubler), c = o.ch[i], k = 'c' + Date.now(), t = propre($('.rch.ed input').value); noterChapitre(); CHED = ''; if (c.m && !texteOe(o, c)) { majCh(); dire('Ce chapitre n’est pas écrit dans la maquette.'); return true; } const ch = o.ch.map((x) => x.k === c.k ? { ...x, t } : x); ch.splice(i + 1, 0, { ...c, k, t: (t || 'Sans titre') + ' (copie)' }); retoucher(OE, { tx: { ...o.tx, [k]: texteOe(o, c) } }); poserCh(ch); dire('La copie est juste après.'); return true; }
  return false;
});
/* le point d'un trait se tire aussi du doigt */
let tireGl = null;
const partGl = (z, x) => { const r = z.getBoundingClientRect(); return Math.min(1, Math.max(0, (x - r.left) / r.width)); };
document.addEventListener('pointerdown', (e) => { const z = e.target.closest('.gl .pi'); if (z) tireGl = { z, x: e.clientX, id: e.pointerId }; });
document.addEventListener('pointermove', (e) => { if (!tireGl || e.pointerId !== tireGl.id || (!tireGl.d && Math.abs(e.clientX - tireGl.x) < 4)) return; tireGl.d = 1; const { z } = tireGl, v = partGl(z, e.clientX); if (z.closest('#apG')) return tirerAp(v); $('b', z).style.width = $('i', z).style.left = v * 100 + '%'; cancelAnimationFrame(tireGl.r); tireGl.r = requestAnimationFrame(() => reglerGl(z.dataset.gl, v)); });
for (const g of ['pointerup', 'pointercancel']) document.addEventListener(g, () => { const t = tireGl; tireGl = null; if (t?.d && t.z.dataset.gl) { cancelAnimationFrame(t.r); reglerGl(t.z.dataset.gl, parseFloat($('i', t.z).style.left) / 100); if ($('#pn.on')) panneau('reglages'); tireFini = Date.now(); } });
const reglerGl = (k, v) => changer(k, k === 'taille' ? Math.round((15 + v * 11) * 2) / 2 : k === 'lum' ? Math.round(v * 100) : Math.round((80 + v * 240) / 10) * 10);
const tirerAp = (v) => { const t = pagesAp(); if (t) tournerAp(Math.round(v * (t - 1))); };
