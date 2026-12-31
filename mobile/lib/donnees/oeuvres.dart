import 'package:flutter/widgets.dart' show Color;

import '../noyau/recherche.dart';
import '../noyau/style/couleurs.dart';
import '../noyau/style/couverture.dart';
import 'fiche.dart';
import 'manuscrit.dart';

enum Statut {
  brouillon('Brouillon', 'Brouillons', Teintes.sable),
  encours('En cours', 'En cours', Teintes.tilleul),
  terminee('Terminée', 'Terminées', Teintes.or),
  publiee('Publiée', 'Publiées', Teintes.violet);

  const Statut(this.nom, this.pluriel, this.fond);

  final String nom, pluriel;
  final Color fond;
}

enum Tri {
  recent('Les plus récentes'),
  titre('Par titre'),
  mots('Les plus longues');

  const Tri(this.nom);

  final String nom;
}

enum Place {
  archive('Archivée'),
  corbeille('Dans la corbeille');

  const Place(this.nom);

  final String nom;
}

class Oeuvre {
  const Oeuvre({
    required this.id,
    required this.titre,
    required this.genre,
    required this.statut,
    required this.age,
    required this.dessin,
    required this.chapitres,
    this.ouvert = 0,
    this.objectif = 0,
    this.debut = '',
    this.le,
    this.reglee,
  });

  final String id, titre, genre;
  final Statut statut;
  final DessinCouverture dessin;

  /// Les chapitres : leur titre et leur nombre de mots.
  final List<(String, int)> chapitres;

  /// Le chapitre où l'on s'est arrêté, et comment il commence.
  final int ouvert;
  final String debut;

  /// Le nombre de mots visé. Zéro : aucun but.
  final int objectif;

  /// Depuis quand un exemple n'a pas bougé. Une vraie œuvre porte sa date.
  final Duration age;
  final DateTime? le;

  /// Sa fiche, si on l'a créée ou modifiée.
  final Fiche? reglee;
  Fiche get fiche => reglee ?? Fiche(titre: titre, genre: genre);

  int get mots => chapitres.fold(0, (s, c) => s + c.$2);
  DateTime depuis(DateTime maintenant) => le ?? maintenant.subtract(age);

  Oeuvre avec({
    String? id,
    String? titre,
    String? genre,
    Statut? statut,
    DessinCouverture? dessin,
    List<(String, int)>? chapitres,
    int? ouvert,
    String? debut,
    DateTime? le,
    Fiche? reglee,
  }) => Oeuvre(
    id: id ?? this.id,
    titre: titre ?? this.titre,
    genre: genre ?? this.genre,
    statut: statut ?? this.statut,
    age: age,
    dessin: dessin ?? this.dessin,
    chapitres: chapitres ?? this.chapitres,
    ouvert: ouvert ?? this.ouvert,
    objectif: objectif,
    debut: debut ?? this.debut,
    le: le ?? this.le,
    reglee: reglee ?? this.reglee,
  );
}

/// Ce qu'on a fait de ses œuvres, gardé sur le téléphone.
class MesOeuvres {
  const MesOeuvres({
    this.neuves = const [],
    this.fiches = const {},
    this.brouillon = const Fiche(),
    this.copies = const [],
    this.rangees = const {},
    this.retirees = const {},
    this.tri = Tri.recent,
    this.exemples = true,
    this.manuscrits = const {},
    this.enEcriture,
  });

