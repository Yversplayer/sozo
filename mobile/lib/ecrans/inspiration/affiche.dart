import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../donnees/exemples.dart';
import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/marque.dart';
import '../../noyau/style/textes.dart';
import 'petites.dart';

/// Ce qu'on peut faire sur une affiche.
enum Geste { aimer, partager, garder, auteur, livre, histoire, ecrire }

/// Où l'affiche est montrée : dans le fil, au-dessus de la barre ; dans une suite, seule ; ou en image, à partager.
enum Cadrage { fil, suite, image }

/// L'écran, et ce qui reste à la phrase une fois posés le haut, le nom et les gestes.
class Mesures {
  const Mesures(this.l, this.h, {this.dh = 0, this.bas = 0, this.cadrage = Cadrage.fil});

  factory Mesures.de(BuildContext context, Cadrage c) {
    final t = MediaQuery.sizeOf(context), sur = MediaQuery.viewPaddingOf(context);
    return Mesures(t.width, t.height, dh: max(0, sur.top - 36), bas: sur.bottom, cadrage: c);
  }

  static const image = Mesures(360, 640, cadrage: Cadrage.image);

  final double l, h, dh, bas;
  final Cadrage cadrage;

  bool get enImage => cadrage == Cadrage.image;
  double get libre => enImage ? 516 : max(150, h - 294 - dh - bas);
  double get tete => enImage ? 23 : 47 + dh;
  double get air => switch (cadrage) {
    Cadrage.fil => 15,
    Cadrage.suite => 32,
    Cadrage.image => 22,
  };
  double get dessous => switch (cadrage) {
    Cadrage.fil => 104 + bas,
    Cadrage.suite => 26 + bas,
    Cadrage.image => 7,
  };

  /// Le nom, les gestes et ce qu'il y a dessous.
  double get pied => dessous + (enImage ? 55 : 108);

  double y(num x) => (x * libre / 526).roundToDouble();
  double x(num v) => (v * l / 360).roundToDouble();
}

/// Tout ce qu'une affiche a à calculer. Gardé : la page suivante est prête avant qu'on y arrive.
class Plan {
  const Plan._(this.corps, [this.bloc]);

  static final _gardes = <(String, double, double), Plan>{};

  factory Plan.de(TexteCourt p, Mesures m) => _gardes.putIfAbsent((p.id, m.l, m.libre), () {
    final l = m.l - 32, c = p.mise;
    if (p.invite) return Plan._(Corps(geant: composer(p.texte, l, m.y(360), m.x(96))));
    if (p.recit != null) return Plan._(Corps(geant: composer(p.texte, l, m.y(330), m.x(104))));
    if (p.livre case final id?) {
      final t = composer(livres[id]!.titre, l - 60, m.y(104), m.x(52));
      return Plan._(Corps.de(p, m.l, min(m.y(356), m.libre - 88 - hauteurDe(t)), 16, m.x(104)), t);
    }
    if (c == Mise.blocs) {
      final (a, b) = deuxTemps(p.texte)!;
      final t = composer(b, l, m.y(262), m.x(112));
      return Plan._(Corps(geant: composer(a, l, m.libre - 74 - hauteurDe(t), m.x(112))), t);
    }
    final (h, grand) = switch (c) {
      _ when p.numero != null => (m.y(330), 108),
      Mise.portrait => (m.y(236), 92),
      Mise.photo => (m.y(380), 124),
      Mise.uni => (m.libre - 40, 124),
      _ => (m.libre - 26, 124),
    };
    return Plan._(Corps.de(p, m.l, h, 16, m.x(grand)));
  });

  final Corps corps;

  /// La phrase ou le titre du bloc du bas.
  final (List<String>, double)? bloc;
}

bool aUnBloc(TexteCourt p) => p.invite || p.recit != null || p.livre != null || p.mise == Mise.blocs;

/// La couleur de l'affiche en bas : la barre et les signes du téléphone la prennent.
Color basDe(TexteCourt p) => aUnBloc(p) ? p.ton.bloc : (p.surPhoto ? Teintes.encre : p.ton.fond);
bool foncee(Color c) => c.computeLuminance() < .16;
bool hautFonce(TexteCourt p) => p.surPhoto || foncee(p.ton.fond);

