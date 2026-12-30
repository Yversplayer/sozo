// Ce que la maquette reprend du site, copié par un programme et jamais retapé : la Bible (Louis Segond 1910) et les trois projets de textes.
// node extraits.mjs            refait bible-texte.js et lois.js        node extraits.mjs verifier     compare, sans rien écrire
import fs from 'node:fs';import path from 'node:path';import zlib from 'node:zlib';import {fileURLToPath} from 'node:url';
const D=path.dirname(fileURLToPath(import.meta.url)),A=path.join(D,'../../../../app/'),lire=f=>fs.readFileSync(path.join(A,f),'utf8');
const index=JSON.parse(lire('bible/index.json')),// seule retouche : l'espace en trop devant une virgule ou un point, dans 579 versets du fichier du site
 livres=index.map((_,i)=>JSON.parse(lire('bible/'+String(i+1).padStart(2,'0')+'.json').replace(/ +([,.])(?!\.)/g,'$1')));
const refs=lire('bible-refs.js'),noms=new Function('return '+refs.match(/const BOOKS = (\[[\s\S]*?\n {2}\]);/)[1])();
if(noms.length!==66||noms.some(([n],i)=>n!==index[i][0])||livres.some((l,i)=>l.map(c=>c.length).join()!==index[i][1].join()))throw new Error('la Bible du site et son index ne disent pas la même chose');
const loi=(f)=>{const t=lire(f).match(/<main[^>]*>([\s\S]*?)<\/main>/)[1],un=(r)=>t.match(r),avis=un(/<div class="lg-projet"[^>]*>\s*<strong>([\s\S]*?)<\/strong>([\s\S]*?)<\/div>/),corps=t.slice(t.indexOf(avis[0])+avis[0].length).replace(/<(p|div|nav)\b[^>]*class="[^"]*(?:lg-pied|lg-suite|actions|btn)[\s\S]*$/,'');
 const net=(h)=>h.replace(/<em class="lg-trou">([\s\S]*?)<\/em>/g,'<mark>$1</mark>').replace(/<a href="(charte|cgu|confidentialite)\.html"[^>]*>([\s\S]*?)<\/a>/g,(_,k,x)=>`<button data-loi="${k}">${x}</button>`).replace(/<(?!\/?(?:h2|h3|p|ul|li|strong|em|mark|button)\b)[^>]*>/g,'').replace(/<(h2|h3|p|ul|li|strong|em)\s[^>]*>/g,'<$1>').replace(/\s*\n\s*/g,'').trim();
 return{t:un(/<h1>([\s\S]*?)<\/h1>/)[1],date:un(/lg-date">([\s\S]*?)</)[1],avis:[avis[1],net(avis[2])],h:net(corps)}};
const zip=zlib.deflateRawSync(JSON.stringify(livres),{level:9}).toString('base64');
const S={'bible-texte.js':`/* La Bible Louis Segond 1910, domaine public : la même que celle du site, serrée. Fait par extraits.mjs, ne pas corriger à la main. */\nwindow.BIBLEZ='${zip}';\n`,
 'lois.js':`/* Les projets de textes du site, copiés tels quels par extraits.mjs. Ils attendent la relecture du propriétaire. */\nconst LOIS = ${JSON.stringify({cgu:loi('cgu.html'),confidentialite:loi('confidentialite.html'),charte:loi('charte.html')},null,1)};\n`,
 'bible-noms.js':`/* Les soixante-six livres : nom, façons de l'écrire, nombre de versets de chaque chapitre. Fait par extraits.mjs. */\nconst BIB = ${JSON.stringify(noms.map(([n,a],i)=>[n,a,index[i][1]])).replace(/\],\["/g,'],\n["')};\n`};
let ko=0;for(const[f,t]of Object.entries(S)){const p=path.join(D,f);if(process.argv[2]==='verifier'){const ok=fs.existsSync(p)&&fs.readFileSync(p,'utf8')===t;console.log(ok?'pareil   ':'DIFFÉRENT',f);if(!ok)ko++}else{fs.writeFileSync(p,t);console.log(f,Math.round(Buffer.byteLength(t)/1024)+' Ko')}}
process.exit(ko?1:0);