  /// Relit ce qui était gardé. Ce qui est abîmé est laissé de côté, le reste revient.
  factory MesOeuvres.lu(Object? m) {
    if (m is! Map<String, dynamic>) return const MesOeuvres();
    final fiches = {
      if (m['fiches'] case final Map<String, dynamic> f)
        for (final MapEntry(:key, :value) in f.entries)
          if (value case {'fiche': final Map<String, dynamic> fiche, 'le': final int le}) key: (fiche: Fiche.lue(fiche), le: le),
    };
    return MesOeuvres(
      neuves: [
        if (m['neuves'] case final List<dynamic> l)
          for (final id in l.whereType<String>())
            if (fiches.containsKey(id)) id,
      ],
      fiches: fiches,
      brouillon: switch (m['brouillon']) {
        final Map<String, dynamic> b => Fiche.lue(b),
        _ => const Fiche(),
      },
      copies: [
        if (m['copies'] case final List<dynamic> l)
          for (final c in l)
            if (c case {'id': final String id, 'de': final String de, 'titre': final String titre, 'le': final int le})
              if (exemplesOeuvres.any((o) => o.id == de)) (id: id, de: de, titre: titre, le: le),
      ],
      rangees: {
        if (m['rangees'] case final Map<String, dynamic> r)
          for (final MapEntry(:key, :value) in r.entries) key: ?Place.values.asNameMap()[value],
      },
      retirees: {if (m['retirees'] case final List<dynamic> l) ...l.whereType<String>()},
      tri: Tri.values.asNameMap()[m['tri']] ?? Tri.recent,
      exemples: m['exemples'] != false,
      manuscrits: {
        if (m['manuscrits'] case final Map<String, dynamic> l)
          for (final MapEntry(:key, :value) in l.entries) key: ?Manuscrit.lu(value),
      },
      enEcriture: switch (m['enEcriture']) {
        {'id': final String id, 'le': final int le} => (id: id, le: le),
        _ => null,
      },
    );
  }

  /// Les œuvres créées ici, la plus récente d'abord. Leur fiche est dans [fiches].
  final List<String> neuves;

  /// Les fiches remplies, et quand on y a touché : les œuvres créées, et celles qu'on a modifiées.
  final Map<String, ({Fiche fiche, int le})> fiches;

  /// La nouvelle œuvre qu'on n'a pas encore créée : elle attend qu'on revienne.
  final Fiche brouillon;

  /// Les copies des exemples, la plus récente d'abord. [de] est l'œuvre d'origine.
  final List<({String id, String de, String titre, int le})> copies;
  final Map<String, Place> rangees;

  /// Des œuvres qui étaient publiées, et ne le sont plus.
  final Set<String> retirees;
  final Tri tri;

  /// Les œuvres d'exemple sont montrées.
  final bool exemples;

  /// Les chapitres des œuvres où l'on a écrit. Leurs textes sont dans des fichiers à part.
  final Map<String, Manuscrit> manuscrits;

  /// L'œuvre ouverte en ce moment, et la dernière fois qu'on y était : si le téléphone ferme l'application, on y revient.
  final ({String id, int le})? enEcriture;

  MesOeuvres avec({
    List<String>? neuves,
    Map<String, ({Fiche fiche, int le})>? fiches,
    Fiche? brouillon,
    List<({String id, String de, String titre, int le})>? copies,
    Map<String, Place>? rangees,
    Set<String>? retirees,
    Tri? tri,
    bool? exemples,
    Map<String, Manuscrit>? manuscrits,
    ({String id, int le})? Function()? enEcriture,
  }) => MesOeuvres(
    neuves: neuves ?? this.neuves,
    fiches: fiches ?? this.fiches,
    brouillon: brouillon ?? this.brouillon,
    copies: copies ?? this.copies,
    rangees: rangees ?? this.rangees,
    retirees: retirees ?? this.retirees,
    tri: tri ?? this.tri,
    exemples: exemples ?? this.exemples,
    manuscrits: manuscrits ?? this.manuscrits,
    enEcriture: enEcriture == null ? this.enEcriture : enEcriture(),
  );