String nomDe(TexteCourt p) => p.qui ?? (p.de == 'sozo' ? p.source ?? 'SŌZŌ' : gens[p.de]!.nom);

/// La photo qu'il faut avoir chargée pour montrer ce texte.
Cadre? photoDe(TexteCourt p) => switch (p.mise) {
  Mise.photo => p.photo,
  Mise.portrait => gens[p.de]!.photo,
  _ => null,
};

const _mois = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];

/// Un texte, l'écran entier : une couleur, une phrase, un nom, trois gestes.
class Affiche extends ConsumerWidget {
  const Affiche(this.p, {super.key, required this.mesures, this.arrivee, this.geste});

  final TexteCourt p;
  final Mesures mesures;
  final Animation<double>? arrivee;
  final void Function(Geste, TexteCourt)? geste;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = mesures, plan = Plan.de(p, m), ton = p.ton, bloc = aUnBloc(p) && !(m.enImage && p.recit != null), photo = photoDe(p);
    final d = ref.watch(maintenantProvider)();
    final infos = switch (p) {
      _ when m.enImage || p.invite || p.recit != null || const {Mise.page, Mise.mot, Mise.portrait}.contains(p.mise) => null,
      _ when p.id == 'pensee' => '${d.day} ${_mois[d.month - 1]}',
      _ when p.livre != null => p.source,
      _ when p.mise == Mise.blocs => null,
      _ => p.sujet,
    };
    const voile = [Color(0xB8181010), Color(0x75181010), Color(0x0F181010), Color(0xBD181010), Color(0xEB181010)];
    final hautBloc = m.pied + 60;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: m.l,
        height: m.h,
        child: ClipRect(
          child: ColoredBox(
            color: p.surPhoto ? Teintes.encre : ton.fond,
            child: Stack(
              children: [
                if (p.surPhoto) ...[
                  Positioned.fill(bottom: bloc ? hautBloc : 0, child: Photo.de(photo!)),
                  Positioned.fill(
                    bottom: bloc ? hautBloc : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: bloc ? const [Color(0xB8181010), Color(0x75181010), Color(0x1F181010)] : voile,
                          stops: bloc ? const [0, .6, 1] : const [0, .36, .58, .76, 1],
                        ),
                      ),
                    ),
                  ),
                ],
                if (p.mise == Mise.portrait && photo != null)
                  Positioned(left: 0, right: 0, bottom: m.pied - 2, height: m.y(266) + (m.cadrage == Cadrage.suite ? 34 : 0), child: Tirage(photo, ton.encres)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Semantics(
                        container: true,
                        header: true,
                        label: [p.genre, ?p.chapeau, p.recit == null ? p.corps.replaceAll('\n', ' ') : '', ?infos].where((x) => x.isNotEmpty).join('. '),
                        excludeSemantics: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              height: 20,
                              margin: EdgeInsets.fromLTRB(16, m.tete, 16, 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (m.cadrage == Cadrage.suite) const SizedBox() else MotSozo(17, lettres: ton.texte, barres: ton.accent),
                                  Text(p.genre.toUpperCase(), style: etiquette(couleur: ton.texte)),
                                ],
                              ),
                            ),
                            Expanded(child: _corps(plan.corps, infos)),
                          ],
                        ),
                      ),
                    ),
                    if (bloc)
                      _bloc(plan.bloc)
                    else
                      _Pied(
                        p,
                        m,
                        couleur: ton.texte,
                        allume: ton.phrase,
                        filet: ton.texte.withValues(alpha: ton.force),
                        geste: geste,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _corps(Corps k, String? infos) {
    final m = mesures, ton = p.ton, chiffre = m.y(286);
    return Stack(
      clipBehavior: p.numero == null ? Clip.none : Clip.hardEdge,
      children: [
        if (p.numero case final n?)
          Positioned(
            right: -10,
            bottom: -17,
            child: Montee(
              arrivee,
              retard: 140,
              de: const Offset(56, 0),
              child: Text(
                n,
                softWrap: false,
                style: geant(chiffre, couleur: ton.accent, hauteur: .76).copyWith(letterSpacing: -.03 * chiffre),
              ),
            ),
          ),
        Positioned(
          left: 16,
          right: 16,
          top: m.air,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (k.geant case (final l, final s)?) TitreGeant(l, taille: s, couleur: ton.phrase, entete: false, arrivee: arrivee),
              if (k.vers case final v?)
                Montee(
                  arrivee,
                  de: const Offset(0, 16),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(v.join('\n'), softWrap: false, style: lire(k.lit, couleur: ton.phrase, vers: true)),
                  ),
                ),
              if (k.paragraphes case final l?)
                Montee(
                  arrivee,
                  de: const Offset(0, 16),
                  child: Padding(
                    padding: EdgeInsets.only(top: k.geant == null ? 2 : 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, x) in l.indexed)
                          Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : k.lit * .56),
                            child: Text(x, style: lire(k.lit, couleur: ton.texte)),
                          ),
                      ],
                    ),
                  ),
                ),
              if (infos != null)
                Montee(
                  arrivee,
                  retard: 140,
                  de: const Offset(0, 16),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 17),
                    child: Text(infos.toUpperCase(), style: etiquette(couleur: ton.texte).copyWith(height: 1.5)),
                  ),
                ),
            ],
          ),
        ),
        // Un seul mot, immense, coupé par le bord.
        if (k.mot case final mot?)
          Positioned(
            left: 16 - k.tailleMot * .02,
            bottom: k.tailleMot * .045,
            child: Montee(
              arrivee,
              retard: 140,
              de: const Offset(56, 0),
              child: Text(mot.toUpperCase(), softWrap: false, style: geant(k.tailleMot, couleur: ton.phrase)),
            ),
          ),
      ],
    );
  }

  Widget _bloc((List<String>, double)? titre) {
    final m = mesures, c = p.ton.surBloc;
    if (p.invite) {
      return Appui(
        nom: 'Écrire un texte court',
        enfonce: 1,
        quand: () => geste?.call(Geste.ecrire, p),
        child: Container(
          height: m.l * .811 + m.bas,
          color: p.ton.bloc,
          child: Stack(
            children: [
              Positioned(
                left: 16,
                top: 20,
                child: Text('UN TEXTE COURT', style: etiquette(couleur: c)),
              ),
              Positioned(right: 15, top: 10, child: Icone('fleche', taille: 34, trait: 2.2, couleur: c)),
              Positioned(
                left: 16 - m.x(141) * .02,
                top: 31 + m.x(141) * .24,
                child: Text('ÉCRIRE', softWrap: false, style: geant(m.x(141), couleur: c)),
              ),
            ],
          ),
        ),
      );
    }
    Widget lien(String nom, Geste g, Widget dedans) => Appui(
      nom: nom,
      enfonce: 1,
      quand: geste == null ? null : () => geste!(g, p),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 62, 17),
            child: SizedBox(width: double.infinity, child: dedans),
          ),
          if (!m.enImage) Positioned(right: 15, bottom: 17, child: Icone('fleche', taille: 34, trait: 2.2, couleur: c)),
        ],
      ),
    );
    TitreGeant grand((List<String>, double) t) => TitreGeant(t.$1, taille: t.$2, couleur: c, entete: false);
    return ColoredBox(
      color: p.ton.bloc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (p.recit != null)
            lien('Lire son histoire', Geste.histoire, grand((const ['Lire son histoire'], m.x(35))))
          else if (p.livre != null)
            lien(
              'Dans le livre : ${livres[p.livre]!.titre}',
              Geste.livre,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DANS LE LIVRE', style: etiquette(couleur: c)),
                  const SizedBox(height: 9),
                  grand(titre!),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 17, 16, 19),
              child: ExcludeSemantics(
                child: TitreGeant(titre!.$1, taille: titre.$2, couleur: c, entete: false, arrivee: arrivee),
              ),
            ),
          _Pied(p, m, couleur: c, allume: c, filet: c.withValues(alpha: .48), geste: geste),
        ],
      ),
    );
  }
}

