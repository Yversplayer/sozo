/* L'entrée : l'introduction (une seule fois), Connexion, Inscription, Bienvenue, et le bonjour à chaque ouverture.
   Une vague sépare deux mondes ; la croix est la porte de l'accueil. Champs, limites et messages : ceux du site (app/connexion.js). */
Object.assign(P, { courriel: 'M4 6.300h16a1.200 1.200 0 0 1 1.200 1.200v9a1.200 1.200 0 0 1-1.200 1.200H4a1.200 1.200 0 0 1-1.200-1.200v-9A1.200 1.200 0 0 1 4 6.300ZM3.300 7.300l8.700 6 8.700-6', cadenas: 'M6.500 10.800h11a1.200 1.200 0 0 1 1.200 1.200v6.500a1.200 1.200 0 0 1-1.200 1.200h-11a1.200 1.200 0 0 1-1.200-1.200V12a1.200 1.200 0 0 1 1.200-1.200ZM8.500 10.800V8a3.500 3.500 0 0 1 7 0v2.800', oeilbarre: P.oeil + 'M4.800 4.800l14.400 14.400' });
const MONDES = { nuit: { cx: 180, cy: 157, e: 8, bras: 70, haut: 96, bas: 330 }, violet: { cx: 180, cy: 114, e: 14, bras: 104, haut: 54, bas: 355 } };   // la croix de chaque image, en points d'écran
const sobre = () => !!E.opt.calme || matchMedia('(prefers-reduced-motion:reduce)').matches;
const champ = (i, nom, type, texte, auto, plus = '') => `<label class="ch mont">${ic(i, 21, 1.8)}<input name="${nom}" type="${type}" placeholder=" " autocomplete="${auto}" autocapitalize="${nom === 'nom' ? 'words' : 'off'}" spellcheck="false"><span data-texte="${texte}">${texte}</span>${type === 'password' && nom !== 'mdp2' ? `<button type="button" class="oe" data-oeil aria-label="Afficher le mot de passe">${ic('oeil', 21, 1.8)}</button>` : ''}${plus}</label>`;
/* créer un mot de passe, partout pareil : en choisir un, ou en recevoir un ; puis l'écrire une seconde fois */
const nouveauMdp = (texte) => champ('cadenas', 'mdp', 'password', texte, 'new-password', '<button type="button" class="propose" data-proposer><b>Proposer</b></button><i class="jauge"><b></b></i>') + champ('cadenas', 'mdp2', 'password', 'Encore une fois', 'new-password', `<i class="pareil">${ic('coche', 19, 3)}</i>`);
const paire = (f) => [f.elements.neuf || f.elements.mdp, f.elements.neuf2 || f.elements.mdp2];
const MOTS = 'lampe olive sable rive aube pluie pain sel vent nuit plume encre page filet arbre mer lune miel laine coton terre lac ruche figue datte corde voile port toit seuil riz bois fleur porte puits jour orge lin cire voix ligne livre barge canne perle ombre'.split(' ');
function motDePasse() { if (H.has('fige')) return 'lampe-olive-nuit-sable'; const l = []; while (l.length < 4) { const m = MOTS[crypto.getRandomValues(new Uint32Array(1))[0] % MOTS.length]; if (!l.includes(m)) l.push(m); } return l.join('-'); }
const suiteB = (t) => `<button class="suite mont"><span>${t}</span>${ic('fleche', 23, 2.6)}</button>`, CAP = `<span class="cap">${plume(88, 'droite')}</span>`, titreV = (a, b, c = '') => `<h1 class="geant tt mont ${c}">${a} <br>${b}</h1>`;   // sur un petit écran, le titre tient sur une ligne, sans la plume
const GOO = '<button type="button" class="goo mont" data-google><i></i><span>Continuer avec Google</span></button>', CGU = `<label class="cgu mont"><input type="checkbox" name="cgu"><i>${ic('coche', 17, 3)}</i><span>J’accepte les <b>conditions</b> et la <b>confidentialité</b></span></label>`, recul = (k) => `<button type="button" class="rec" data-verre="${k}" aria-label="Revenir">${ic('retour', 22, 2.4)}</button>`;
const NOM = () => champ('personne', 'nom', 'text', 'Nom ou pseudonyme', 'name'), MEL = () => champ('courriel', 'email', 'email', 'Adresse e-mail', 'email');
const VERRE = {
  connexion: () => `${titreV('Bon' + CAP, 'retour')}${MEL()}${champ('cadenas', 'mdp', 'password', 'Mot de passe', 'current-password')}<button type="button" class="oubli mont" data-verre="oubli">Mot de passe oublié ?</button>${suiteB('Se connecter')}${GOO}`,
  oubli: () => `${titreV('Mot de passe', 'oublié', 'long')}<p class="aide mont">Un code à 6 chiffres arrive par e-mail.</p>${MEL()}<div class="air"></div>${suiteB('Recevoir le code')}<button type="button" class="seul" data-verre="connexion">Annuler</button>`,
  code: () => `${titreV('Votre', 'code' + CAP)}<div class="code">${[1, 2, 3, 4, 5, 6].map((n) => `<input name="c${n}" inputmode="numeric" maxlength="1" aria-label="Chiffre ${n}"${n === 1 ? ' autocomplete="one-time-code"' : ''}>`).join('')}</div><div class="air"></div>${suiteB('Suivant')}<div class="seuls"><button type="button" class="seul" data-renvoyer>Renvoyer</button><button type="button" class="seul" data-verre="connexion">Annuler</button></div>`,
  neuf: () => `${recul('code')}${titreV('Votre mot', 'de passe', 'long')}<input name="email" type="email" autocomplete="username" hidden>${nouveauMdp('8 signes au moins')}<div class="air"></div>${suiteB('Changer')}`,
  inscription: () => `${titreV('Première', 'fois' + CAP)}${NOM()}${MEL()}<div class="air"></div>${suiteB('Suivant')}${GOO}`,
  cle: () => `${recul('inscription')}${titreV('Votre mot', 'de passe', 'long')}<input name="email" type="email" autocomplete="username" hidden>${nouveauMdp('8 signes au moins')}${CGU}${suiteB('Créer mon compte')}`,
  nom: () => `${recul('inscription')}${titreV('Votre', 'nom' + CAP)}${NOM()}${CGU}${suiteB('Créer mon compte')}`,
};
const V = { p: 0, t: 0, sens: 1, vif: 0, tour: 0, fond: 0, qui: {} };
const onde = (base, amp, ph, pente, k) => { let d = ''; for (let x = -12; x <= EC.L + 12; x += 8) { const u = x / EC.L; d += (d ? 'L' : '') + x + ' ' + (base + amp * (Math.sin(u * k * 6.283 + ph) * .64 + Math.sin(u * k * 12.1 - ph * 1.3 + 1.1) * .36) + pente * (u - .5)).toFixed(1); } return d; };
const envers = (d) => d.split('L').reverse().join('L');
function entree(m = 'connexion', noire) {
  const dehors = { connexion: 1, oubli: 1, code: 1, neuf: 1 }[m] ? m : 'connexion', dedans = { cle: 1, nom: 1 }[m] ? m : 'inscription', violet = m === 'inscription' || dedans !== 'inscription'; V.qui = {}; $('#entree').classList.remove('part', 'clav'); $('#entree').classList.toggle('intro', !!noire);
  $('#entree').innerHTML = `<div class="monde m-nuit" id="mNuit"><div class="scene"></div><form class="verre" id="fCo" data-k="${dehors}" novalidate><i class="grain"></i><div class="dans">${VERRE[dehors]()}</div></form></div><div id="intro"></div>
  <div class="monde m-violet" id="mViolet"><div class="scene"></div><form class="verre" id="fIn" data-k="${dedans}" novalidate><i class="grain"></i><div class="dans">${VERRE[dedans]()}</div></form></div>
  <svg class="vague" width="${EC.L}" height="${EC.H}" viewBox="0 0 ${EC.L} ${EC.H}" aria-hidden="true"><defs><linearGradient id="vg" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="0" y2="134"><stop offset="0" stop-color="#1A3FB4"/><stop offset=".72" stop-color="#2A60E8" stop-opacity=".95"/><stop offset="1" stop-color="#6F9FF8" stop-opacity=".88"/></linearGradient></defs>
    <path id="vA" fill="#4F86FF" fill-opacity=".30"/><path id="vB" fill="url(#vg)"/><g fill="none" stroke="#fff"><path id="vC" stroke-width="1.6" stroke-opacity=".85"/><path id="vD" stroke-width="1" stroke-opacity=".34"/><path id="vE" stroke-width="1" stroke-opacity=".20"/><path id="vF" stroke-width="1.6" stroke-opacity=".6"/></g></svg>
  <div class="marque geant">Sōzō</div><div class="deja" style="bottom:15px">Déjà un compte ?</div>
  <button type="button" class="flotte" data-vague><span>S’inscrire</span><span>Se connecter</span></button>
  <div class="bv" id="bv"></div>`;
  $$('#entree .grain').forEach((g) => { g.style.backgroundImage = `url(${GRAIN})`; });
  Object.assign(V, noire ? { p: 0, sens: 1, fond: .75 } : { p: violet ? 1 : 0, sens: 1, fond: 0 }); delete $('#entree').dataset.bv; dessiner(); cancelAnimationFrame(V.tour); if (!H.has('fige')) flotter();
  setTimeout(() => $$('#fCo .mont').forEach((e, i) => { e.style.transitionDelay = i * 55 + 'ms'; e.classList.add('on'); }), 30);
}
function dessiner() {   // tout dépend de p : 0 = nuit, 1 = violet. Le doigt ou le bouton le font avancer.
  const { p, t, sens, fond } = V, m = Math.sin(Math.PI * p), s = 150 * fond * (p > .5 ? 1 : -1), haut = -60 + (EC.H + 2) * p + s, bas = 80 + (EC.H - 18) * p + s, A = 6 + 24 * m, pen = sens * 64 * m, q = t * .0011;
  const h = onde(haut, A * .9, q + .9, pen * .8, 1), b = onde(bas, A, q, pen, 1.1), a = onde(bas + 11 + 26 * m, A * 1.15, q * .8 + 2.3, pen * 1.2, .9);
  $('#mViolet').style.clipPath = `path("M${h}L${EC.L + 12} -120L-12 -120Z")`;
  $('#vB').setAttribute('d', `M${h}L${envers(b)}Z`); $('#vA').setAttribute('d', `M${h}L${envers(a)}Z`); $('#vC').setAttribute('d', 'M' + b); $('#vF').setAttribute('d', 'M' + h);
  $('#vD').setAttribute('d', 'M' + onde(bas - 17 - 10 * m, A * .9, q * 1.1 + .5, pen, 1.15)); $('#vE').setAttribute('d', 'M' + onde(bas - 36 - 20 * m, A * .8, q * .9 + 1, pen, 1.2));
  const g = $('#vg'); g.setAttribute('y1', haut); g.setAttribute('y2', bas);
  const f = $('.flotte'), y = 40 + (EC.H - 97) * p + Math.sin(q * 1.4) * 1.4 + pen * .34 + s; f.style.transform = `translateY(${y.toFixed(1)}px) rotate(${(pen * .10).toFixed(2)}deg)`; f.style.width = 103 + 25 * p + 'px'; f.children[0].style.opacity = p < .5 ? 1 : 0; f.children[1].style.opacity = p < .5 ? 0 : 1; f.style.color = p < .5 ? '#0B1226' : '#12306F';
  $('.deja').style.opacity = p > .93 ? 1 : 0; $('#mNuit').inert = p > .5; $('#mViolet').inert = p <= .5; $('#entree').dataset.monde = p > .5 ? 'violet' : 'nuit';
  $$('#fIn .mont').forEach((e) => e.classList.toggle('on', haut + 30 > e.offsetTop + $('#fIn').offsetTop)); $('#mViolet .scene').style.transform = `scale(${(1.10 - .10 * p).toFixed(3)})`;
}
function flotter(z) { V.t = z || 0; dessiner(); V.tour = requestAnimationFrame(flotter); }
function verser(vers, ms = 1150) {   // la vague descend (ou remonte) et change le monde
  cancelAnimationFrame(V.vif); const de = V.p, t0 = performance.now(); V.sens = vers > de ? 1 : -1; if (de === vers) return Promise.resolve();
  if (sobre()) { V.p = vers; V.fond = 0; dessiner(); return $(vers ? '#mViolet' : '#mNuit').animate([{ opacity: 0 }, { opacity: 1 }], { duration: 200 }).finished; }
  return new Promise((r) => { const pas = (t) => { const x = Math.min(1, (t - t0) / ms), e = x < .5 ? 4 * x ** 3 : 1 - (2 - 2 * x) ** 3 / 2; V.p = de + (vers - de) * e; if (V.fond) V.fond = .75 * Math.max(0, 1 - 2 * V.p) ** 2; if (H.has('fige')) dessiner(); if (x < 1) V.vif = requestAnimationFrame(pas); else { V.vif = 0; r(); } }; V.vif = requestAnimationFrame(pas); });
}
/* la croix n'est jamais coupée à la hauteur de ses bras : quand le verre monte trop haut, l'image devient floue, et sa lumière reste */
function voiler() { const e = Math.max(EC.L / 360, EC.H / 820), c = $('#entree').classList.contains('clav'); for (const [f, y, h] of [['#fCo', 205, 264], ['#fIn', 160, 214]]) { const v = $(f); if (v) v.previousElementSibling.classList.toggle('flou', v.offsetTop - (c ? h : 0) < y * e); } }
async function changerVerre(k, f = $('#fCo')) {   // le même verre, un autre contenu : il change de hauteur, il ne disparaît pas
  const d = f.querySelector('.dans'), a = f.offsetHeight; await d.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 130, fill: 'forwards' }).finished; d.innerHTML = VERRE[k](); f.dataset.k = k; $$('.mont', f).forEach((e) => e.classList.add('on')); voiler(); const b = f.offsetHeight, e = f.elements;
  for (const n of ['nom', 'email']) if (e[n] && V.qui[n]) e[n].value = V.qui[n];
  f.animate([{ height: a + 'px' }, { height: b + 'px' }], { duration: 300, easing: EASE }); d.getAnimations().forEach((x) => x.cancel()); d.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 240 });
}
/* pour les images : un champ rempli, une erreur, le clavier */
function poser() {
  const f = $(V.p > .5 ? '#fIn' : '#fCo'), e = f.elements, r = H.get('rempli'); if (r) { if (e.nom) e.nom.value = 'Naomi Kalala'; if (e.email) e.email.value = r === 'faux' ? 'naomi.exemple' : 'naomi@exemple.cd'; if (e.mdp) e.mdp.value = 'lampe-au-palier'; if (e.mdp2) e.mdp2.value = r === 'autre' ? 'lampe-au-palie' : 'lampe-au-palier'; if (e.cgu) e.cgu.checked = true; if (e.c1) for (let n = 1; n < 7; n++) e['c' + n].value = '407915'[n - 1]; for (const x of [e.mdp, e.mdp2]) x?.dispatchEvent(new Event('input', { bubbles: true })); if (r === 'faux' || r === 'autre') verifier(f); if (r === 'propose') $('[data-proposer]', f).click(); }
  if (H.has('clav')) { $('#entree').classList.add('clav'); $('#entree').insertAdjacentHTML('beforeend', `<div class="touches">${CLAVIER({ k: '#0A0F1E', e: '#fff', t: 'rgba(255,255,255,.15)', t2: 'rgba(255,255,255,.07)', l: 'rgba(255,255,255,.2)' }, 268)}</div>`); }
  voiler();
}
const MAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
function refuser(e, t) { const c = e.closest('.ch,.cgu'); c.classList.add('non'); const s = c.querySelector('span'); if (c.matches('.ch')) s.textContent = t; else c.setAttribute('aria-label', t); c.animate([{ transform: 'none' }, { transform: 'translateX(-6px)' }, { transform: 'translateX(5px)' }, { transform: 'none' }], { duration: 260 }); e.focus({ preventScroll: true }); return false; }
function verifier(f) {   // les mêmes règles que le site, dites dans le champ lui-même
  const e = f.elements, visible = e.email && !e.email.hidden; if (e.nom && e.nom.value.trim().length < 2) return refuser(e.nom, 'Deux lettres au moins');
  if (visible && !MAIL.test(e.email.value.trim())) return refuser(e.email, 'Cette adresse ne semble pas valide');
  if (e.c1) for (let n = 1; n < 7; n++) if (!/\d/.test(e['c' + n].value)) { e['c' + n].focus(); return false; }
  if (e.mdp && !e.mdp.value) return refuser(e.mdp, e.mdp2 ? 'Choisissez un mot de passe' : 'Indiquez votre mot de passe'); if (e.mdp2 && e.mdp.value.length < 8) return refuser(e.mdp, '8 signes au moins');
  if (e.mdp2 && !e.mdp2.value) return refuser(e.mdp2, 'Écrivez-le une seconde fois'); if (e.mdp2 && e.mdp2.value !== e.mdp.value) return refuser(e.mdp2, 'Les deux ne sont pas pareils');
  if (e.cgu && !e.cgu.checked) return refuser(e.cgu, 'Acceptez les conditions pour continuer'); return true;
}
function partir() {   // la vague coule hors de l'écran, vers le bas ou vers le haut
  if (H.has('fige')) { V.fond = 1; return dessiner(); } const t0 = performance.now(), pas = (t) => { const x = Math.max(0, Math.min(1, (t - t0) / 620)); V.fond = x * x * (3 - 2 * x); if (x < 1) requestAnimationFrame(pas); }; requestAnimationFrame(pas);
}
const tenir = (b, max = 86) => { const l = Math.max(...[...b.children].map((s) => { s.style.display = 'inline-block'; const w = s.offsetWidth; s.style.display = 'block'; return w; })); if (l > dl(328)) b.style.fontSize = Math.floor(max * dl(328) / l) + 'px'; };   // la ligne la plus longue tient dans la largeur
/* Bienvenue : le verre s'en va, on voit enfin l'image entière. */
function bienvenue(nom, neuf) {
  const z = $('#entree'), t = neuf ? ['Bienvenue', nom] : [...SALUTS[moment()].split(' '), nom]; z.classList.add('part'); partir(); $$('.scene', z).forEach((e) => e.classList.remove('flou'));
  $('#bv').innerHTML = `<div class="geant" id="bvT" style="font-size:86px;line-height:.86">${gt(t)}</div>${neuf ? `<p class="v">« Je suis la porte. »</p><p class="r">Jean 10.9</p><button type="button" class="suite" data-entrer><span>Entrer</span>${ic('fleche', 23, 2.6)}</button>` : ''}`;
  tenir($('#bvT')); $('#bv').classList.add('on'); z.dataset.bv = neuf ? 'neuf' : 'retour';
}
/* La croix s'ouvre : son dessin grandit jusqu'à remplir l'écran, et l'accueil est derrière. */
async function ouvrirCroix() {
  const z = Math.max(EC.L / 360, EC.H / 820), o = MONDES[$('#entree').dataset.monde], c = { cx: (EC.L - 360 * z) / 2 + o.cx * z, cy: o.cy * z, e: o.e * z, bras: o.bras * z, haut: o.haut * z, bas: o.bas * z }, f = (e, b, h, s) => `polygon(${[[-e, h], [e, h], [e, -e], [b, -e], [b, e], [e, e], [e, s], [-e, s], [-e, e], [-b, e], [-b, -e], [-e, -e]].map(([x, y]) => `${c.cx + x}px ${c.cy + y}px`).join(',')})`;
  $('#bv').classList.remove('on'); accueil(); const a = $('#accueil'), l = document.createElement('div'); l.className = 'blancheur'; a.append(l); a.style.zIndex = 58; a.classList.add('on'); a.style.clipPath = f(c.e, c.bras, c.haut - c.cy, c.bas - c.cy);
  $('.cinq').style.transition = 'none'; $('.cinq').style.transform = 'translateY(calc(100% + 44px))'; l.animate([{ opacity: 1 }, { opacity: 1, offset: .35 }, { opacity: 0 }], { duration: 900, easing: 'ease-out', fill: 'forwards' });
  await a.animate([{ clipPath: f(c.e, c.bras, c.haut - c.cy, c.bas - c.cy) }, { clipPath: f(c.e * 2.6, c.bras * 1.5, -260, 720), offset: .42 }, { clipPath: f(380, 420, -420, 900) }], { duration: 880, easing: 'cubic-bezier(.5,0,.3,1)' }).finished;
  a.style.clipPath = ''; a.style.zIndex = ''; l.remove(); cancelAnimationFrame(V.tour); $('.cinq').style.transition = ''; montrer('accueil');
}
/* ── L'introduction : tout noir, une seule fois. Le logo s'éclaire, sa vague se trace, les mots montent ; puis la grande vague emporte tout. ── */
/* le logo officiel (docs/logo/sozo-icone.svg), à l'identique, en trois calques : la vague, l'ovale et la tige, la plume */
const LOGO = (() => { const F = { ovale: 'M512,130.5C673.6,130.5 785.9,250.4 785.9,430.1C785.9,609.9 673.6,729.7 512,729.7C350.4,729.7 238.1,609.9 238.1,430.1C238.1,250.4 350.4,130.5 512,130.5Z', tige: 'M473.5,650.6C447.8,674.1 422.7,697.3 396.4,725.5L308.7,819.6L328,836.7L411.4,744.7C435,718.7 458.5,691.2 484.2,665.5Z', vague: 'M328,836.7C351.5,814.3 383.6,816.4 424.3,833.5C484.2,859.2 535.5,893.5 597.6,893.5C663.9,893.5 711,845.3 737.8,790.7L721.7,780C702.5,816.4 667.1,833.5 619,820.7C563.4,805.7 507.7,761.8 435,766.1C394.3,768.3 364.3,783.2 336.5,808.9Z', plume: 'M514.1,201.2C586.9,233.3 642.5,301.7 659.7,380.9C666.1,413 662.9,443 651.1,472.9C662.9,461.2 673.6,446.2 681.1,426.9C683.2,502.9 652.2,565 569.8,609.9C597.6,605.6 622.2,594.9 644.7,574.6C616.9,637.7 559.1,676.2 488.5,694.4C458.5,701.9 435,710.5 413.6,725.5C428.5,704.1 449.9,684.8 475.6,661.3C544.1,599.2 595.5,513.6 595.5,404.5C595.5,325.3 565.5,254.7 514.1,201.2ZM531.3,241.8C552.7,282.5 559.1,323.1 550.5,359.5C542,394.8 530.2,417.3 534.5,454.8C527,441.9 520.6,428 519.5,409.8C483.1,441.9 463.9,483.6 467.1,554.3C458.5,542.5 453.1,529.7 452.1,513.6C416.8,556.4 397.5,603.5 400.7,654.8C401.8,682.7 400.7,699.8 394.3,714.8C413.6,691.2 436,669.8 461.7,646.3C529.1,586.4 577.3,502.9 578.3,404.5C579.4,342.4 562.3,286.8 531.3,241.8Z' };
  const s = (c, d) => `<svg class="${c}" viewBox="0 0 1024 1024" aria-hidden="true">${d}</svg>`, g = (i) => `<linearGradient id="${i}" gradientUnits="userSpaceOnUse" x1="430" y1="150" x2="610" y2="770"><stop offset="0" stop-color="#AD1FB5"/><stop offset="1" stop-color="#9C13A2"/></linearGradient>`;
  return `<div class="ilogo" role="img" aria-label="SŌZŌ">${s('iv', `<defs>${g('iva')}<mask id="ivm"><path class="ivt" d="M318,824C352,786 396,784 440,792C500,803 556,846 612,858C672,868 712,836 734,778" fill="none" stroke="#fff" stroke-width="150" pathLength="1" stroke-dasharray="1"/></mask></defs><path mask="url(#ivm)" fill="url(#iva)" d="${F.vague}"/>`)}${s('io', `<defs>${g('ioa')}</defs><path fill="url(#ioa)" d="${F.ovale}"/><path fill="url(#ioa)" d="${F.tige}"/>`)}${s('ip', `<defs><linearGradient id="ipb" gradientUnits="userSpaceOnUse" x1="470" y1="400" x2="590" y2="540"><stop offset="0" stop-color="#fff" stop-opacity=".86"/><stop offset="1" stop-color="#fff"/></linearGradient><clipPath id="ipc"><path d="${F.plume}"/></clipPath><clipPath id="ipa"><path d="${F.ovale}"/><path d="${F.tige}"/></clipPath>${g('ipv')}<linearGradient id="ipe" gradientUnits="userSpaceOnUse" x1="570" y1="258" x2="636" y2="386"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".5" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient><filter id="ips" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="7"/></filter><filter id="ipr" x="-60%" y="-40%" width="220%" height="180%"><feGaussianBlur stdDeviation="2.6"/></filter>
  <filter id="ipf" filterUnits="userSpaceOnUse" x="270" y="80" width="540" height="770" color-interpolation-filters="sRGB"><feGaussianBlur in="SourceAlpha" stdDeviation="23"/><feOffset dx="9.1" dy="13.1"/><feComponentTransfer result="cm"><feFuncA type="table" tableValues="1 .998 .942 .823 .662 .482 .304 .149 .041 0 0"/></feComponentTransfer><feFlood flood-color="#18001E" flood-opacity=".36"/><feComposite in2="cm" operator="in" result="c"/><feGaussianBlur in="SourceAlpha" stdDeviation="35"/><feOffset dx="-14.8" dy="-21.3"/><feComponentTransfer result="lm"><feFuncA type="table" tableValues="1 .998 .942 .823 .662 .482 .304 .149 .041 0 0"/></feComponentTransfer><feFlood flood-color="#fff" flood-opacity=".46"/><feComposite in2="lm" operator="in" result="l"/><feFlood flood-color="#fff" flood-opacity=".07" result="v"/><feMerge><feMergeNode in="c"/><feMergeNode in="v"/><feMergeNode in="l"/></feMerge><feComposite in2="SourceAlpha" operator="in"/></filter></defs><g clip-path="url(#ipa)"><path d="${F.plume}" fill="#fff" opacity=".26" filter="url(#ips)"/><path d="${F.plume}" fill="url(#ipv)"/></g><path filter="url(#ipf)" d="${F.plume}"/><g clip-path="url(#ipc)" fill="none"><path d="M566,256C598,290 622,330 638,388" stroke="url(#ipe)" stroke-width="7.5" filter="url(#ipr)"/><path d="${F.plume}" stroke="url(#ipb)" stroke-width="12" stroke-linejoin="round"/></g>`)}</div>`; })();
