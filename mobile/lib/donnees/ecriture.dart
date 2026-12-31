import 'dart:math';

import 'moi.dart';

/// Ses réglages pour écrire, et les mots écrits chaque jour. Ce sont les mêmes pour toutes ses œuvres.
class Ecriture {
  const Ecriture({this.nuit = false, this.nette = false, this.taille = TailleLecture.normale, this.but = 800, this.jours = const {}});

  factory Ecriture.lu(Object? o) {
    if (o is! Map<String, dynamic>) return const Ecriture();
    final but = o['but'];
    return Ecriture(
      nuit: o['nuit'] == true,
      nette: o['nette'] == true,
      taille: TailleLecture.values.asNameMap()[o['taille']] ?? TailleLecture.normale,
      but: but is int && buts.contains(but) ? but : 800,
      jours: {
        if (o['jours'] case final Map<String, dynamic> j)
          for (final MapEntry(:key, :value) in j.entries)
            if (value is int && DateTime.tryParse(key) != null) key: value,
      },
    );
  }

  static const buts = [200, 500, 800, 1000, 1500];

  /// La page de nuit, et les caractères nets (Archivo) à la place de ceux des livres.
  final bool nuit, nette;
  final TailleLecture taille;

  /// Le nombre de mots qu'elle veut écrire chaque jour.
  final int but;

  /// Les mots de plus, ou de moins, chaque jour où elle a travaillé. Un jour sans rien n'y est pas.
  /// Un compte peut descendre sous zéro : couper trois cents mots puis les coller ailleurs ne fait pas trois cents mots écrits.
  final Map<String, int> jours;

  int motsDu(String jour) => max(0, jours[jour] ?? 0);

  /// Ajoute les mots qu'on vient d'écrire, ou retire ceux qu'on efface. Corriger sans rien ajouter compte aussi comme un jour de travail.
  Ecriture compter(String jour, int mots) {
    if (mots == 0 && jours.containsKey(jour)) return this;
    final j = {...jours, jour: (jours[jour] ?? 0) + mots};
    // Un peu plus d'un an suffit : le reste s'efface, le plus ancien d'abord.
    if (j.length > 400) j.remove(j.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b));
    return avec(jours: j);
  }

  /// Combien de jours de travail de suite, jusqu'à aujourd'hui. Si rien n'est encore écrit aujourd'hui, la suite d'hier tient toujours.
  int suite(String jour) {
    final d = DateTime.parse(jour);
    String avant(int n) => DateTime(d.year, d.month, d.day - n, 12).toIso8601String().substring(0, 10);
    var n = 0;
    final de = jours.containsKey(jour) ? 0 : 1;
    while (jours.containsKey(avant(de + n))) {
      n++;
    }
    return n;
  }

  Ecriture avec({bool? nuit, bool? nette, TailleLecture? taille, int? but, Map<String, int>? jours}) =>
      Ecriture(nuit: nuit ?? this.nuit, nette: nette ?? this.nette, taille: taille ?? this.taille, but: but ?? this.but, jours: jours ?? this.jours);

  Map<String, dynamic> get aGarder => {'nuit': nuit, 'nette': nette, 'taille': taille.name, 'but': but, 'jours': jours};
}

/// Une page de livre de poche : 250 mots.
int pagesDe(int mots) => mots == 0 ? 0 : max(1, (mots / 250).round());

/// Le temps de lecture, à 200 mots par minute.
String dureeDe(int mots) {
  final m = mots / 200;
  if (m < 10) return '${m.ceil()} min';
  if (m < 50) return '${(m / 5).round() * 5} min';
  final h = (m / 30).round();
  return '${h ~/ 2} h${h.isOdd ? ' 30' : ''}';
}
