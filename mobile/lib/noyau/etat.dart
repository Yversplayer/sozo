import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'memoire.dart';

class Compte {
  const Compte(this.nom, this.email);

  final String nom, email;

  /// Le premier mot du nom. Trop court, ou si c'est un article, le nom reste entier : « La plume noire ».
  String get prenom {
    final n = nom.trim(), m = n.split(RegExp(r'\s+')).first;
    return m.length < 3 || RegExp(r'^(les|une|des|mon|mes|ton|son|nos)$', caseSensitive: false).hasMatch(m) ? n : m;
  }
}

class Etat {
  const Etat({this.compte, this.ouvert = false, this.vuIntro = false, this.favoris = const {}, this.jour, this.retour = false});

  factory Etat.lu(Map<String, dynamic> m) {
    final nom = m['nom'], email = m['email'];
    final compte = nom is String && email is String ? Compte(nom, email) : null;
    return Etat(
      compte: compte,
      ouvert: compte != null && m['ouvert'] == true,
      vuIntro: m['vuIntro'] == true,
      favoris: {...?(m['favoris'] as List?)?.whereType<String>()},
      jour: m['jour'] is String ? m['jour'] as String : null,
    );
  }

  final Compte? compte;
  final bool ouvert, vuIntro;
  final Set<String> favoris;

  /// Le jour de la dernière visite.
  final String? jour;

  /// Déjà venu aujourd'hui : on dit « Bon retour », plus « Bonjour ».
  final bool retour;

  Etat avec({Compte? compte, bool? ouvert, bool? vuIntro, Set<String>? favoris, String? jour, bool? retour}) => Etat(
    compte: compte ?? this.compte,
    ouvert: ouvert ?? this.ouvert,
    vuIntro: vuIntro ?? this.vuIntro,
    favoris: favoris ?? this.favoris,
    jour: jour ?? this.jour,
    retour: retour ?? this.retour,
  );

  Map<String, dynamic> get aGarder => {
    'nom': compte?.nom,
    'email': compte?.email,
    'ouvert': ouvert,
    'vuIntro': vuIntro,
    'favoris': [...favoris],
    'jour': jour,
  };
}

/// Lu une fois, avant la première image : l'application sait tout de suite quoi montrer.
final departProvider = Provider<Etat>((_) => const Etat());
final memoireProvider = Provider<Memoire>((_) => const Memoire());

class EtatNotifier extends Notifier<Etat> {
  @override
  Etat build() {
    final e = _visite(ref.read(departProvider));
    ref.read(memoireProvider).garder(e.aGarder);
    return e;
  }

  DateTime? _parti;

  Etat _visite(Etat e) {
    final j = jourDe(ref.read(maintenantProvider)());
    return e.avec(jour: j, retour: j == e.jour);
  }

  /// L'application quitte l'écran.
  void partir() => _parti ??= ref.read(maintenantProvider)();

  /// Elle revient. Un coup d'œil ailleurs ne compte pas ; un quart d'heure, ou une nuit, est une nouvelle visite.
  void revenir() {
    final p = _parti, m = ref.read(maintenantProvider)();
    _parti = null;
    if (p != null && (m.difference(p).inMinutes >= 15 || jourDe(m) != state.jour)) _poser(_visite(state));
  }

  void _poser(Etat e) {
    state = e;
    ref.read(memoireProvider).garder(e.aGarder);
  }

  void introVue() => _poser(state.avec(vuIntro: true));
  void ouvrir(Compte c) => _poser(state.avec(compte: c, ouvert: true));
  void fermer() => _poser(state.avec(ouvert: false, retour: true));
  void favori(String id) => _poser(state.avec(favoris: state.favoris.contains(id) ? ({...state.favoris}..remove(id)) : {...state.favoris, id}));
}

final etatProvider = NotifierProvider<EtatNotifier, Etat>(EtatNotifier.new);

/// La date et l'heure, pour les saluts. Les essais les remplacent.
final maintenantProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Une journée commence à 5 heures : après minuit, c'est encore la même soirée.
String jourDe(DateTime d) => DateTime(d.year, d.month, d.day, d.hour - 5).toIso8601String().substring(0, 10);

typedef Salutation = ({String mots, String phrase});

/// Ce qu'on dit à la personne : le salut de l'heure à sa première visite de la journée, « Bon retour » ensuite.
final salutProvider = Provider<Salutation>((ref) {
  final (retour, _) = ref.watch(etatProvider.select((e) => (e.retour, e.jour)));
  final m = Moment.a(ref.watch(maintenantProvider)().hour);
  return retour ? (mots: 'Bon retour', phrase: 'Vos pages vous attendaient.') : (mots: m.salut, phrase: m.phrase);
});

enum Moment {
  matin('Bonjour', 'Une nouvelle journée, de nouvelles pages à découvrir.'),
  midi('Bon après-midi', 'Heureux de vous retrouver parmi les mots.'),
  soir('Bonsoir', 'Le soir est fait pour lire.');

  const Moment(this.salut, this.phrase);

  factory Moment.a(int h) => h < 5 || h >= 18
      ? soir
      : h < 12
      ? matin
      : midi;

  final String salut, phrase;
}
