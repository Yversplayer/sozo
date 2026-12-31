import '../noyau/style/couverture.dart';
import 'exemples.dart';

/// Ce dont parle un texte, et « Ce qui me touche ».
/// Les sujets de la maquette, sans « La mer », et ceux que les textes d'Inspiration ont amenés.
const sujets = [
  'La foi',
  'La prière',
  'L’espérance',
  'La confiance',
  'Le pardon',
  'La guérison',
  'L’amour',
  'La gratitude',
  'La famille',
  'La peine',
  'Le silence',
  'Le repos',
  'La patience',
  'Le courage',
  'La lumière',
  'La lecture',
  'Le doute',
];

/// Un texte court ne dépasse pas ce nombre de signes.
const signesTexte = 400;

/// Un brouillon attend ; un texte « Pour moi » est fini, et personne d'autre ne le voit.
enum EtatTexte { brouillon, prive }

/// Un texte court, écrit par la personne.
class TexteAMoi {
  const TexteAMoi({required this.id, required this.texte, this.etat = EtatTexte.brouillon, this.sujet, this.livre, this.passage, this.le = 0});

  final String id, texte;
  final EtatTexte etat;
  final String? sujet, livre;

  /// La phrase du livre d'où l'on est parti.
  final String? passage;

  /// Quand on y a touché, en millisecondes. Zéro pour un exemple.
  final int le;

  /// Une phrase de livre reste une citation tant qu'on n'y change pas un mot.
  bool get cite {
    final t = texte.trim().replaceAll(RegExp(r'^«\s*|\s*»$'), '');
    return livre != null && t.isNotEmpty && (passage?.contains(t) ?? false);
  }

  static TexteAMoi? lu(Object? o) {
    if (o case {'id': final String id, 'texte': final String texte}) {
      String? mot(String k) => o[k] is String ? o[k] as String : null;
      return TexteAMoi(
        id: id,
        texte: texte,
        etat: o['etat'] == 'prive' ? EtatTexte.prive : EtatTexte.brouillon,
        sujet: mot('sujet'),
        livre: livres.containsKey(o['livre']) ? mot('livre') : null,
        passage: mot('passage'),
        le: o['le'] is int ? o['le'] as int : 0,
      );
    }
    return null;
  }

  Map<String, dynamic> get aGarder => {'id': id, 'texte': texte, 'etat': etat.name, 'sujet': sujet, 'livre': livre, 'passage': passage, 'le': le};
}

/// Ce qu'on garde en lisant : une phrase, un verset, une page.
sealed class Garde {
  const Garde(this.id);

  final String id;
}

class Passage extends Garde {
  const Passage(super.id, this.livre, this.texte, {this.photo});

  final String livre, texte;
  final Cadre? photo;
}

class Verset extends Garde {
  const Verset(super.id, this.source, this.lignes);

  final String source;
  final List<String> lignes;

  String get texte => lignes.join(' ');
}

class MarquePage extends Garde {
  const MarquePage(super.id, this.livre, this.page);

  final String livre;
  final int page;
}

typedef Lecture = ({String livre, double part, String ou, String quand});

/// Les exemples de Notes. Ils laisseront la place à ce que la personne lit et garde vraiment.
/// Même règle que dans textes.dart : une pensée claire, qui touche à la foi. Les deux passages sont ceux d'Inspiration.
const textesExemples = [
  TexteAMoi(id: 'n1', etat: EtatTexte.prive, texte: 'La foi se transmet comme une lampe : de main en main, d’une maison à l’autre.'),
  TexteAMoi(id: 'n2', etat: EtatTexte.prive, texte: 'Quand je ne sais plus prier, je dis merci. C’est déjà une prière.'),
  TexteAMoi(id: 'n3', etat: EtatTexte.prive, texte: 'Dieu ne m’a pas demandé d’être fort. Il m’a demandé de revenir.'),
];

const gardesExemples = <Garde>[
  Passage('g1', 'large', 'Dieu ne promet pas une mer calme. Il promet d’être dans la barque.', photo: Cadre('foi-soleil-mer', y: 60)),
  Verset('g2', 'Psaume 119.105', ['Ta parole est une', 'lampe à mes pieds,', 'et une lumière', 'sur mon sentier.']),
  Passage('g3', 'moissons', 'On ne guérit pas en oubliant. On guérit en laissant Dieu entrer là où ça fait mal.'),
  MarquePage('g4', 'moissons', 24),
  Verset('g5', 'Psaume 36.10', ['Par ta lumière', 'nous voyons', 'la lumière.']),
];

