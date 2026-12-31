import '../noyau/style/affiche.dart';
import '../noyau/style/couverture.dart';

/// Les personnes et les textes d'exemple. Ils laisseront la place à ceux du serveur.
/// La règle, donnée par le propriétaire le 30/12/2026 : une pensée qui inspire et qui touche à la foi,
/// comprise dès la première lecture, sans avoir à deviner le ton. Une image seule ne suffit pas.
/// Auteurs, pensées et récits : écrits pour l'essai. Versets : Louis Segond 1910, comparés à app/bible par un essai.
/// Citations : relues à la source. Portraits : domaine public. Voir CREDITS.md.
class Personne {
  const Personne(this.nom, {this.photo, this.plume = Rang.aucun, this.qui});

  final String nom;
  final Cadre? photo;
  final Rang plume;

  /// Pour une figure connue, sans compte : qui elle était.
  final String? qui;
}

enum Rang { aucun, plume, or }

const gens = <String, Personne>{
  'sozo': Personne('SŌZŌ'),
  'nadia': Personne('Nadia Kasongo', photo: Cadre('portrait-boucles', y: 26), plume: Rang.or),
  'ruth': Personne('Ruth Mbuyi', photo: Cadre('portrait-sourire', y: 22), plume: Rang.or),
  'samuel': Personne('Samuel Ilunga', photo: Cadre('portrait-bureau', y: 34), plume: Rang.plume),
  'esther': Personne('Esther Lukusa', photo: Cadre('lectrice-fleurs', y: 30), plume: Rang.plume),
  'joel': Personne('Joël Tshibangu', photo: Cadre('pere-enfant', y: 40), plume: Rang.plume),
  'elie': Personne('Élie Kabongo', photo: Cadre('portrait-couloir', y: 26), plume: Rang.plume),
  'grace': Personne('Grâce Nsimba', plume: Rang.plume),
  'david': Personne('David Mukendi', plume: Rang.plume),
  'mireille': Personne('Mireille T.'),
  'augustin': Personne('Saint Augustin', photo: Cadre('portrait-augustin', x: 78, y: 18), qui: 'Évêque et théologien'),
  'hugo': Personne('Victor Hugo', photo: Cadre('portrait-hugo', y: 14), qui: 'Écrivain'),
  'foucauld': Personne('Charles de Foucauld', photo: Cadre('portrait-foucauld', y: 12), qui: 'Prêtre et ermite'),
  'francois': Personne('Pape François', qui: 'Pape'),
  'therese': Personne('Thérèse de Lisieux', qui: 'Carmélite'),
  'pascal': Personne('Blaise Pascal', qui: 'Philosophe et savant'),
};

/// Le verset du jour. Il est aussi sur l'accueil.
const pensee = TexteCourt(
  id: 'pensee',
  de: 'sozo',
  genre: 'Pensée du jour',
  mise: Mise.uni,
  ton: Ton.tilleul,
  texte: 'Ta parole est une lampe à mes pieds',
  source: 'Psaume 119.105',
  numero: '119',
  sujet: 'La lumière',
);

/// Le témoignage du jour. Dans la vraie application : une vraie personne, son accord écrit et la source, ou rien.
const temoin = TexteCourt(
  id: 'temoin',
  de: 'sozo',
  genre: 'Témoignage du jour',
  mise: Mise.photo,
  ton: Ton.noir,
  texte: 'Je ne priais plus. Un mot de mon père m’a ramenée à Dieu.',
  photo: Cadre('lecteur-penombre', x: 62),
  exemple: true,
  qui: 'Béatrice K.',
  recit: [
    'Quand mon père est mort, j’ai posé ma Bible au-dessus de l’armoire. Je ne voulais plus prier.',
    'Trois ans ont passé. Un soir de coupure, ma fille cherchait une bougie. Elle est montée sur une chaise, et c’est le livre qu’elle a descendu.',
    'Entre deux pages, il y avait un mot de mon père : « Le jour où tu ne pourras plus prier, lis seulement. »',
    'J’ai lu un psaume à voix haute, dans le noir. Je n’ai pas tout compris, mais je n’étais plus seule. Depuis ce soir-là, je prie de nouveau.',
  ],
);

