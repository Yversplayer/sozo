import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../donnees/ecriture.dart';
import '../donnees/manuscrit.dart';
import '../donnees/moi.dart';
import '../donnees/notes.dart';
import '../donnees/oeuvres.dart';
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
  const Etat({
    this.compte,
    this.ouvert = false,
    this.vuIntro = false,
    this.favoris = const {},
    this.textes = const {},
    this.vus = const {},
    this.jour,
    this.retour = false,
    this.oeuvres = const MesOeuvres(),
    this.notes = const MesNotes(),
    this.moi = const Moi(),
    this.ecriture = const Ecriture(),
  });

  factory Etat.lu(Map<String, dynamic> m) {
    final nom = m['nom'], email = m['email'];
    final compte = nom is String && email is String ? Compte(nom, email) : null;
    return Etat(
      compte: compte,
      ouvert: compte != null && m['ouvert'] == true,
      vuIntro: m['vuIntro'] == true,
      favoris: {...?(m['favoris'] as List?)?.whereType<String>()},
      textes: {
        if (m['textes'] case final Map<String, dynamic> t)
          for (final MapEntry(:key, :value) in t.entries)
            if (value is List) key: {...value.whereType<String>()},
      },
      vus: {if (m['vus'] case final List<dynamic> v) ...v.whereType<String>()},
      jour: m['jour'] is String ? m['jour'] as String : null,
      oeuvres: MesOeuvres.lu(m['oeuvres']),
      notes: MesNotes.lu(m['notes']),
      moi: Moi.lu(m['moi']),
      ecriture: Ecriture.lu(m['ecriture']),
    );
  }

  final Compte? compte;
  final bool ouvert, vuIntro;
  final Set<String> favoris;

  /// Les textes d'Inspiration : 'aimes', 'gardes', 'caches' (signalés). Les personnes : 'bloques', 'suivis'. Et 'sujets', ce qui touche.
  final Map<String, Set<String>> textes;

  /// Ce qui ne se montre ou ne se dit qu'une fois.
  final Set<String> vus;

  Set<String> liste(String nom) => textes[nom] ?? const {};

  /// Ce qu'on a fait de ses œuvres : copiées, archivées, jetées, triées.
  final MesOeuvres oeuvres;

  /// Ses textes courts, et ce qu'elle a retiré de Notes.
  final MesNotes notes;
  final Moi moi;
  final Ecriture ecriture;

  /// Les photos qui servent encore. Les autres peuvent partir du téléphone.
  List<String> get photosPosees => [...oeuvres.photosPosees, ?moi.photo];

  /// Le jour de la dernière visite.
  final String? jour;

  /// Déjà venu aujourd'hui : on dit « Bon retour », plus « Bonjour ».
  final bool retour;

  Etat avec({
    Compte? compte,
    bool? ouvert,
    bool? vuIntro,
    Set<String>? favoris,
    Map<String, Set<String>>? textes,
    Set<String>? vus,
    String? jour,
    bool? retour,
    MesOeuvres? oeuvres,
    MesNotes? notes,
    Moi? moi,
    Ecriture? ecriture,
  }) => Etat(
    compte: compte ?? this.compte,
    ouvert: ouvert ?? this.ouvert,
    vuIntro: vuIntro ?? this.vuIntro,
    favoris: favoris ?? this.favoris,
    textes: textes ?? this.textes,
    vus: vus ?? this.vus,
    jour: jour ?? this.jour,
    retour: retour ?? this.retour,
    oeuvres: oeuvres ?? this.oeuvres,
    notes: notes ?? this.notes,
    moi: moi ?? this.moi,
    ecriture: ecriture ?? this.ecriture,
  );

  Map<String, dynamic> get aGarder => {
    'nom': compte?.nom,
    'email': compte?.email,
    'ouvert': ouvert,
    'vuIntro': vuIntro,
    'favoris': [...favoris],
    'textes': {
      for (final MapEntry(:key, :value) in textes.entries) key: [...value],
    },
    'vus': [...vus],
    'jour': jour,
    'oeuvres': oeuvres.aGarder,
    'notes': notes.aGarder,
    'moi': moi.aGarder,
    'ecriture': ecriture.aGarder,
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

  /// Met dans une liste, ou en retire. Vrai si c'est maintenant dedans.
  bool basculer(String liste, String id) {
    final l = {...state.liste(liste)}, dedans = l.add(id);
    if (!dedans) l.remove(id);
    _poser(state.avec(textes: {...state.textes, liste: l}));
    return dedans;
  }

  /// Vrai la première fois seulement.
  bool premiereFois(String quoi) {
    if (state.vus.contains(quoi)) return false;
    _poser(state.avec(vus: {...state.vus, quoi}));
    return true;
  }

  /// Tout ce qui était signalé ou bloqué revient.
  void toutRemontrer() => _poser(state.avec(textes: {...state.textes, 'caches': const {}, 'bloques': const {}}));

  /// Change ce qu'on a fait de ses œuvres, à partir de ce qui est gardé en ce moment.
  void oeuvres(MesOeuvres Function(MesOeuvres) f) => _poser(state.avec(oeuvres: f(state.oeuvres)));

  /// Copie une œuvre, avec tout ce qui y est écrit. Faux si les textes n'ont pas pu se copier : alors rien n'est créé.
  Future<bool> dupliquer(Oeuvre o) async {
    final memoire = ref.read(memoireProvider), quand = ref.read(maintenantProvider)(), id = state.oeuvres.suivante(quand);
    try {
      for (final c in state.oeuvres.manuscrits[o.id]?.chapitres ?? const <Chapitre>[]) {
        if (await memoire.lireTexte(o.id, c.id) case final t?) await memoire.garderTexte(id, c.id, t);
      }
    } on PlatformException {
      return false;
    }
    oeuvres((m) => m.copier(o, quand));
    return true;
  }

  /// Tous les textes écrits, par œuvre et par rang de chapitre. Un texte qui ne se lit pas est laissé de côté.
  Future<Map<String, Map<int, String>>> tousLesTextes() async {
    final memoire = ref.read(memoireProvider), tout = <String, Map<int, String>>{};
    for (final MapEntry(key: id, value: m) in state.oeuvres.manuscrits.entries.toList()) {
      for (final (i, c) in m.chapitres.indexed) {
        try {
          if (await memoire.lireTexte(id, c.id) case final t?) (tout[id] ??= {})[i] = texteBrut(t);
        } on PlatformException {
          continue;
        } on FormatException {
          continue;
        }
      }
    }
    return tout;
  }

  void notes(MesNotes Function(MesNotes) f) => _poser(state.avec(notes: f(state.notes)));
  void moi(Moi Function(Moi) f) => _poser(state.avec(moi: f(state.moi)));
  void compte(Compte c) => _poser(state.avec(compte: c));

  /// Le compte et tout ce qu'il gardait sur ce téléphone, photos comprises.
  void toutEffacer() {
    _poser(Etat(vuIntro: true, jour: state.jour, retour: true));
    ref.read(memoireProvider)
      ..effacerPhotos()
      ..effacerTextes();
  }

  void ecriture(Ecriture Function(Ecriture) f) => _poser(state.avec(ecriture: f(state.ecriture)));

  /// Un chapitre vient d'être gardé : l'œuvre et les mots du jour, en une seule écriture dans le téléphone.
  void ecrit(MesOeuvres Function(MesOeuvres) o, Ecriture Function(Ecriture) e) => _poser(state.avec(oeuvres: o(state.oeuvres), ecriture: e(state.ecriture)));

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