/// Le nom, puis les trois gestes.
class _Pied extends StatelessWidget {
  const _Pied(this.p, this.m, {required this.couleur, required this.allume, required this.filet, this.geste});

  final TexteCourt p;
  final Mesures m;
  final Color couleur, allume, filet;
  final void Function(Geste, TexteCourt)? geste;

  @override
  Widget build(BuildContext context) {
    final trait = BoxDecoration(
      border: Border(top: BorderSide(color: filet)),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, m.dessous),
      child: Column(
        children: [
          Container(height: 55, decoration: trait, child: _qui()),
          if (!m.enImage)
            Container(
              height: 53,
              decoration: trait,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 100,
                    child: _BoutonGeste(p, 'pouce', 'J’aime', Alignment.centerLeft, couleur, allume, () => geste?.call(Geste.aimer, p), liste: 'aimes'),
                  ),
                  Expanded(flex: 118, child: _BoutonGeste(p, 'export', 'Partager', Alignment.center, couleur, allume, () => geste?.call(Geste.partager, p))),
                  Expanded(
                    flex: 100,
                    child: _BoutonGeste(p, 'coeur', 'Favori', Alignment.centerRight, couleur, allume, () => geste?.call(Geste.garder, p), liste: 'gardes'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _qui() {
    final g = gens[p.de]!, compte = p.qui == null && p.de != 'sozo', petit = archivo(12.5, poids: 550, couleur: couleur, hauteur: 1.25);
    final nom = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(nomDe(p).toUpperCase(), softWrap: false, style: archivo(m.l * .0639, poids: 900, largeur: 66, couleur: couleur, hauteur: 1, espace: -.004)),
        if (compte && g.plume != Rang.aucun && !m.enImage)
          Container(
            width: 21,
            height: 21,
            margin: const EdgeInsets.only(left: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _disque(g.plume)),
            child: Plume(17, doree: g.plume == Rang.or),
          ),
      ],
    );
    final droite = p.exemple
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: couleur),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Exemple', style: archivo(11, poids: 650, couleur: couleur, hauteur: 1.1)),
          )
        : g.qui != null
        ? Text('${g.qui}\n${p.source}', textAlign: TextAlign.right, softWrap: false, style: petit)
        : p.de == 'sozo'
        ? (p.source == null ? null : Text('Louis Segond', style: petit))
        : (m.enImage ? null : Icone('fleche2', taille: 21, couleur: couleur));
    final ligne = Row(
      children: [
        Expanded(
          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: nom),
        ),
        if (droite != null) ...[
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: m.l * .42),
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: droite),
          ),
        ],
      ],
    );
    if (!compte || geste == null) return ligne;
    return Appui(nom: 'Voir la page de ${g.nom}', enfonce: 1, quand: () => geste!(Geste.auteur, p), child: ligne);
  }

  Color _disque(Rang r) {
    final surLilas = p.ton == Ton.lilas && !aUnBloc(p) || p.ton == Ton.violet && aUnBloc(p);
    if (r == Rang.or) return const {Ton.noir, Ton.brun}.contains(p.ton) ? const Color(0xFF3A302B) : Teintes.encre;
    return surLilas ? Teintes.blanc : Teintes.lilas;
  }
}