function intro() {
  const i = $('#intro'); E.vuIntro = 1; garder();
  i.innerHTML = `${LOGO}<h1 class="geant" id="iT" style="font-size:86px"><span><b>Bienvenue</b></span><span><b>dans Sōzō.</b></span></h1>`; tenir($('#iT')); if (H.has('fige')) return; V.apres = setTimeout(finIntro, sobre() ? 2000 : 2450); if (sobre()) return void i.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 300 });
  const a = (e, k, delay, duration, easing = EASE) => $(e, i).animate(k, { delay, duration, easing, fill: 'both' });
  a('.io', [{ opacity: 0 }, { opacity: 1 }], 120, 620, 'ease-out'); a('.ip', [{ maskPosition: '0 100%', opacity: 0 }, { opacity: 1, offset: .3 }, { maskPosition: '0 0', opacity: 1 }], 320, 900, 'cubic-bezier(.4,0,.3,1)'); a('.ivt', [{ strokeDashoffset: 1 }, { strokeDashoffset: 0 }], 760, 640, 'cubic-bezier(.45,0,.3,1)');
  a('.ilogo', [{ transform: `translateY(${(EC.H / 2 - $('.ilogo').offsetTop - 104).toFixed(1)}px)` }, { transform: 'none' }], 980, 760, 'cubic-bezier(.3,0,.1,1)');
  $$('#iT b').forEach((b, n) => b.animate([{ transform: 'translateY(112%)' }, { transform: 'none' }], { delay: 1120 + n * 120, duration: 700, easing: EASE, fill: 'both' }));
}
async function finIntro() {   // la vague descend sur le noir et découvre l'inscription : une première fois commence par « Première fois »
  const z = $('#entree'); if (!z.classList.contains('intro') || V.vif) return; clearTimeout(V.apres); await verser(1, 1500); z.classList.remove('intro'); $('#intro').innerHTML = '';
}
/* ── Le bonjour : à chaque ouverture, pour qui est déjà connecté. Une page presque blanche, qui se replie dans le « Bonjour » de l'accueil. ── */
const PHRASES = { matin: 'Une nouvelle journée, de nouvelles pages à découvrir.', midi: 'Heureux de vous retrouver parmi les mots.', soir: 'Le soir est fait pour lire.' };
async function bonjour() {
  const b = document.createElement('section'), l = SALUTS[moment()].split(' '); b.id = 'bj'; b.setAttribute('role', 'status'); l[l.length - 1] += ',';
  b.innerHTML = `<div class="geant" id="bjT" style="font-size:86px">${[...l, prenom() + '.'].map((x) => `<span><b>${x}</b></span>`).join('')}</div><p class="lit">${PHRASES[moment()]}</p>`; $('#scene').append(b); tenir($('#bjT')); barreEtat(); if (H.has('fige')) return;
  if (sobre()) b.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 200 }); else { $$('#bjT b').forEach((e, n) => e.animate([{ transform: 'translateY(112%)' }, { transform: 'none' }], { delay: 60 + n * 90, duration: 620, easing: EASE, fill: 'both' })); $('p', b).animate([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { delay: 420, duration: 460, easing: EASE, fill: 'both' }); }
  await new Promise((r) => { b.addEventListener('click', r, { once: true }); setTimeout(r, 1600); }); b.classList.add('va'); barreEtat();
  const s = $('#scene').getBoundingClientRect(), c = $('.une .salut'), r = c && c.getBoundingClientRect(), t = $('#bjT').getBoundingClientRect(); if (!r || sobre()) { await b.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 200 }).finished; return b.remove(); }
  const k = { duration: 620, easing: 'cubic-bezier(.55,0,.15,1)', fill: 'forwards' }, pli = `inset(${r.top - s.top}px ${s.right - r.right}px ${s.bottom - r.bottom}px ${r.left - s.left}px round 17px)`;
  $('p', b).animate([{ opacity: 1 }, { opacity: 0 }], { duration: 160, fill: 'forwards' }); $('#bjT').animate([{ transform: 'none', opacity: 1 }, { opacity: 1, offset: .45 }, { transform: `translate(${r.left - t.left + 14}px,${r.top - t.top + 9}px) scale(${(r.width - 28) / t.width})`, opacity: 0 }], k);
  const n = c.cloneNode(true); n.style.cssText = `left:${r.left - s.left}px;top:${r.top - s.top}px;background:none`; b.append(n); n.animate([{ opacity: 0 }, { opacity: 0, offset: .62 }, { opacity: 1 }], k);   // le petit bonjour prend la place du grand, au même endroit que sur l'accueil
  await b.animate([{ clipPath: 'inset(0px 0px 0px 0px round 0px)', backgroundColor: '#FCFAF5' }, { backgroundColor: '#FCFAF5', offset: .5 }, { clipPath: pli, backgroundColor: '#D5E37F' }], k).finished; b.remove();
}
async function ouvrirCompte(c, neuf) {   // le compte s'ouvre : bienvenue la première fois, un bonjour ensuite, puis la croix s'ouvre
  E.compte = { ...c, ouvert: true }; if (neuf) E.charte = 0; garder(); activer('accueil'); bienvenue(prenom(), neuf); if (!neuf) { await attends(1500); if (ici === 'entree') ouvrirCroix(); }
}
async function entrer(f) {
  const e = f.elements, k = f.dataset.k, b = f.querySelector('.suite'), clavier = f.contains(document.activeElement) && document.activeElement.matches('input'); if (!verifier(f)) return;
  const apres = async (v, n) => { await changerVerre(v, f); if (clavier && n) f.elements[n].focus({ preventScroll: true }); };   // le clavier reste ouvert d'un moment à l'autre
  if (k === 'inscription') { V.qui = { nom: e.nom.value.trim(), email: e.email.value.trim().toLowerCase() }; return apres('cle', 'mdp'); } if (k === 'code') return apres('neuf', 'mdp');
  if (!enLigne()) return dire('Pas de réseau. Réessayez dans un instant.'); if (k === 'oubli') { V.qui = { email: e.email.value.trim().toLowerCase() }; return apres('code', 'c1'); } if (k === 'neuf') { await apres('connexion'); return dire('Mot de passe changé.'); }
  b.classList.add('va'); await attends(520); b.classList.remove('va'); if (k === 'connexion') return ouvrirCompte({ nom: (E.compte && E.compte.nom) || 'Naomi Kalala', email: e.email.value.trim() });
  if (k === 'cle' && inscrit(V.qui.email)) { await changerVerre('inscription', f); return refuser(f.elements.email, 'Cette adresse a déjà un compte'); } ouvrirCompte({ nom: k === 'nom' ? e.nom.value.trim() : V.qui.nom, email: V.qui.email }, true);
}
const inscrit = (m) => !!E.compte && E.compte.email === m;
/* Google : la fenêtre qui s'ouvre est celle du téléphone. Compte connu, on entre ; sinon il reste le nom et les conditions. */
function fenetreGoogle() {
  if (!enLigne()) return dire('Pas de réseau. Réessayez dans un instant.');
  $('#scene').insertAdjacentHTML('beforeend', `<div class="fen" role="dialog" aria-label="Choisir un compte Google"><div><i class="g"></i><b>Choisir un compte</b><small>pour ouvrir SŌZŌ</small><button type="button" data-compte><i>N</i><span><b>Naomi Kalala</b>naomi@exemple.cd</span></button><button type="button" class="non">Annuler</button></div></div>`);
}
async function avecGoogle() {
  const c = { nom: 'Naomi Kalala', email: 'naomi@exemple.cd' }; $('.fen')?.remove(); if (inscrit(c.email)) return ouvrirCompte({ nom: E.compte.nom, email: c.email }); V.qui = c; const f = $('#fIn');
  if (V.p > .5) return changerVerre('nom', f); f.querySelector('.dans').innerHTML = VERRE.nom(); f.dataset.k = 'nom'; f.elements.nom.value = c.nom; await verser(1);
}
document.addEventListener('submit', (e) => { e.preventDefault(); if (e.target.matches('.verre')) entrer(e.target); });
document.addEventListener('keydown', (e) => { if (e.key !== 'Enter' || !e.target.matches?.('.verre .ch input')) return; const l = $$('.ch input', e.target.closest('form')), n = l[l.indexOf(e.target) + 1]; if (n && !n.value) { e.preventDefault(); n.focus({ preventScroll: true }); } });   // « suivant » du clavier passe au champ d'après
document.addEventListener('input', (e) => { const c = e.target.closest('.ch,.cgu'); if (c && c.matches('.non')) { c.classList.remove('non'); const s = c.querySelector('[data-texte]'); if (s) s.textContent = s.dataset.texte; }
  const [un, deux] = e.target.form ? paire(e.target.form) : []; if (deux && (e.target === un || e.target === deux)) { const v = un.value, j = un.parentElement.querySelector('.jauge b'), n = (v.length >= 8) + (v.length >= 12) + 2 * (v.length >= 18) + (/[A-Z]/.test(v) && /[a-z]/.test(v)) + /\d/.test(v) + /[^\w\s]/.test(v); if (j) j.style.width = v ? Math.min(100, Math.max(8, n * 20)) + '%' : 0; deux.parentElement.classList.toggle('egal', v.length >= 8 && v === deux.value); }
  if (/^c\d$/.test(e.target.name) && e.target.value) { const s = e.target.nextElementSibling; if (s) s.focus(); else entrer(e.target.form); } });   // le sixième chiffre suffit : on passe à la suite
