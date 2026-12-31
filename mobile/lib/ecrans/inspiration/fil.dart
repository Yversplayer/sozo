import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart';

/// Ce qui n'a pas été signalé, et ne vient pas d'une personne bloquée.
bool visible(TexteCourt p, Etat e) => !e.liste('caches').contains(p.id) && !e.liste('bloques').contains(p.de);

/// Le fil d'Inspiration. Il ne finit jamais, et il s'accorde à la personne.
/// Le même calcul que la maquette (docs/ORGANISATION.md, partie 4).
class Fil {
  Fil(this._etat);

  final Etat Function() _etat;
  final _file = <TexteCourt>[];
  TexteCourt? _dernier;
  int _tour = 0;

  /// La pensée du jour, le témoignage du jour, puis les publications.
  List<TexteCourt> debut() {
    _file.clear();
    _tour = 0;
    final l = [
      for (final p in [pensee, temoin])
        if (visible(p, _etat())) p,
    ];
    _dernier = l.lastOrNull;
    return [...l, ...suite(4)];
  }

  List<TexteCourt> suite(int combien) {
    final l = <TexteCourt>[];
    _file.removeWhere((p) => !visible(p, _etat()));
    while (l.length < combien) {
      if (_file.isEmpty) _file.addAll(_accorder([...publications.where((p) => visible(p, _etat()))], _tour++));
      if (_file.isEmpty) break;
      l.add(_dernier = _file.removeAt(0));
    }
    return l;
  }

  /// Un sujet gardé pèse 3, un sujet aimé ou choisi dans Mon profil 2. Deux textes qui ressemblent à la personne, puis une découverte.
  List<TexteCourt> _accorder(List<TexteCourt> l, int tour) {
    final e = _etat(), gouts = <String, int>{};
    for (final (liste, poids) in [('aimes', 2), ('gardes', 3)]) {
      for (final p in [pensee, temoin, ...publications]) {
        if (p.sujet != null && e.liste(liste).contains(p.id)) gouts[p.sujet!] = (gouts[p.sujet!] ?? 0) + poids;
      }
    }
    for (final s in e.liste('sujets')) {
      gouts[s] = (gouts[s] ?? 0) + 2;
    }
    int note(TexteCourt p) => gouts[p.sujet] ?? 0;
    // Au premier tour, l'ordre de l'équipe ; ensuite, un autre à chaque fois.
    var s = tour * 7919 + 17;
    final hasard = {for (final p in l) p: s = s * 16807 % 2147483647}, rang = {for (final (i, p) in l.indexed) p: i};
    int avant(TexteCourt a, TexteCourt b) => tour == 0 ? rang[a]! - rang[b]! : hasard[a]!.compareTo(hasard[b]!);
    final forts = [...l.where((p) => note(p) > 0)]..sort((a, b) => note(a) == note(b) ? avant(a, b) : note(b) - note(a));
    final autres = [...l.where((p) => note(p) == 0)]..sort(avant), r = <TexteCourt>[];
    while (forts.isNotEmpty || autres.isNotEmpty) {
      for (var i = 0; i < 2 && forts.isNotEmpty; i++) {
        r.add(forts.removeAt(0));
      }
      if (autres.isNotEmpty) r.add(autres.removeAt(0));
    }
    return _separer(r);
  }

  /// Jamais deux voisines de la même couleur, ni de la même personne si on peut l'éviter.
  List<TexteCourt> _separer(List<TexteCourt> reste) {
    final r = <TexteCourt>[];
    var p = _dernier;
    bool trop(TexteCourt x) => reste.where((y) => y.couleur == x.couleur).length * 2 > reste.length;
    while (reste.isNotEmpty) {
      final autre = p == null ? reste : [...reste.where((x) => x.couleur != p!.couleur)];
      final libre = p == null ? autre : [...autre.where((x) => x.de != p!.de || x.de == 'sozo')];
      final c = libre.isNotEmpty ? libre : (autre.isNotEmpty ? autre : reste), presse = [...c.where(trop)];
      r.add(p = (presse.isNotEmpty ? presse : c).first);
      reste.remove(p);
    }
    return r;
  }
}