const enCoursExemples = <Lecture>[
  (livre: 'mer', part: .30, ou: 'Chapitre 4', quand: 'Aujourd’hui'),
  (livre: 'banc', part: .62, ou: 'Chapitre 9', quand: 'Hier'),
  (livre: 'moissons', part: .10, ou: 'Chapitre 2', quand: 'Dimanche'),
];

const terminesExemples = <Lecture>[
  (livre: 'veilleuse', part: 1, ou: '', quand: 'Novembre'),
  (livre: 'large', part: 1, ou: '', quand: 'Octobre'),
  (livre: 'jardin', part: 1, ou: '', quand: 'Août'),
];

const enregistresExemples = ['mer', 'banc', 'moissons', 'aube', 'figuier', 'pere', 'matins', 'veilleuse', 'large'];

enum TriLivres {
  recents('Récents'),
  titre('De A à Z'),
  aLire('À lire d’abord');

  const TriLivres(this.nom);

  final String nom;

  TriLivres get suivant => values[(index + 1) % values.length];
}

/// Tout ce qui est à la personne dans Notes, moins ce qu'elle a retiré.
class MesNotes {
  const MesNotes({this.exemples = true, this.textes = const [], this.retires = const {}, this.tri = TriLivres.recents});

  factory MesNotes.lu(Object? o) {
    if (o is! Map<String, dynamic>) return const MesNotes();
    return MesNotes(
      exemples: o['exemples'] != false,
      textes: [if (o['textes'] case final List<dynamic> l) ...l.map(TexteAMoi.lu).nonNulls],
      retires: {if (o['retires'] case final List<dynamic> l) ...l.whereType<String>()},
      tri: TriLivres.values.asNameMap()[o['tri']] ?? TriLivres.recents,
    );
  }

  final bool exemples;
  final List<TexteAMoi> textes;

  /// Les exemples retirés un par un : un texte, un passage, ou « encours:mer ».
  final Set<String> retires;
  final TriLivres tri;

  MesNotes avec({bool? exemples, List<TexteAMoi>? textes, Set<String>? retires, TriLivres? tri}) =>
      MesNotes(exemples: exemples ?? this.exemples, textes: textes ?? this.textes, retires: retires ?? this.retires, tri: tri ?? this.tri);

  Map<String, dynamic> get aGarder => {
    'exemples': exemples,
    'textes': [for (final t in textes) t.aGarder],
    'retires': [...retires],
    'tri': tri.name,
  };

  bool _la(String id) => exemples && !retires.contains(id);

  /// Les plus récents d'abord. Un exemple qu'on a réécrit est devenu un texte à soi.
  List<TexteAMoi> ecrits(EtatTexte etat) => [
    ...[
      for (final t in textes)
        if (t.etat == etat) t,
    ]..sort((a, b) => b.le.compareTo(a.le)),
    for (final t in textesExemples)
      if (t.etat == etat && _la(t.id) && !textes.any((x) => x.id == t.id)) t,
  ];

  List<T> gardes<T extends Garde>() => [
    for (final g in gardesExemples)
      if (g is T && _la(g.id)) g,
  ];

  List<Lecture> get enCours => [
    for (final l in enCoursExemples)
      if (_la('encours:${l.livre}')) l,
  ];
  List<Lecture> get termines => [
    for (final l in terminesExemples)
      if (_la('termines:${l.livre}')) l,
  ];
  List<Lecture> get historique => [if (exemples) ...enCoursExemples, if (exemples) ...terminesExemples];

  List<String> get enregistres {
    final l = [
      for (final id in enregistresExemples)
        if (_la('enregistres:$id')) id,
    ];
    final lus = {for (final h in historique) h.livre};
    return switch (tri) {
      TriLivres.recents => l,
      TriLivres.titre => l..sort((a, b) => livres[a]!.titre.compareTo(livres[b]!.titre)),
      TriLivres.aLire => [...l.where((x) => !lus.contains(x)), ...l.where(lus.contains)],
    };
  }

  /// Un nom qui n'a jamais servi.
  String libre(DateTime maintenant) {
    var n = maintenant.millisecondsSinceEpoch;
    while (textes.any((t) => t.id == 't$n')) {
      n++;
    }
    return 't$n';
  }

  MesNotes poser(TexteAMoi t) => avec(textes: [t, ...textes.where((x) => x.id != t.id)]);

  /// Retire un texte ou un exemple.
  MesNotes retirer(String id) => avec(textes: [...textes.where((t) => t.id != id)], retires: {...retires, id});

  /// Le remet : [t] si c'était un texte à soi.
  MesNotes remettre(String id, [TexteAMoi? t]) =>
      avec(textes: t == null || t.le == 0 ? textes : [t, ...textes.where((x) => x.id != id)], retires: {...retires}..remove(id));
}