/// Un geste allumé se remplit et bat une fois. Il ne change ni de taille ni de place.
class _BoutonGeste extends ConsumerStatefulWidget {
  const _BoutonGeste(this.p, this.icone, this.nom, this.ou, this.couleur, this.allume, this.quand, {this.liste});

  final TexteCourt p;
  final String icone, nom;
  final Alignment ou;
  final Color couleur, allume;
  final VoidCallback quand;
  final String? liste;

  @override
  ConsumerState<_BoutonGeste> createState() => _BoutonGesteState();
}

class _BoutonGesteState extends ConsumerState<_BoutonGeste> with SingleTickerProviderStateMixin {
  late final _bat = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void dispose() {
    _bat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, oui = w.liste != null && ref.watch(etatProvider.select((e) => e.liste(w.liste!).contains(w.p.id))), c = oui ? w.allume : w.couleur;
    return Appui(
      nom: w.nom,
      choisi: w.liste == null ? null : oui,
      quand: () {
        if (w.liste != null && !oui && !sobre(context)) _bat.forward(from: 0);
        w.quand();
      },
      child: Align(
        alignment: w.ou,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: battement.animate(_bat),
                child: Icone(w.icone, taille: 21, trait: 1.9, couleur: c, plein: oui ? c : null),
              ),
              const SizedBox(width: 8),
              Text(w.nom, style: archivo(13, poids: 700, couleur: c, hauteur: 1)),
            ],
          ),
        ),
      ),
    );
  }
}