  Map<String, dynamic> get aGarder => {
    'neuves': neuves,
    'fiches': {
      for (final MapEntry(:key, :value) in fiches.entries) key: {'fiche': value.fiche.aGarder, 'le': value.le},
    },
    'brouillon': brouillon.aGarder,
    'copies': [
      for (final c in copies) {'id': c.id, 'de': c.de, 'titre': c.titre, 'le': c.le},
    ],
    'rangees': {for (final MapEntry(:key, :value) in rangees.entries) key: value.name},
    'retirees': [...retirees],
    'tri': tri.name,
    'exemples': exemples,
    'manuscrits': {for (final MapEntry(:key, :value) in manuscrits.entries) key: value.aGarder},
    if (enEcriture case final e?) 'enEcriture': {'id': e.id, 'le': e.le},
  };

  static Oeuvre _de(String id) => exemplesOeuvres.firstWhere((o) => o.id == id);

  /// L'exemple d'où vient une œuvre. Aucun pour celles qu'on a créées.
  Oeuvre? origine(String id) {
    final de = copies.where((c) => c.id == id).firstOrNull?.de ?? id;
    return exemplesOeuvres.where((o) => o.id == de).firstOrNull;
  }

  static DateTime _date(int le) => DateTime.fromMillisecondsSinceEpoch(le);

  Oeuvre _neuve(String id) {
    final (:fiche, :le) = fiches[id]!;
    return Oeuvre(
      id: id,
      titre: fiche.titreDit,
      genre: fiche.genre,
      statut: Statut.brouillon,
      age: Duration.zero,
      dessin: fiche.dessin(),
      chapitres: const [('', 0)],
      le: _date(le),
      reglee: fiche,
    );
  }

  /// Une œuvre d'exemple, avec ce qu'on a changé dans sa fiche.
  Oeuvre _modifiee(Oeuvre o) {
    final f = fiches[o.id];
    if (f == null) return o;
    final de = origine(o.id)!;
    return o.avec(titre: f.fiche.titreDit, genre: f.fiche.genre, dessin: f.fiche.dessin(de.titre, de.dessin), le: _date(f.le), reglee: f.fiche);
  }

  /// Une œuvre avec ce qu'on y a vraiment écrit.
  Oeuvre _ecrite(Oeuvre o) {
    final m = manuscrits[o.id];
    if (m == null) return o;
    final le = m.le == 0 ? o.le : _date(m.le);
    return o.avec(
      chapitres: [for (final c in m.chapitres) (c.titre, c.mots)],
      ouvert: m.rang,
      debut: m.ici.debut,
      statut: o.statut == Statut.brouillon && m.le > 0 && m.mots > 0 ? Statut.encours : null,
      le: le != null && (o.le == null || le.isAfter(o.le!)) ? le : null,
    );
  }

  /// Les chapitres d'une œuvre. Un exemple prête les siens, marqués comme tels.
  Manuscrit? manuscritDe(String id) {
    if (manuscrits[id] case final m?) return m;
    final o = _toutes.where((o) => o.id == id).firstOrNull;
    if (o == null) return null;
    final chapitres = [
      for (final (i, (titre, mots)) in o.chapitres.indexed)
        Chapitre(id: 'k${i + 1}', titre: titre, mots: mots, debut: i == o.ouvert ? o.debut : '', exemple: mots > 0),
    ];
    return Manuscrit(chapitres: chapitres, ouvert: chapitres[o.ouvert].id, le: 0);
  }

  Oeuvre? oeuvre(String id) => _toutes.where((o) => o.id == id).firstOrNull;

  /// Change les chapitres d'une œuvre. [quand] : seulement si on y a touché, pas si on les regarde.
  MesOeuvres ecrire(String id, Manuscrit Function(Manuscrit) f, [DateTime? quand]) {
    final m = manuscritDe(id);
    if (m == null) return this;
    final n = f(m);
    return avec(
      manuscrits: {
        ...manuscrits,
        id: quand == null ? n : n.avec(le: quand.millisecondsSinceEpoch),
      },
    );
  }

