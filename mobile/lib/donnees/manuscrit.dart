import 'dart:convert';
import 'dart:math';

/// Le texte seul d'un chapitre gardé : pour chercher, ou pour tout télécharger.
String texteBrut(String json) => [
  for (final o in jsonDecode(json) as List<dynamic>)
    if (o case {'insert': final String t}) t,
].join();

/// Les mots d'un texte : ce qui est entre deux espaces et contient au moins une lettre ou un chiffre. « l'eau » compte pour un.
int compterMots(String t) {
  var n = 0, dedans = false;
  for (var i = 0; i < t.length; i++) {
    final c = t.codeUnitAt(i);
    if (c <= 0x20 || c == 0xA0 || c == 0x202F || c == 0x2009 || c == 0xFFFC) {
      dedans = false;
    } else if (!dedans && _lettre(c)) {
      dedans = true;
      n++;
    }
  }
  return n;
}

bool _lettre(int c) => switch (c) {
  < 0x30 => false,
  <= 0x39 => true,
  < 0x41 => false,
  <= 0x5A => true,
  < 0x61 => false,
  <= 0x7A => true,
  // Après l'alphabet simple : tout, sauf les signes « ° », « × », les tirets, les guillemets et les points de suspension.
  < 0xC0 => c == 0xAA || c == 0xB5 || c == 0xBA,
  0xD7 || 0xF7 => false,
  >= 0x2000 && <= 0x2BFF => false,
  _ => true,
};

/// Un chapitre dans la liste : le texte lui-même est dans son fichier.
class Chapitre {
  const Chapitre({required this.id, this.titre = '', this.mots = 0, this.debut = '', this.curseur = 0, this.exemple = false});

  static Chapitre? lu(Object? m) => switch (m) {
    {'id': final String id} when RegExp(r'^\w+$').hasMatch(id) => Chapitre(
      id: id,
      titre: m['titre'] is String ? m['titre'] as String : '',
      mots: m['mots'] is int ? max(0, m['mots'] as int) : 0,
      debut: m['debut'] is String ? m['debut'] as String : '',
      curseur: m['curseur'] is int ? max(0, m['curseur'] as int) : 0,
      exemple: m['exemple'] == true,
    ),
    _ => null,
  };

  final String id, titre;
  final int mots;

  /// Ses premières lignes, pour les listes.
  final String debut;

  /// Là où l'on écrivait.
  final int curseur;

  /// Un chapitre d'exemple où l'on n'a pas encore écrit : il n'a pas de fichier.
  final bool exemple;

  String get titreDit => titre.isEmpty ? 'Sans titre' : titre;

  Chapitre avec({String? titre, int? mots, String? debut, int? curseur, bool? exemple}) => Chapitre(
    id: id,
    titre: titre ?? this.titre,
    mots: mots ?? this.mots,
    debut: debut ?? this.debut,
    curseur: curseur ?? this.curseur,
    exemple: exemple ?? this.exemple,
  );

  Map<String, dynamic> get aGarder => {'id': id, 'titre': titre, 'mots': mots, 'debut': debut, 'curseur': curseur, if (exemple) 'exemple': true};
}

/// Les chapitres d'une œuvre, dans l'ordre. Il y en a toujours au moins un.
class Manuscrit {
  const Manuscrit({required this.chapitres, required this.ouvert, required this.le, this.retires = const []});

  static Manuscrit? lu(Object? m) {
    if (m is! Map<String, dynamic>) return null;
    List<Chapitre> liste(Object? l) => [
      if (l is List)
        for (final c in l) ?Chapitre.lu(c),
    ];
    final chapitres = liste(m['chapitres']);
    if (chapitres.isEmpty) return null;
    return Manuscrit(
      chapitres: chapitres,
      ouvert: chapitres.any((c) => c.id == m['ouvert']) ? m['ouvert'] as String : chapitres.first.id,
      le: m['le'] is int ? m['le'] as int : 0,
      retires: liste(m['retires']),
    );
  }

  final List<Chapitre> chapitres;

  /// Ceux qu'on a retirés : leur texte attend, on peut les remettre.
  final List<Chapitre> retires;

  /// Le chapitre où l'on s'est arrêté.
  final String ouvert;

  /// Quand on y a touché. Zéro : on a seulement regardé.
  final int le;

  int get rang => max(0, chapitres.indexWhere((c) => c.id == ouvert));
  Chapitre get ici => chapitres[rang];
  Chapitre? chapitre(String id) => chapitres.where((c) => c.id == id).firstOrNull;
  int get mots => chapitres.fold(0, (s, c) => s + c.mots);

  Manuscrit avec({List<Chapitre>? chapitres, String? ouvert, int? le, List<Chapitre>? retires}) =>
      Manuscrit(chapitres: chapitres ?? this.chapitres, ouvert: ouvert ?? this.ouvert, le: le ?? this.le, retires: retires ?? this.retires);

  Map<String, dynamic> get aGarder => {
    'chapitres': [for (final c in chapitres) c.aGarder],
    'ouvert': ouvert,
    'le': le,
    if (retires.isNotEmpty) 'retires': [for (final c in retires) c.aGarder],
  };

  /// Un nom qui n'a jamais servi ici, même pour un chapitre retiré.
  String get libre {
    var n = 1;
    for (final c in [...chapitres, ...retires]) {
      if (RegExp(r'^k(\d+)$').firstMatch(c.id) case final m?) n = max(n, int.parse(m[1]!) + 1);
    }
    return 'k$n';
  }

  Manuscrit changer(String id, Chapitre Function(Chapitre) f) => avec(chapitres: [for (final c in chapitres) c.id == id ? f(c) : c]);

  /// Un chapitre neuf, à la fin.
  Manuscrit ajouter() => avec(
    chapitres: [
      ...chapitres,
      Chapitre(id: libre),
    ],
  );

  /// La copie se range juste après.
  Manuscrit doubler(String id) {
    final i = chapitres.indexWhere((c) => c.id == id), c = chapitres[i];
    final copie = Chapitre(id: libre, titre: '${c.titreDit} (copie)', mots: c.mots, debut: c.debut, exemple: c.exemple);
    return avec(chapitres: [...chapitres]..insert(i + 1, copie));
  }

  /// Le dernier chapitre ne se retire pas. Si on retire celui qui est ouvert, son voisin s'ouvre.
  Manuscrit retirer(String id) {
    final i = chapitres.indexWhere((c) => c.id == id);
    if (i < 0 || chapitres.length < 2) return this;
    final reste = [...chapitres]..removeAt(i);
    return avec(chapitres: reste, retires: [chapitres[i], ...retires], ouvert: id == ouvert ? reste[min(i, reste.length - 1)].id : ouvert);
  }

  /// Un chapitre retiré revient, à sa place si on la connaît encore, sinon à la fin.
  Manuscrit remettre(String id, [int? rang]) {
    final c = retires.where((c) => c.id == id).firstOrNull;
    if (c == null) return this;
    final n = chapitres.length;
    return avec(
      chapitres: [...chapitres]..insert(min(rang ?? n, n), c),
      retires: [
        for (final x in retires)
          if (x.id != id) x,
      ],
    );
  }

  Manuscrit deplacer(int de, int vers) {
    final l = [...chapitres], c = l.removeAt(de);
    return avec(chapitres: l..insert(vers, c));
  }
}