document.addEventListener('click', (e) => { const d = (s) => e.target.closest(s); let b;
  if ((b = d('[data-oeil]'))) { e.preventDefault(); const f = b.closest('form').elements, on = f.mdp.type === 'password'; for (const i of [f.mdp, f.mdp2]) if (i) i.type = on ? 'text' : 'password'; b.innerHTML = ic(on ? 'oeilbarre' : 'oeil', 21, 1.8); b.setAttribute('aria-label', on ? 'Masquer le mot de passe' : 'Afficher le mot de passe'); return; }
  if ((b = d('[data-proposer]'))) { e.preventDefault(); const l = paire(b.closest('form')), m = motDePasse(); for (const i of l) { i.value = m; i.dispatchEvent(new Event('input', { bubbles: true })); } if (l[0].type === 'password') b.parentElement.querySelector('[data-oeil],[data-oeilp]').click(); document.activeElement?.blur(); return; }
  if (d('[data-google]')) return void fenetreGoogle(); if (d('[data-compte]')) return void avecGoogle(); if ((b = d('.fen')) && !d('.fen>div>b,.fen .g')) return b.remove();
  if ((b = d('[data-verre]'))) return void changerVerre(b.dataset.verre, b.closest('form')); if (d('[data-renvoyer]')) return dire(enLigne() ? 'Un nouveau code est parti.' : 'Pas de réseau. Réessayez dans un instant.'); if (d('[data-entrer]')) return void ouvrirCroix(); if ((b = d('.cgu b'))) { e.preventDefault(); document.activeElement?.blur(); return ouvrirLoi(/conf/.test(b.textContent) ? 'confidentialite' : 'cgu'); }
  if (d('#entree.intro')) return void finIntro(); if (d('[data-vague]') && !V.tire) return void verser(V.p > .5 ? 0 : 1); if (d('#entree') && $('#entree').dataset.bv === 'retour' && $('#bv').classList.contains('on')) ouvrirCroix(); });
/* On peut aussi tirer la vague au doigt. */
document.addEventListener('pointerdown', (e) => { if (ici !== 'entree' || $('#entree').matches('.part,.intro') || $('.fen')) return; const y = e.clientY; if (V.p < .5 ? y > 98 : y < EC.H - 68) return; V.g = { y, p: V.p }; V.tire = false; });
document.addEventListener('pointermove', (e) => { if (!V.g) return; const d = e.clientY - V.g.y; if (Math.abs(d) < 8 && !V.tire) return; V.tire = true; cancelAnimationFrame(V.vif); V.sens = d > 0 ? 1 : -1; V.p = Math.min(1, Math.max(0, V.g.p + d / 700)); });
for (const g of ['pointerup', 'pointercancel']) document.addEventListener(g, () => { if (!V.g) return; const { p } = V.g; V.g = null; if (V.tire) { verser(Math.abs(V.p - p) > .16 ? 1 - Math.round(p) : Math.round(p), 700); setTimeout(() => { V.tire = false; }, 60); } });