  List<Oeuvre> get _toutes => [for (final o in _sansTextes) _ecrite(o)];
  List<Oeuvre> get _sansTextes => [
    for (final id in neuves) _neuve(id),
    for (final c in copies)
      _modifiee(_de(c.de).avec(id: c.id, titre: c.titre, statut: _de(c.de).mots > 0 ? Statut.encours : Statut.brouillon, le: _date(c.le))),
    if (exemples)
      for (final o in exemplesOeuvres) _modifiee(retirees.contains(o.id) ? o.avec(statut: Statut.terminee) : o),
  ];

  List<Oeuvre> get visibles => [
    for (final o in _toutes)
      if (!rangees.containsKey(o.id)) o,
  ];
  List<Oeuvre> get misesDeCote => [
    for (final o in _toutes)
      if (rangees.containsKey(o.id)) o,
  ];

  /// La liste de l'écran : un statut, ou toutes, dans l'ordre choisi.
  List<Oeuvre> liste(Statut? filtre, DateTime maintenant) {
    final l = [
      for (final o in visibles)
        if (filtre == null || o.statut == filtre) o,
    ];
    return l..sort(
      (a, b) => switch (tri) {
        // L'âge d'un exemple est inventé : il ne passe jamais devant une œuvre qu'on a vraiment touchée.
        Tri.recent when (a.le == null) != (b.le == null) => a.le == null ? 1 : -1,
        Tri.recent => b.depuis(maintenant).compareTo(a.depuis(maintenant)),
        Tri.titre => plier(a.titre).$1.compareTo(plier(b.titre).$1),
        Tri.mots => b.mots - a.mots,
      },
    );
  }

  /// Le nom que prendra la prochaine œuvre.
  String suivante(DateTime maintenant) => _libre(maintenant.millisecondsSinceEpoch);

  /// Les textes, eux, se copient à part : voir [EtatNotifier.dupliquer].
  MesOeuvres copier(Oeuvre o, DateTime maintenant) {
    final le = maintenant.millisecondsSinceEpoch, id = _libre(le), titre = '${o.titre} (copie)', de = origine(o.id);
    final fiches = o.reglee == null ? this.fiches : {...this.fiches, id: (fiche: o.reglee!.avec(titre: titre), le: le)};
    final manuscrits = {...this.manuscrits, id: ?this.manuscrits[o.id]?.avec(retires: const [])};
    if (de == null) return avec(neuves: [id, ...neuves], fiches: fiches, manuscrits: manuscrits);
    return avec(copies: [(id: id, de: de.id, titre: titre, le: le), ...copies], fiches: fiches, manuscrits: manuscrits);
  }

  /// Un nom qui n'a jamais servi.
  String _libre(int n) {
    while (neuves.contains('c$n') || copies.any((c) => c.id == 'c$n')) {
      n++;
    }
    return 'c$n';
  }

  /// Crée l'œuvre, en haut de la liste. La fiche suivante repart vide, avec le même nom de plume.
  MesOeuvres creer(Fiche f, DateTime maintenant) {
    final le = maintenant.millisecondsSinceEpoch, id = _libre(le);
    return avec(
      neuves: [id, ...neuves],
      fiches: {...fiches, id: (fiche: f, le: le)},
      brouillon: Fiche(plume: f.plume),
    );
  }

  MesOeuvres modifier(String id, Fiche f, DateTime maintenant) => avec(fiches: {...fiches, id: (fiche: f, le: maintenant.millisecondsSinceEpoch)});

  /// Les photos encore posées sur une couverture. Les autres peuvent partir du téléphone.
  List<String> get photosPosees => [
    for (final f in [brouillon, for (final x in fiches.values) x.fiche]) ?f.fond?.mienne,
  ];

  MesOeuvres ranger(String id, Place p) => avec(rangees: {...rangees, id: p});
  MesOeuvres remettre(String id) => avec(rangees: {...rangees}..remove(id));
  MesOeuvres retirer(String id) => avec(retirees: {...retirees, id});
  MesOeuvres republier(String id) => avec(retirees: {...retirees}..remove(id));
}

