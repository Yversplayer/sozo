/* Connexion, Inscription, Bienvenue. Une vague sépare deux mondes ; la croix est la porte de l'accueil.
   Champs, limites et messages : ceux du site (app/connexion.js). */
Object.assign(P, { courriel: 'M4 6.300h16a1.200 1.200 0 0 1 1.200 1.200v9a1.200 1.200 0 0 1-1.200 1.200H4a1.200 1.200 0 0 1-1.200-1.200v-9A1.200 1.200 0 0 1 4 6.300ZM3.300 7.300l8.700 6 8.700-6', cadenas: 'M6.500 10.800h11a1.200 1.200 0 0 1 1.200 1.200v6.500a1.200 1.200 0 0 1-1.200 1.200h-11a1.200 1.200 0 0 1-1.200-1.200V12a1.200 1.200 0 0 1 1.200-1.200ZM8.500 10.800V8a3.500 3.500 0 0 1 7 0v2.800', oeilbarre: P.oeil + 'M4.800 4.800l14.400 14.400' });
const MONDES = { nuit: { cx: 180, cy: 157, e: 8, bras: 70, haut: 96, bas: 300 }, violet: { cx: 214, cy: 114, e: 14, bras: 104, haut: 54, bas: 355 } };   // la croix de chaque image, en points d'écran
const champ = (i, nom, type, texte, auto, plus = '') => `<label class="ch mont">${ic(i, 21, 1.8)}<input name="${nom}" type="${type}" placeholder=" " autocomplete="${auto}" autocapitalize="off" spellcheck="false"><span data-texte="${texte}">${texte}</span>${type === 'password' ? `<button type="button" class="oe" data-oeil aria-label="Afficher le mot de passe">${ic('oeil', 21, 1.8)}</button>` : ''}${plus}</label>`;
const suiteB = (t) => `<button class="suite mont"><span>${t}</span>${ic('fleche', 23, 2.6)}</button>`;
const VERRE = {
  connexion: () => `<h1 class="geant tt mont">Bon<span class="cap">${plume(88, 'droite')}</span><br>retour</h1>${champ('courriel', 'email', 'email', 'Adresse e-mail', 'email')}${champ('cadenas', 'mdp', 'password', 'Mot de passe', 'current-password')}<button type="button" class="oubli mont" data-verre="oubli">Mot de passe oublié ?</button>${suiteB('Se connecter')}`,
  oubli: () => `<h1 class="geant tt mont on" style="font-size:47px">${gt(['Mot de passe', 'oublié'])}</h1><p class="aide mont on">Un code à 6 chiffres arrive par e-mail.</p>${champ('courriel', 'email', 'email', 'Adresse e-mail', 'email')}<div style="height:12px"></div>${suiteB('Recevoir le code')}<button type="button" class="seul" data-verre="connexion">Annuler</button>`,
  code: () => `<h1 class="geant tt mont on" style="font-size:47px">Votre code</h1><div class="code">${[1, 2, 3, 4, 5, 6].map((n) => `<input name="c${n}" inputmode="numeric" maxlength="1" aria-label="Chiffre ${n}"${n === 1 ? ' autocomplete="one-time-code"' : ''}>`).join('')}</div>${champ('cadenas', 'mdp', 'password', 'Nouveau mot de passe', 'new-password')}<div style="height:12px"></div>${suiteB('Changer')}<button type="button" class="seul" data-verre="connexion">Annuler</button>`,
  inscription: () => `<h1 class="geant tt mont">Première<br>fois<span class="cap">${plume(88, 'droite')}</span></h1>${champ('personne', 'nom', 'text', 'Nom ou pseudonyme', 'name')}${champ('courriel', 'email', 'email', 'Adresse e-mail', 'email')}${champ('cadenas', 'mdp', 'password', 'Mot de passe, 8 signes', 'new-password', '<i class="jauge"><b></b></i>')}
    <label class="cgu mont"><input type="checkbox" name="cgu"><i>${ic('coche', 17, 3)}</i><span>J’accepte les <b>conditions</b> et la <b>confidentialité</b></span></label>${suiteB('Créer mon compte')}`,
};
const V = { p: 0, t: 0, sens: 1, vif: 0, tour: 0, fond: 0 };
const onde = (base, amp, ph, pente, k) => { let d = ''; for (let x = -12; x <= 372; x += 8) { const u = x / 360; d += (d ? 'L' : '') + x + ' ' + (base + amp * (Math.sin(u * k * 6.283 + ph) * .64 + Math.sin(u * k * 12.1 - ph * 1.3 + 1.1) * .36) + pente * (u - .5)).toFixed(1); } return d; };
const envers = (d) => d.split('L').reverse().join('L');
function entree(m = 'connexion') {
  $('#entree').innerHTML = `<div class="monde m-nuit" id="mNuit"><div class="scene"></div><form class="verre" id="fCo" novalidate><i class="grain"></i><div class="dans">${VERRE[m === 'inscription' ? 'connexion' : m]()}</div></form></div>
  <div class="monde m-violet" id="mViolet"><div class="scene"></div><form class="verre" id="fIn" novalidate><i class="grain"></i><div class="dans">${VERRE.inscription()}</div></form></div>
  <svg class="vague" width="360" height="820" viewBox="0 0 360 820" aria-hidden="true"><defs><linearGradient id="vg" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="0" y2="134"><stop offset="0" stop-color="#1A3FB4"/><stop offset=".72" stop-color="#2A60E8" stop-opacity=".95"/><stop offset="1" stop-color="#6F9FF8" stop-opacity=".88"/></linearGradient></defs>
    <path id="vA" fill="#4F86FF" fill-opacity=".30"/><path id="vB" fill="url(#vg)"/><g fill="none" stroke="#fff"><path id="vC" stroke-width="1.6" stroke-opacity=".85"/><path id="vD" stroke-width="1" stroke-opacity=".34"/><path id="vE" stroke-width="1" stroke-opacity=".20"/><path id="vF" stroke-width="1.6" stroke-opacity=".6"/></g></svg>
  <div class="marque geant">Sōzō</div><div class="deja" style="top:763px">Déjà un compte ?</div>
  <button type="button" class="flotte" data-vague><span>S’inscrire</span><span>Se connecter</span></button>
  <div class="bv" id="bv"></div>`;
  $$('#entree .grain').forEach((g) => { g.style.backgroundImage = `url(${GRAIN})`; });
  Object.assign(V, { p: m === 'inscription' ? 1 : 0, sens: 1, fond: 0 }); $('#entree').classList.remove('part'); dessiner(); cancelAnimationFrame(V.tour); if (!H.has('fige')) flotter();
  setTimeout(() => $$('#fCo .mont').forEach((e, i) => { e.style.transitionDelay = i * 55 + 'ms'; e.classList.add('on'); }), 30);
}
function dessiner() {   // tout dépend de p : 0 = nuit, 1 = violet. Le doigt ou le bouton le font avancer.
  const { p, t, sens, fond } = V, m = Math.sin(Math.PI * p), s = 150 * fond * (p > .5 ? 1 : -1), haut = -60 + 822 * p + s, bas = 80 + 802 * p + s, A = 6 + 24 * m, pen = sens * 64 * m, q = t * .0011;
  const h = onde(haut, A * .9, q + .9, pen * .8, 1), b = onde(bas, A, q, pen, 1.1), a = onde(bas + 11 + 26 * m, A * 1.15, q * .8 + 2.3, pen * 1.2, .9);
  $('#mViolet').style.clipPath = `path("M${h}L372 -120L-12 -120Z")`;
  $('#vB').setAttribute('d', `M${h}L${envers(b)}Z`); $('#vA').setAttribute('d', `M${h}L${envers(a)}Z`); $('#vC').setAttribute('d', 'M' + b); $('#vF').setAttribute('d', 'M' + h);
  $('#vD').setAttribute('d', 'M' + onde(bas - 17 - 10 * m, A * .9, q * 1.1 + .5, pen, 1.15)); $('#vE').setAttribute('d', 'M' + onde(bas - 36 - 20 * m, A * .8, q * .9 + 1, pen, 1.2));
  const g = $('#vg'); g.setAttribute('y1', haut); g.setAttribute('y2', bas);
  const f = $('.flotte'), y = 40 + 723 * p + Math.sin(q * 1.4) * 1.4 + pen * .34 + s; f.style.transform = `translateY(${y.toFixed(1)}px) rotate(${(pen * .10).toFixed(2)}deg)`; f.style.width = 103 + 25 * p + 'px'; f.children[0].style.opacity = p < .5 ? 1 : 0; f.children[1].style.opacity = p < .5 ? 0 : 1; f.style.color = p < .5 ? '#0B1226' : '#12306F';
  $('.deja').style.opacity = p > .93 ? 1 : 0; $('#mNuit').inert = p > .5; $('#mViolet').inert = p <= .5; $('#entree').dataset.monde = p > .5 ? 'violet' : 'nuit';
  $$('#fIn .mont').forEach((e) => e.classList.toggle('on', haut + 30 > e.offsetTop + $('#fIn').offsetTop)); $('#mViolet .scene').style.transform = `scale(${(1.10 - .10 * p).toFixed(3)})`;
}
function flotter(z) { V.t = z || 0; dessiner(); V.tour = requestAnimationFrame(flotter); }
function verser(vers, ms = 1150) {   // la vague descend (ou remonte) et change le monde
  cancelAnimationFrame(V.vif); const de = V.p, t0 = performance.now(); V.sens = vers > de ? 1 : -1; if (de === vers) return Promise.resolve();
  return new Promise((r) => { const pas = (t) => { const x = Math.min(1, (t - t0) / ms), e = x < .5 ? 4 * x ** 3 : 1 - (2 - 2 * x) ** 3 / 2; V.p = de + (vers - de) * e; if (H.has('fige')) dessiner(); if (x < 1) V.vif = requestAnimationFrame(pas); else { V.vif = 0; r(); } }; V.vif = requestAnimationFrame(pas); });
}
async function changerVerre(k) {   // le même verre, un autre contenu : il change de hauteur, il ne disparaît pas
  const f = $('#fCo'), d = f.querySelector('.dans'), a = f.offsetHeight; await d.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 130, fill: 'forwards' }).finished; d.innerHTML = VERRE[k](); $$('#fCo .mont').forEach((e) => e.classList.add('on')); const b = f.offsetHeight;
  f.animate([{ height: a + 'px' }, { height: b + 'px' }], { duration: 300, easing: EASE }); d.getAnimations().forEach((x) => x.cancel()); d.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 240 });
}
/* pour les images : un champ rempli, une erreur, le clavier */
function poser() {
  const f = $(V.p > .5 ? '#fIn' : '#fCo'), e = f.elements, r = H.get('rempli'); if (r) { if (e.nom) e.nom.value = 'Naomi Kalala'; if (e.email) e.email.value = r === 'faux' ? 'naomi.exemple' : 'naomi@exemple.cd'; if (e.mdp) e.mdp.value = 'lampe-au-palier'; if (e.cgu) e.cgu.checked = true; if (e.c1) for (let n = 1; n < 7; n++) e['c' + n].value = '407915'[n - 1]; for (const x of [e.mdp]) x?.dispatchEvent(new Event('input', { bubbles: true })); if (r === 'faux') verifier(f); }
  if (H.has('clav')) { $('#entree').classList.add('clav'); $('#entree').insertAdjacentHTML('beforeend', `<div class="touches">${CLAVIER({ k: '#0A0F1E', e: '#fff', t: 'rgba(255,255,255,.15)', t2: 'rgba(255,255,255,.07)', l: 'rgba(255,255,255,.2)' }, 268)}</div>`); }
}
const MAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
function refuser(e, t) { const c = e.closest('.ch,.cgu'); c.classList.add('non'); const s = c.querySelector('span'); if (c.matches('.ch')) s.textContent = t; else c.setAttribute('aria-label', t); c.animate([{ transform: 'none' }, { transform: 'translateX(-6px)' }, { transform: 'translateX(5px)' }, { transform: 'none' }], { duration: 260 }); e.focus({ preventScroll: true }); return false; }
function verifier(f) {   // les mêmes règles que le site, dites dans le champ lui-même
  const e = f.elements; if (e.nom && e.nom.value.trim().length < 2) return refuser(e.nom, 'Deux lettres au moins');
  if (e.email && !MAIL.test(e.email.value.trim())) return refuser(e.email, 'Cette adresse ne semble pas valide');
  if (e.c1) for (let n = 1; n < 7; n++) if (!/\d/.test(e['c' + n].value)) { e['c' + n].focus(); return false; }
  if (e.mdp && !e.mdp.value) return refuser(e.mdp, 'Indiquez votre mot de passe'); if (e.mdp && (e.cgu || e.c1) && e.mdp.value.length < 8) return refuser(e.mdp, '8 signes au moins');
  if (e.cgu && !e.cgu.checked) return refuser(e.cgu, 'Acceptez les conditions pour continuer'); return true;
}
function partir() {   // la vague coule hors de l'écran, vers le bas ou vers le haut
  if (H.has('fige')) { V.fond = 1; return dessiner(); } const t0 = performance.now(), pas = (t) => { const x = Math.max(0, Math.min(1, (t - t0) / 620)); V.fond = x * x * (3 - 2 * x); if (x < 1) requestAnimationFrame(pas); }; requestAnimationFrame(pas);
}
/* Bienvenue : le verre s'en va, on voit enfin l'image entière. */
function bienvenue(nom, neuf) {
  const z = $('#entree'), t = neuf ? ['Bienvenue', nom] : [new Date().getHours() < 18 ? 'Bonjour' : 'Bonsoir', nom]; z.classList.add('part'); partir();
  $('#bv').innerHTML = `<div class="geant" id="bvT" style="font-size:86px;line-height:.86">${gt(t)}</div>${neuf ? `<p class="v">« Je suis la porte. »</p><p class="r">Jean 10.9</p><button type="button" class="suite" data-entrer><span>Entrer</span>${ic('fleche', 23, 2.6)}</button>` : ''}`;
  const b = $('#bvT'), l = Math.max(...[...b.children].map((s) => { s.style.display = 'inline-block'; const w = s.offsetWidth; s.style.display = 'block'; return w; })); if (l > 328) b.style.fontSize = Math.floor(86 * 328 / l) + 'px'; $('#bv').classList.add('on'); z.dataset.bv = neuf ? 'neuf' : 'retour';
}
/* La croix s'ouvre : son dessin grandit jusqu'à remplir l'écran, et l'accueil est derrière. */
async function ouvrirCroix() {
  const c = MONDES[$('#entree').dataset.monde], f = (e, b, h, s) => `polygon(${[[-e, h], [e, h], [e, -e], [b, -e], [b, e], [e, e], [e, s], [-e, s], [-e, e], [-b, e], [-b, -e], [-e, -e]].map(([x, y]) => `${c.cx + x}px ${c.cy + y}px`).join(',')})`;
  $('#bv').classList.remove('on'); accueil(); const a = $('#accueil'), l = document.createElement('div'); l.className = 'blancheur'; a.append(l); a.style.zIndex = 58; a.classList.add('on'); a.style.clipPath = f(c.e, c.bras, c.haut - c.cy, c.bas - c.cy);
  $('.cinq').style.transition = 'none'; $('.cinq').style.transform = 'translateY(calc(100% + 44px))'; l.animate([{ opacity: 1 }, { opacity: 1, offset: .35 }, { opacity: 0 }], { duration: 900, easing: 'ease-out', fill: 'forwards' });
  await a.animate([{ clipPath: f(c.e, c.bras, c.haut - c.cy, c.bas - c.cy) }, { clipPath: f(c.e * 2.6, c.bras * 1.5, -260, 720), offset: .42 }, { clipPath: f(380, 420, -420, 900) }], { duration: 880, easing: 'cubic-bezier(.5,0,.3,1)' }).finished;
  a.style.clipPath = ''; a.style.zIndex = ''; l.remove(); cancelAnimationFrame(V.tour); $('.cinq').style.transition = ''; montrer('accueil');
}
async function entrer(f) {
  const e = f.elements, neuf = !!e.nom, b = f.querySelector('.suite'); if (!verifier(f)) return; if (f.id === 'fCo' && !e.mdp) return changerVerre('code'); if (e.c1) { await changerVerre('connexion'); return dire('Mot de passe changé.'); }
  b.classList.add('va'); await attends(520); b.classList.remove('va'); E.compte = { nom: neuf ? e.nom.value.trim().split(/\s+/)[0] : (E.compte && E.compte.nom) || 'Naomi', email: e.email.value.trim(), ouvert: true }; garder(); activer('decouvrir');
  bienvenue(E.compte.nom, neuf); if (!neuf) { await attends(1500); if (ici === 'entree') ouvrirCroix(); }
}
document.addEventListener('submit', (e) => { e.preventDefault(); if (e.target.matches('.verre')) entrer(e.target); });
document.addEventListener('input', (e) => { const c = e.target.closest('.ch,.cgu'); if (c && c.matches('.non')) { c.classList.remove('non'); const s = c.querySelector('[data-texte]'); if (s) s.textContent = s.dataset.texte; }
  if (e.target.name === 'mdp' && c.querySelector('.jauge')) { const v = e.target.value, n = (v.length >= 8) + (v.length >= 12) + (/[A-Z]/.test(v) && /[a-z]/.test(v)) + /\d/.test(v) + /[^\w\s]/.test(v); c.querySelector('.jauge b').style.width = v ? Math.max(8, n * 20) + '%' : 0; }
  if (/^c\d$/.test(e.target.name) && e.target.value) e.target.nextElementSibling?.focus(); });