const publications = [
  TexteCourt(
    id: 'main',
    de: 'joel',
    genre: 'Pensée',
    mise: Mise.mot,
    ton: Ton.prune,
    texte: 'La foi n’efface pas la nuit. Dans la nuit, elle nous donne la main.',
    sujet: 'Le doute',
  ),
  TexteCourt(
    id: 'inquiet',
    de: 'augustin',
    genre: 'Citation',
    mise: Mise.portrait,
    ton: Ton.lilas,
    texte: 'Vous nous avez faits pour vous, et notre cœur est inquiet jusqu’à ce qu’il repose en vous.',
    sujet: 'La foi',
    source: 'Les Confessions, I, 1',
  ),
  TexteCourt(
    id: 'retard',
    de: 'david',
    genre: 'Pensée',
    mise: Mise.blocs,
    ton: Ton.sable,
    texte: 'Dieu n’est pas en retard. C’est nous qui sommes pressés.',
    sujet: 'La patience',
  ),
  TexteCourt(
    id: 'matin',
    de: 'esther',
    genre: 'Pensée',
    mise: Mise.photo,
    ton: Ton.noir,
    texte: 'Ce matin encore, Dieu m’a donné un jour que je n’avais pas demandé.',
    sujet: 'La gratitude',
    photo: Cadre('trail-fenetre', y: 74),
  ),
  TexteCourt(
    id: 'guerir',
    de: 'ruth',
    genre: 'Extrait',
    mise: Mise.uni,
    ton: Ton.violet,
    texte: 'On ne guérit pas en oubliant. On guérit en laissant Dieu entrer là où ça fait mal.',
    sujet: 'La guérison',
    source: 'Chapitre 3',
    livre: 'moissons',
  ),
  TexteCourt(
    id: 'arretez',
    de: 'sozo',
    genre: 'Verset',
    mise: Mise.uni,
    ton: Ton.noir,
    texte: 'Arrêtez, et sachez que je suis Dieu.',
    sujet: 'Le silence',
    source: 'Psaume 46.11',
    numero: '46',
  ),
  TexteCourt(
    id: 'pain',
    de: 'grace',
    genre: 'Réflexion',
    mise: Mise.page,
    ton: Ton.creme,
    titre: 'Prier avec les mains',
    paragraphes: [
      'Ma mère ne priait jamais à genoux. Elle priait en pétrissant le pain.',
      'Il m’a fallu vingt ans pour comprendre : quand on travaille avec amour, les mains prient aussi.',
      'Aujourd’hui, quand je n’ai plus de mots pour Dieu, je fais du pain pour quelqu’un.',
    ],
    sujet: 'La prière',
  ),
  TexteCourt(
    id: 'voler',
    de: 'francois',
    genre: 'Citation',
    mise: Mise.mot,
    ton: Ton.or,
    texte: 'Ne nous laissons pas voler l’espérance !',
    sujet: 'L’espérance',
    source: 'Evangelii gaudium, 86',
  ),
  TexteCourt(id: 'coeur', de: 'sozo', genre: 'À vous', mise: Mise.uni, ton: Ton.lilas, texte: 'Et vous, qu’avez-vous sur le cœur ?', invite: true),
  TexteCourt(
    id: 'paix',
    de: 'samuel',
    genre: 'Pensée',
    mise: Mise.blocs,
    ton: Ton.tilleul,
    texte: 'Dieu ne répond pas toujours par des mots. Parfois, il répond par la paix.',
    sujet: 'La prière',
  ),
  TexteCourt(
    id: 'portee',
    de: 'grace',
    genre: 'Poème',
    mise: Mise.page,
    ton: Ton.brun,
    vers: ['J’ai porté ma peine seule,', 'et mes bras ont plié.', '', 'Je l’ai confiée à Dieu,', 'et c’est lui', 'qui m’a portée.'],
    sujet: 'La peine',
  ),
  TexteCourt(
    id: 'priere',
    de: 'therese',
    genre: 'Citation',
    mise: Mise.uni,
    ton: Ton.creme,
    texte: 'Pour moi, la prière c’est un élan du cœur, c’est un simple regard jeté vers le ciel…',
    sujet: 'La prière',
    source: 'Histoire d’une âme',
  ),
  TexteCourt(
    id: 'genoux',
    de: 'hugo',
    genre: 'Citation',
    mise: Mise.portrait,
    ton: Ton.brun,
    texte: 'Il y a des moments où, quelle que soit l’attitude du corps, l’âme est à genoux.',
    sujet: 'La prière',
    source: 'Les Misérables',
  ),
  TexteCourt(
    id: 'pardon',
    de: 'nadia',
    genre: 'Pensée',
    mise: Mise.uni,
    ton: Ton.tilleul,
    texte: 'Pardonner, c’est confier sa blessure à Dieu.',
    sujet: 'Le pardon',
  ),
  TexteCourt(
    id: 'toutbas',
    de: 'elie',
    genre: 'Réflexion',
    mise: Mise.blocs,
    ton: Ton.prune,
    texte: 'Dieu parle tout bas. Pour l’entendre, il faut faire silence.',
    sujet: 'Le silence',
  ),
  TexteCourt(
    id: 'eglise',
    de: 'samuel',
    genre: 'Pensée',
    mise: Mise.photo,
    ton: Ton.noir,
    texte: 'J’ai pleuré au fond de l’église. Personne ne m’a vu, sauf Dieu.',
    sujet: 'La peine',
    photo: Cadre('foi-chapelle', x: 30),
  ),
  TexteCourt(
    id: 'verset',
    de: 'sozo',
    genre: 'Conseil',
    mise: Mise.blocs,
    ton: Ton.creme,
    texte: 'Un verset chaque matin. C’est peu, et cela change toute une journée.',
    sujet: 'La lecture',
  ),
  TexteCourt(
    id: 'force',
    de: 'sozo',
    genre: 'Verset',
    mise: Mise.uni,
    ton: Ton.violet,
    texte: 'Ceux qui se confient en l’Éternel renouvellent leur force.',
    sujet: 'Le courage',
    source: 'Ésaïe 40.31',
    numero: '40',
  ),
  TexteCourt(
    id: 'tient',
    de: 'mireille',
    genre: 'Message',
    mise: Mise.blocs,
    ton: Ton.lilas,
    texte: 'On me demande comment je tiens. Je ne tiens pas : Dieu me tient.',
    sujet: 'Le courage',
    exemple: true,
  ),
  TexteCourt(
    id: 'foucauld',
    de: 'foucauld',
    genre: 'Citation',
    mise: Mise.portrait,
    ton: Ton.noir,
    texte: 'Aussitôt que je crus qu’il y avait un Dieu, je compris que je ne pouvais faire autrement que de ne vivre que pour lui.',
    sujet: 'La foi',
    source: 'Vatican, 2005',
  ),
  TexteCourt(
    id: 'aimer',
    de: 'therese',
    genre: 'Citation',
    mise: Mise.uni,
    ton: Ton.violet,
    texte: 'Aimer, c’est tout donner, et se donner soi-même.',
    sujet: 'L’amour',
    source: 'Poésies, 1897',
  ),
  TexteCourt(
    id: 'barque',
    de: 'david',
    genre: 'Extrait',
    mise: Mise.uni,
    ton: Ton.sable,
    texte: 'Dieu ne promet pas une mer calme. Il promet d’être dans la barque.',
    sujet: 'La confiance',
    source: 'Chapitre 1',
    livre: 'large',
  ),
  TexteCourt(
    id: 'sentir',
    de: 'pascal',
    genre: 'Citation',
    mise: Mise.uni,
    ton: Ton.or,
    texte: 'C’est le cœur qui sent Dieu, et non la raison.',
    sujet: 'La foi',
    source: 'Pensées',
  ),
  TexteCourt(
    id: 'frere',
    de: 'mireille',
    genre: 'Témoignage',
    mise: Mise.page,
    ton: Ton.noir,
    titre: 'Le premier pas',
    paragraphes: [
      'Mon frère et moi ne nous parlions plus depuis quatre ans. Chaque soir, je demandais à Dieu qu’il m’appelle.',
      'Un soir, j’ai compris que Dieu attendait que ce soit moi. J’ai appelé. Mon frère a décroché en pleurant.',
    ],
    sujet: 'Le pardon',
    exemple: true,
  ),
  TexteCourt(
    id: 'repos',
    de: 'sozo',
    genre: 'Verset',
    mise: Mise.uni,
    ton: Ton.sable,
    texte: 'Venez à moi, vous tous qui êtes fatigués et chargés, et je vous donnerai du repos.',
    sujet: 'Le repos',
    source: 'Matthieu 11.28',
    numero: '11',
  ),
];

/// Les cinq petites affiches de l'accueil.
const quelquesMots = ['pardon', 'paix', 'matin', 'barque', 'main'];

TexteCourt texteDe(String id) => [pensee, temoin, ...publications].firstWhere((p) => p.id == id);