/// 48 210 : l'espace étroit du français, qui ne se coupe pas.
String nombre(int n) => '$n'.replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => '\u202F');
String motsDe(int n) => '${nombre(n)} ${n > 1 ? 'mots' : 'mot'}';

const _mois = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];

/// Quand on y a touché pour la dernière fois, en peu de mots.
String quandDe(DateTime d, DateTime maintenant) {
  final m = maintenant.difference(d).inMinutes;
  if (m < 1) return 'À l’instant';
  if (m < 60) return 'Il y a $m min';
  final jours = DateTime.utc(maintenant.year, maintenant.month, maintenant.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  if (jours < 1) return 'Aujourd’hui';
  if (jours < 2) return 'Hier';
  return '${d.day == 1 ? '1er' : d.day} ${_mois[d.month - 1]}${d.year == maintenant.year || jours < 90 ? '' : ' ${d.year}'}';
}

/// Où un mot se trouve : dans le titre d'une œuvre, ou dans un chapitre.
typedef Trouvaille = ({Oeuvre oeuvre, String ou, int? rang, Extrait texte});

/// À partir de deux lettres. Les titres, les chapitres et ce qui est écrit dedans.
/// [textes] : ce qu'on a écrit, rangé par œuvre puis par rang de chapitre. Sans lui, on ne cherche que dans les premières lignes.
List<Trouvaille> chercher(List<Oeuvre> oeuvres, String mot, [Map<String, Map<int, String>> textes = const {}]) => [
  if (plier(mot.trim()).$1.length > 1)
    for (final o in oeuvres) ...[
      if (extrait(o.titre, mot) case final e?) (oeuvre: o, ou: 'Œuvre', rang: null, texte: e),
      for (final (i, (titre, _)) in o.chapitres.indexed)
        if (extrait(titre, mot) ?? extrait(textes[o.id]?[i] ?? (i == o.ouvert ? o.debut : ''), mot) case final e?)
          (oeuvre: o, ou: '${o.titre}, chapitre ${i + 1}', rang: i, texte: e),
    ],
];

/// Les œuvres d'exemple, inventées pour la maquette. L'écran le dit, et on peut les retirer.
const exemplesOeuvres = <Oeuvre>[
  Oeuvre(
    id: 'lampes',
    titre: 'La maison aux lampes',
    genre: 'Récit',
    statut: Statut.encours,
    age: Duration(minutes: 5),
    objectif: 60000,
    ouvert: 2,
    dessin: DessinCouverture(['La maison', 'aux', 'lampes'], 20.5, 'couv-fenetre-rouge', x: 60, y: 20, fond: Teintes.violet, haut: .47, clair: true),
    debut: 'Personne n’avait touché à la lampe depuis l’hiver. Elle brûlait encore, toute petite, au bout du couloir. Ma grand-mère disait qu’une maison se souvient.',
    chapitres: [
      ('Avant la pluie', 3980),
      ('Le trousseau de clés', 4310),
      ('La lampe du palier', 1248),
      ('Ceux d’en bas', 2904),
      ('', 0),
      ('La chambre du fond', 5120),
      ('Le puits', 4980),
      ('Une lettre sans nom', 5640),
      ('La porte bleue', 4412),
      ('Les voisins', 5236),
      ('Avant de partir', 5018),
      ('La maison se souvient', 5362),
    ],
  ),
  Oeuvre(
    id: 'aube',
    titre: 'Avant l’aube',
    genre: 'Poésie',
    statut: Statut.publiee,
    age: Duration(days: 1),
    ouvert: 7,
    dessin: DessinCouverture(['Avant', 'l’aube'], 28, 'hero-crepuscule', x: 22, voile: .30, clair: true),
    debut: 'La nuit a posé ses chaussures devant la porte. Elle ne part pas. Elle attend que quelqu’un allume.',
    chapitres: [
      ('Cinq heures', 610),
      ('La vaisselle', 720),
      ('Un coq, très loin', 640),
      ('Les draps', 705),
      ('Le premier bus', 830),
      ('Café noir', 690),
      ('La clé', 745),
      ('Avant l’aube', 880),
      ('Jour', 660),
    ],
  ),
  Oeuvre(
    id: 'fleuve',
    titre: 'Le fleuve sait',
    genre: 'Poésie',
    statut: Statut.encours,
    age: Duration(days: 12),
    ouvert: 2,
    dessin: DessinCouverture(['Le fleuve', 'sait'], 23.5, 'couv-marais', x: 92, voile: .30, clair: true),
    debut: 'Le fleuve n’a jamais répondu à personne. Il fait mieux : il passe, et l’on se tait avec lui.',
    chapitres: [('La rive', 1204), ('La pirogue', 1310), ('Ce que dit l’eau', 1422), ('Le gué', 1182)],
  ),
  Oeuvre(
    id: 'tamarin',
    titre: 'L’ombre du tamarin',
    genre: 'Conte',
    statut: Statut.terminee,
    age: Duration(days: 28),
    ouvert: 3,
    dessin: DessinCouverture(['L’ombre', 'du', 'tamarin'], 24, 'couv-silhouette', x: 18, clair: true, enBas: true),
    debut: 'Le vieux disait que l’arbre avait commencé par avoir peur. Toutes les graines ont peur. C’est pour cela qu’elles se cachent.',
    chapitres: [('Le vieux', 2210), ('L’ombre', 2480), ('Le jour du marché', 2390), ('La graine', 2230)],
  ),
  Oeuvre(
    id: 'lettres',
    titre: 'Huit lettres à Judith',
    genre: 'Témoignage',
    statut: Statut.brouillon,
    age: Duration(days: 39),
    ouvert: 7,
    dessin: DessinCouverture(['Huit', 'lettres', 'à Judith'], 23, 'couv-eventail', x: 20, fond: Teintes.or, haut: .45),
    debut: 'Judith, voici la dernière. J’ai longtemps cru que je t’écrivais pour te dire des choses. Je t’écrivais pour ne pas les perdre.',
    chapitres: [
      ('Première lettre', 1610),
      ('Deuxième lettre', 1580),
      ('Troisième lettre', 1640),
      ('Quatrième lettre', 1590),
      ('Cinquième lettre', 1620),
      ('Sixième lettre', 1655),
      ('Septième lettre', 1600),
      ('Huitième lettre', 1610),
    ],
  ),
  Oeuvre(
    id: 'dimanches',
    titre: 'Petits dimanches',
    genre: 'Recueil',
    statut: Statut.brouillon,
    age: Duration(days: 51),
    ouvert: 2,
    dessin: DessinCouverture(['Petits', 'dimanches'], 20.5, 'foi-porte-eglise', x: 74, voile: .30, clair: true),
    debut: 'Le troisième dimanche, il a plu sur les chaises de l’église. On a chanté debout, et personne n’a trouvé cela triste.',
    chapitres: [('Janvier', 1120), ('Février', 1080), ('Mars', 1070)],
  ),
  Oeuvre(
    id: 'lowa',
    titre: 'Minuit, rue Lowa',
    genre: 'Récit',
    statut: Statut.brouillon,
    age: Duration(days: 59),
    dessin: DessinCouverture(['Minuit,', 'rue Lowa'], 24, 'couv-cafe-nuit', x: 68, voile: .30, clair: true),
    debut: 'À minuit, rue Lowa, il ne reste que le vendeur d’œufs et son réchaud. Il dit que la ville parle mieux quand elle chuchote.',
    chapitres: [('Minuit', 2140)],
  ),
];