document.addEventListener('click', (e) => { const d = (s) => e.target.closest(s); let b;
  if ((b = d('[data-oeil]'))) { e.preventDefault(); const i = b.parentElement.querySelector('input'), on = i.type === 'password'; i.type = on ? 'text' : 'password'; b.innerHTML = ic(on ? 'oeilbarre' : 'oeil', 21, 1.8); b.setAttribute('aria-label', on ? 'Masquer le mot de passe' : 'Afficher le mot de passe'); return; }
  if ((b = d('[data-verre]'))) return void changerVerre(b.dataset.verre); if (d('[data-entrer]')) return void ouvrirCroix(); if ((b = d('.cgu b'))) { e.preventDefault(); return dire('Le texte s’ouvre ici, lisible sans quitter l’inscription.'); }
  if (d('[data-vague]') && !V.tire) return void verser(V.p > .5 ? 0 : 1); if (d('#entree') && $('#entree').dataset.bv === 'retour' && $('#bv').classList.contains('on')) ouvrirCroix(); });
/* On peut aussi tirer la vague au doigt. */
document.addEventListener('pointerdown', (e) => { if (ici !== 'entree' || $('#entree').classList.contains('part')) return; const y = e.clientY; if (V.p < .5 ? y > 98 : y < 752) return; V.g = { y, p: V.p }; V.tire = false; });
document.addEventListener('pointermove', (e) => { if (!V.g) return; const d = e.clientY - V.g.y; if (Math.abs(d) < 8 && !V.tire) return; V.tire = true; cancelAnimationFrame(V.vif); V.sens = d > 0 ? 1 : -1; V.p = Math.min(1, Math.max(0, V.g.p + d / 700)); });
for (const g of ['pointerup', 'pointercancel']) document.addEventListener(g, () => { if (!V.g) return; const { p } = V.g; V.g = null; if (V.tire) { verser(Math.abs(V.p - p) > .16 ? 1 - Math.round(p) : Math.round(p), 700); setTimeout(() => { V.tire = false; }, 60); } });
