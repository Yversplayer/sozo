/* Les personnes et les textes de l'exemple.
   Auteurs, pensées et récits : écrits pour la maquette. Versets : Louis Segond 1910, lus dans app/bible.
   Citations : relues à la source le 29/12/2026 (Wikisource, vatican.va). Portraits : domaine public, Wikimedia Commons. Voir CREDITS.md. */
const GENS = {
  sozo: { nom: 'SŌZŌ' },
  nadia: { nom: 'Nadia Kasongo', rang: 'or', livres: ['mer', 'contre', 'the'], abonnes: 128, im: ['portrait-boucles', '50% 26%'], ton: 'prune', th: ['La mer', 'Le pardon', 'La famille'], bio: 'Née à Muanda, elle écrit sur ceux qui partent et sur ceux qui attendent.', mot: 'Je cherche la phrase qui reste quand on a refermé le livre.' },
  ruth: { nom: 'Ruth Mbuyi', rang: 'or', livres: ['moissons', 'matins'], im: ['portrait-sourire', '50% 22%'], ton: 'or', th: ['La prière', 'La famille', 'Le quotidien'], bio: 'Elle écrit tôt, dans la cuisine, avant que la maison se réveille.', mot: 'Tout ce qui nourrit mérite un poème.' },
  samuel: { nom: 'Samuel Ilunga', rang: 'plume', livres: ['banc'], im: ['portrait-bureau', '50% 34%'], ton: 'tilleul', th: ['Le silence', 'La prière'], bio: 'Conteur. Il préfère le dernier banc, parce qu’on y voit tout le monde.', mot: 'Le silence fait la moitié du travail.' },
  esther: { nom: 'Esther Lukusa', rang: 'plume', livres: ['figuier'], im: ['lectrice-fleurs', '50% 30%'], ton: 'lilas', th: ['Le pardon', 'La lumière'], bio: 'Des nouvelles courtes, des fenêtres ouvertes, peu de mots.', mot: 'J’enlève un mot chaque matin.' },
  joel: { nom: 'Joël Tshibangu', rang: 'plume', livres: ['pere'], im: ['pere-enfant', '50% 40%'], ton: 'sable', th: ['La famille', 'Le doute'], bio: 'Il écrit à son père, qui ne répond pas toujours.', mot: 'Une lettre est une prière avec un timbre.' },
  elie: { nom: 'Élie Kabongo', rang: 'plume', livres: ['jardin'], im: ['portrait-couloir', '50% 26%'], ton: 'brun', th: ['Le silence', 'La foi'], bio: 'Des méditations à lire lentement, le soir.', mot: 'On n’explique pas Dieu. On lui fait de la place.' },
  grace: { nom: 'Grâce Nsimba', rang: 'plume', livres: ['veilleuse'], im: ['foi-bougie', '50% 50%'], ton: 'noir', th: ['La peine', 'L’espérance'], bio: 'Infirmière de nuit. Elle note ce que disent les gens quand tout dort.', mot: 'Il y a toujours une lampe quelque part.' },
  david: { nom: 'David Mukendi', rang: 'plume', livres: ['large'], im: ['trail-mer', '50% 50%'], ton: 'violet', th: ['La patience', 'La mer'], bio: 'Il a grandi au bord du fleuve et il en a gardé le rythme.', mot: 'J’écris comme on rame.' },
  mireille: { nom: 'Mireille T.', im: ['lectrice-cafe', '50% 40%'], ton: 'papier', th: ['La lecture', 'La famille'], bio: 'Lectrice. Elle garde toujours la dernière page pour le lendemain.' },
  /* des figures connues : pas de compte, une source à chaque fois */
  augustin: { nom: 'Saint Augustin', qui: 'Évêque et théologien', ans: '354-430', im: ['img/portrait-augustin', '78% 18%'], ton: 'lilas', th: ['La foi'], bio: 'Il a raconté sa vie comme une longue prière : ce sont Les Confessions.', credit: 'Philippe de Champaigne, vers 1650' },
  hugo: { nom: 'Victor Hugo', qui: 'Écrivain', ans: '1802-1885', im: ['img/portrait-hugo', '50% 14%'], ton: 'brun', th: ['Le courage'], bio: 'Poète, romancier, et une voix pour ceux qui n’en avaient pas.', credit: 'Étienne Carjat, 1876' },
  foucauld: { nom: 'Charles de Foucauld', qui: 'Prêtre et ermite', ans: '1858-1916', im: ['img/portrait-foucauld', '50% 12%'], ton: 'noir', th: ['La foi', 'Le silence'], bio: 'Il a quitté l’armée pour le désert, et le bruit pour le silence.', credit: 'Vers 1910, auteur inconnu' },
  francois: { nom: 'Pape François', qui: 'Pape', ans: '2013 à 2025', ton: 'or', th: ['L’espérance'], bio: 'Jorge Mario Bergoglio, premier pape venu d’Amérique.' },
  therese: { nom: 'Thérèse de Lisieux', qui: 'Carmélite', ans: '1873-1897', ton: 'violet', th: ['L’amour'], bio: 'Morte à vingt-quatre ans. Son histoire est lue dans le monde entier.' },
  weil: { nom: 'Simone Weil', qui: 'Philosophe', ans: '1909-1943', ton: 'papier', th: ['L’attention', 'La prière'], bio: 'Elle a travaillé à l’usine et pensé la grâce.' },
  pascal: { nom: 'Blaise Pascal', qui: 'Philosophe et savant', ans: '1623-1662', ton: 'or', th: ['La foi', 'Le silence'], bio: 'Il calculait le hasard et croyait en Dieu.' },
  fontaine: { nom: 'Jean de La Fontaine', qui: 'Poète', ans: '1621-1695', ton: 'sable', th: ['La patience'], bio: 'Des animaux pour parler des hommes.' },
};
/* n : ce que c'est · c : la composition · f : la couleur · t : la phrase · p, vers, titre : un texte · livre : d'où vient l'extrait · src : la source · th : le sujet */
/* les livres de l'exemple : prix en cents, comme sur le serveur, 0 pour un livre gratuit. j : paru il y a j jours ; maj : mis à jour il y a j jours */
const FICHES = {
  mer: { prix: 0, pages: 300, ch: 22, h: '6 h', j: 9 },
  contre: { prix: 300, pages: 148, ch: 9, h: '3 h', j: 240, d: ['Neuf nouvelles prises à l’heure où le soleil gêne.', 'On n’y voit que des silhouettes, et pourtant on les reconnaît toutes.'] },
  the: { prix: 0, pages: 64, ch: 7, h: '1 h', j: 410, d: ['Une visite devait durer dix minutes. La tasse, elle, a compris avant tout le monde.', 'Un récit court, à lire d’une traite.'] },
  moissons: { prix: 200, pages: 96, ch: 12, h: '1 h 30', j: 2, d: ['Des poèmes de terre et de farine, écrits avant le lever du jour.', 'Ruth Mbuyi y compte les saisons comme d’autres comptent les absents.'] },
  matins: { prix: 0, pages: 120, ch: 13, h: '2 h', j: 96, d: ['Treize matins, une seule cuisine, et une femme qui apprend à prier sans demander.'] },
  banc: { prix: 0, pages: 180, ch: 14, h: '3 h', j: 130, maj: 1, d: ['Au fond de l’église, un banc garde la place de ceux qui n’osent pas avancer.', 'Un conte doux, à lire à voix haute.'] },
  figuier: { prix: 250, pages: 110, ch: 6, h: '2 h', j: 20, d: ['Trois femmes, un figuier, et ce que chacune a enterré dessous.'] },
  pere: { prix: 300, pages: 210, ch: 31, h: '4 h', j: 14, d: ['Un fils écrit à son père pendant un an. Il n’envoie rien.', 'Puis il ouvre la fenêtre, et il lit tout haut.'] },
  aube: { prix: 0, pages: 72, ch: 9, h: '1 h', j: 1, d: ['Des poèmes pour l’heure où l’on ne sait pas encore si la nuit est finie.'] },
  veilleuse: { prix: 0, pages: 136, ch: 18, h: '2 h 30', j: 300, d: ['Dix-huit nuits d’hôpital, et une lampe qui ne s’éteint jamais tout à fait.'] },
  large: { prix: 200, pages: 240, ch: 16, h: '5 h', j: 180, d: ['Un pêcheur quitte le fleuve pour la mer. Personne ne lui a dit qu’elle bougeait la nuit.'] },
  jardin: { prix: 0, pages: 90, ch: 30, h: '1 h 30', j: 220, d: ['Trente méditations d’une page, pour rester assis un peu plus longtemps.'] },
};
/* il y a combien de jours ces textes ont paru : pour la cloche */
const PARU = { pourquoi: 0, pain: 0, fleuve: 1, crier: 2, mer: 2, lumiere: 3, silence: 4, manguier: 6, cle: 9, banc: 12, noeuds: 16 };
const fiche = (id) => FICHES[id] || {};
const FIL = [
  { id: 'pourquoi', de: 'joel', n: 'Pensée', c: 'mot', f: 'prune', t: 'Demander pourquoi, c’est déjà refuser la nuit.', th: 'Le doute' },
  { id: 'inquiet', de: 'augustin', n: 'Citation', c: 'portrait', f: 'lilas', t: 'Notre cœur est inquiet jusqu’à ce qu’il repose en vous.', src: 'Les Confessions, I, 1', th: 'La foi' },
  { id: 'fleuve', de: 'david', n: 'Pensée', c: 'blocs', f: 'sable', t: 'Rien ne presse. Le fleuve aussi arrive.', th: 'La patience' },
  { id: 'lumiere', de: 'esther', n: 'Pensée', c: 'photo', im: ['trail-fenetre', '50% 74%'], t: 'Ce matin, la lumière est entrée sans frapper.', th: 'La lumière' },
  { id: 'mer', de: 'nadia', n: 'Extrait', c: 'uni', f: 'violet', livre: 'mer', t: 'La mer ne rend rien. Elle range, simplement, ce que nous avons laissé tomber.', src: 'Chapitre 4', th: 'La mer' },
  { id: 'arretez', de: 'sozo', n: 'Verset', c: 'uni', f: 'noir', num: '46', t: 'Arrêtez, et sachez que je suis Dieu.', src: 'Psaume 46.11', th: 'Le silence' },
  { id: 'pain', de: 'ruth', n: 'Réflexion', c: 'page', f: 'papier', titre: 'Le pain du mardi', p: ['Ma mère ne priait jamais debout. Elle priait en pétrissant.', 'J’ai mis vingt ans à comprendre qu’elle ne faisait pas deux choses à la fois. Elle n’en faisait qu’une.', 'Aujourd’hui, quand je ne sais plus quoi dire à Dieu, je sors la farine.'], th: 'La prière' },
  { id: 'voler', de: 'francois', n: 'Citation', c: 'mot', f: 'or', t: 'Ne nous laissons pas voler l’espérance !', src: 'Evangelii gaudium, 86', th: 'L’espérance' },
  { id: 'coeur', invite: 1, de: 'sozo', n: 'À vous', f: 'lilas', t: 'Et vous, qu’avez-vous sur le cœur ?' },
  { id: 'silence', de: 'samuel', n: 'Pensée', c: 'blocs', f: 'tilleul', t: 'On n’entre pas dans le silence. On s’y assoit.', th: 'Le silence' },
  { id: 'manguier', de: 'grace', n: 'Poème', c: 'page', f: 'brun', vers: ['J’ai planté ma peine', 'au pied du manguier.', '', 'Elle donne', 'de l’ombre.'], th: 'La peine' },
  { id: 'attention', de: 'weil', n: 'Citation', c: 'mot', f: 'papier', t: 'L’attention absolument sans mélange est prière.', src: 'La Pesanteur et la Grâce', th: 'La prière' },
  { id: 'lutter', de: 'hugo', n: 'Citation', c: 'portrait', f: 'brun', t: 'Ceux qui vivent, ce sont ceux qui luttent.', src: 'Les Châtiments', th: 'Le courage' },
  { id: 'cle', de: 'esther', n: 'Conseil', c: 'mot', f: 'tilleul', t: 'Pardonner, c’est rendre la clé.', th: 'Le pardon' },
  { id: 'crier', de: 'elie', n: 'Réflexion', c: 'blocs', f: 'prune', t: 'Dieu ne crie pas. C’est nous qui parlons fort.', th: 'Le silence' },
  { id: 'banc', de: 'samuel', n: 'Pensée', c: 'photo', im: ['foi-chapelle', '30% 50%'], t: 'Du dernier banc, on voit tout le monde prier.', th: 'La prière' },
  { id: 'page', de: 'sozo', n: 'Conseil', c: 'blocs', f: 'papier', t: 'Une page par jour. Dans un an, c’est un livre.', th: 'La lecture' },
  { id: 'courent', de: 'sozo', n: 'Verset', c: 'uni', f: 'violet', num: '40', t: 'Ils courent, et ne se lassent point.', src: 'Ésaïe 40.31', th: 'Le courage' },
  { id: 'demain', de: 'mireille', n: 'Message', c: 'blocs', f: 'lilas', t: 'J’ai gardé la dernière page pour demain. J’aime savoir qu’elle m’attend.', th: 'La lecture' },
  { id: 'foucauld', de: 'foucauld', n: 'Citation', c: 'portrait', f: 'noir', t: 'Aussitôt que je crus qu’il y avait un Dieu, je compris que je ne pouvais faire autrement que de ne vivre que pour lui.', src: 'Vatican, 2005', th: 'La foi' },
  { id: 'aimer', de: 'therese', n: 'Citation', c: 'uni', f: 'violet', t: 'Aimer, c’est tout donner, et se donner soi-même.', src: 'Poésies, 1897', th: 'L’amour' },
  { id: 'noeuds', de: 'nadia', n: 'Extrait', c: 'uni', f: 'sable', livre: 'mer', t: 'Il y a des nœuds que les doigts n’oublient pas.', src: 'Chapitre 5', th: 'La famille' },
  { id: 'raisons', de: 'pascal', n: 'Citation', c: 'uni', f: 'or', t: 'Le cœur a ses raisons, que la raison ne connaît point.', src: 'Pensées', th: 'La foi' },
  { id: 'frere', de: 'mireille', n: 'Témoignage', ex: 1, c: 'page', f: 'noir', titre: 'Un livre prêté', p: ['Je ne parlais plus à mon frère depuis quatre ans. Je lui ai envoyé un roman, sans lettre, avec une seule page cornée.', 'Il a appelé le soir même. Il avait lu la page. Puis il avait lu le livre.'], th: 'Le pardon' },
  { id: 'patience', de: 'fontaine', n: 'Citation', c: 'mot', f: 'sable', t: 'Patience et longueur de temps font plus que force ni que rage.', src: 'Le Lion et le Rat', th: 'La patience' },
];
/* le témoignage du jour : dans l'application, une vraie personne, son accord écrit et la source, ou rien */
const TEMOIN = { id: 'temoin', de: 'sozo', n: 'Témoignage du jour', c: 'photo', f: 'noir', ex: 1, im: ['lecteur-penombre', '62% 50%'], qui: 'Béatrice K.', t: 'J’avais rangé ma Bible tout en haut.', th: 'La foi', recit: ['Quand mon père est mort, j’ai posé ma Bible au-dessus de l’armoire. Je ne voulais plus la voir.', 'Trois ans ont passé. Un soir de coupure, ma fille cherchait une bougie. Elle est montée sur une chaise, et c’est le livre qu’elle a descendu.', 'Entre deux pages, il y avait un mot de mon père : « Le jour où tu ne pourras plus prier, lis seulement. »', 'J’ai lu un psaume à voix haute, dans le noir. Je n’ai pas tout compris. Mais ce livre n’est plus jamais remonté là-haut.'] };
