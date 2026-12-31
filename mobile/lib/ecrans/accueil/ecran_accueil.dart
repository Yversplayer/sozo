import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../donnees/exemples.dart';
import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart' show composer;
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/marque.dart';
import '../../noyau/style/textes.dart';
import '../inspiration/affiche.dart';
import '../inspiration/fil.dart';
import '../inspiration/gestes.dart';
import '../inspiration/petites.dart';
import '../inspiration/pile.dart';

/// Ce que l'étape d'aujourd'hui ne sait pas encore ouvrir : on le dit, on ne fait pas semblant.
void bientot(String quoi) => dire('$quoi : à une prochaine étape.');

/// Le petit « Bonjour, Naomi. » : le grand bonjour de l'ouverture se replie exactement ici.
final cleSalut = GlobalKey(debugLabel: 'salut');

class EcranAccueil extends ConsumerStatefulWidget {
  const EcranAccueil({super.key, required this.defile, required this.versInspiration, required this.ouvrirPensee});

  final ScrollController defile;
  final VoidCallback versInspiration;

  /// La carte dit où elle est : l'affiche grandit à partir de là.
  final void Function(Rect) ouvrirPensee;

  @override
  ConsumerState<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends ConsumerState<EcranAccueil> {
  bool _nouveautes = true;

  double get _s => widget.defile.hasClients ? widget.defile.offset : 0;

  @override
  Widget build(BuildContext context) {
    final sur = MediaQuery.viewPaddingOf(context), dh = max(0.0, sur.top - 36), etat = ref.watch(etatProvider);
    final mots = [
      for (final id in quelquesMots)
        if (visible(texteDe(id), etat)) id,
    ];
    return ColoredBox(
      color: Teintes.papier,
      child: Stack(
        children: [
          SingleChildScrollView(
            controller: widget.defile,
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Une(defile: widget.defile, dh: dh),
                const _PourCommencer(),
                _Titre('Recommandés', () => bientot('Toute la liste')),
                const _Rangee(recommandes),
                _Titre('Auteurs', () => bientot('La liste des auteurs')),
                const _Auteurs(),
                _bascule(),
                AnimatedSwitcher(
                  duration: Duration(milliseconds: sobre(context) ? 0 : 300),
                  switchInCurve: Courbes.douce,
                  layoutBuilder: (enCours, _) => enCours!,
                  transitionBuilder: (w, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(a),
                      child: w,
                    ),
                  ),
                  child: _Rangee(_nouveautes ? nouveautes : populaires, key: ValueKey(_nouveautes)),
                ),
                if (visible(pensee, etat)) _Pensee(widget.ouvrirPensee),
                if (mots.isNotEmpty) ...[
                  _Titre('Quelques mots', widget.versInspiration),
                  _Defilante(
                    hauteur: 156,
                    children: [
                      for (final t in mots.map(texteDe))
                        Appui(nom: '${t.genre}, ${nomDe(t)} : ${t.texte}', quand: () => ouvrirSuite(context, mots, t.id), child: PetiteAffiche(t)),
                    ],
                  ),
                ],
                SizedBox(height: 112 + sur.bottom),
              ],
            ),
          ),
          _BarreNoire(defile: widget.defile, dh: dh, visible: () => _s > 402),
        ],
      ),
    );
  }

  Widget _bascule() {
    Widget un(String t, bool choisi, bool moi) => Appui(
      nom: t,
      choisi: choisi,
      quand: () => setState(() => _nouveautes = moi),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.bottomLeft,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TitreGeant([t], taille: 25, couleur: choisi ? Teintes.encre : Teintes.grisTitre),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 5,
              child: AnimatedFractionallySizedBox(
                duration: Duration(milliseconds: sobre(context) ? 0 : 280),
                curve: Courbes.douce,
                alignment: Alignment.centerLeft,
                widthFactor: choisi ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(marge, 14, marge, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(child: un('Nouveautés', _nouveautes, true)),
          const SizedBox(width: 14),
          Flexible(child: un('Populaires', !_nouveautes, false)),
          const Spacer(),
          Lien('Voir tout', nom: 'Voir tout : ${_nouveautes ? 'Nouveautés' : 'Populaires'}', quand: () => bientot('Toute la liste')),
        ],
      ),
    );
  }
}

/// La grande photo : le livre du jour. Elle glisse un peu moins vite que le reste.
class _Une extends ConsumerWidget {
  const _Une({required this.defile, required this.dh});

  final ScrollController defile;
  final double dh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(etatProvider), aime = etat.favoris.contains('mer');
    final salut = '${ref.watch(salutProvider).mots}, ${etat.compte?.prenom ?? ''}.', calme = sobre(context);
    const clair = Color(0x6B181010), filet = Color(0x8CFCFAF5);
    return Container(
      height: 494 + dh,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Teintes.encre,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: defile,
              child: const Photo('lecteur-violet', x: 62),
              builder: (context, photo) {
                final s = calme || !defile.hasClients ? 0.0 : defile.offset.clamp(0.0, 560.0);
                return Transform.translate(
                  offset: Offset(0, s * .32),
                  child: Transform.scale(scale: 1 + s * .0003, child: photo),
                );
              },
            ),
          ),
          Positioned.fill(child: Signature(dh: dh)),
          Positioned(
            right: marge,
            top: 42 + dh,
            child: Column(
              children: [
                Rond('loupe', nom: 'Rechercher', fond: clair, bord: filet, couleur: Teintes.blanc, quand: () => bientot('La recherche')),
                const SizedBox(height: 9),
                Rond(
                  'cloche',
                  nom: 'Notifications',
                  dessin: 22,
                  trait: 1.8,
                  fond: clair,
                  bord: filet,
                  couleur: Teintes.blanc,
                  quand: () => bientot('Les notifications'),
                ),
              ],
            ),
          ),
          Positioned(
            left: 18,
            right: 90,
            bottom: 494 - 284,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Salut(salut, key: cleSalut),
            ),
          ),
          Positioned(left: 17, right: 92, bottom: 36, child: const TitreGeant(['Le livre', 'qu’on ne', 'rend pas'], taille: 60, couleur: Teintes.blanc)),
          Positioned(
            left: 18,
            right: 92,
            bottom: 15,
            child: Text.rich(
              TextSpan(
                text: 'Livre du jour ',
                children: [TextSpan(text: '· Nadia Kasongo', style: archivo(14, hauteur: 1.2))],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
              style: archivo(14, poids: 650, couleur: Teintes.blanc, hauteur: 1.2),
            ),
          ),
          Positioned(
            right: marge,
            bottom: 16,
            child: Column(
              children: [
                _Coeur(aime: aime, quand: () => ref.read(etatProvider.notifier).favori('mer')),
                const SizedBox(height: 9),
                Rond('fleche', nom: 'Voir le livre du jour', taille: 62, dessin: 29, fond: Teintes.lilas, quand: () => bientot('La page du livre')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Salut extends StatelessWidget {
  const Salut(this.texte, {super.key, this.fond = Teintes.tilleul});

  final String texte;
  final Color fond;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 250),
    height: 34,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(17)),
    child: Center(
      widthFactor: 1,
      child: Text(
        texte,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
        style: archivo(16, poids: 750, couleur: Teintes.encre, hauteur: 1.2),
      ),
    ),
  );
}

/// Le cœur se remplit et bat une fois.
class _Coeur extends StatefulWidget {
  const _Coeur({required this.aime, required this.quand});

  final bool aime;
  final VoidCallback quand;

  @override
  State<_Coeur> createState() => _CoeurState();
}

class _CoeurState extends State<_Coeur> with SingleTickerProviderStateMixin {
  late final _bat = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void dispose() {
    _bat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: battement.animate(_bat),
    child: Rond(
      'coeur',
      nom: 'Favori',
      choisi: widget.aime,
      plein: widget.aime ? Teintes.violet : null,
      quand: () {
        if (!widget.aime && !sobre(context)) _bat.forward(from: 0);
        widget.quand();
      },
    ),
  );
}

/// Première visite : trois livres choisis, à la place de la lecture en cours.
class _PourCommencer extends StatelessWidget {
  const _PourCommencer();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
    child: Appui(
      nom: 'Pour commencer : des livres sur la foi',
      enfonce: .98,
      quand: () => bientot('La liste'),
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(26)),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 98,
              child: Stack(
                children: [
                  for (final (i, id) in ['moissons', 'jardin', 'banc'].indexed)
                    Align(
                      alignment: Alignment([1.0, .22, -1.0][i], 0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: i == 2 ? const BorderRadius.horizontal(left: Radius.circular(19), right: Radius.circular(9)) : BorderRadius.circular(9),
                          boxShadow: const [BoxShadow(color: Teintes.violet, spreadRadius: 2)],
                        ),
                        child: Couverture(
                          livres[id]!.dessin,
                          largeur: 45.0 + i * 9,
                          sansTitre: i < 2,
                          rayon: i == 2
                              ? const BorderRadius.horizontal(left: Radius.circular(19), right: Radius.circular(9))
                              : const BorderRadius.all(Radius.circular(9)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'POUR COMMENCER',
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                      style: etiquette(couleur: Teintes.blanc),
                    ),
                  ),
                  const SizedBox(height: 7),
                  const TitreGeant(['Des livres', 'sur la foi'], taille: 26, couleur: Teintes.blanc),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              margin: const EdgeInsets.only(right: 4, top: 42),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Teintes.or,
                border: Border.all(color: Teintes.encre, width: contour),
              ),
              child: const Icone('fleche', trait: 2.2, couleur: Teintes.encre),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Titre extends StatelessWidget {
  const _Titre(this.titre, this.voirTout);

  final String titre;
  final VoidCallback voirTout;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(marge, 14, marge, 13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TitreGeant([titre], taille: 34, couleur: Teintes.encre, alignement: Alignment.bottomLeft),
        ),
        Lien('Voir tout', nom: 'Voir tout : $titre', quand: voirTout),
      ],
    ),
  );
}

class _Defilante extends StatelessWidget {
  const _Defilante({required this.hauteur, required this.children});

  final double hauteur;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: hauteur,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: marge),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (_, i) => children[i],
    ),
  );
}

class _Rangee extends StatelessWidget {
  const _Rangee(this.ids, {super.key});

  final List<String> ids;

  @override
  Widget build(BuildContext context) => _Defilante(
    hauteur: 180,
    children: [
      for (final id in ids)
        Appui(
          nom: '${livres[id]!.titre}, de ${livres[id]!.auteur}',
          quand: () => bientot('La page du livre'),
          child: Couverture(livres[id]!.dessin, largeur: 120),
        ),
    ],
  );
}

class _Auteurs extends StatelessWidget {
  const _Auteurs();

  @override
  Widget build(BuildContext context) => _Defilante(
    hauteur: 140,
    children: [
      for (final a in auteurs.map((id) => gens[id]!))
        Appui(
          nom: a.nom,
          quand: () => bientot('La page de l’auteur'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 112,
              height: 140,
              child: Stack(
                children: [
                  Positioned.fill(child: Photo.de(a.photo!)),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00181010), Color(0x8A181010), Color(0xDB181010)],
                          stops: [.26, .52, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 9,
                    right: 6,
                    bottom: 10,
                    child: MediaQuery.withNoTextScaling(
                      child: Builder(
                        builder: (context) {
                          final (l, s) = composer(a.nom, 94, 58, 27);
                          return TitreGeant(l, taille: s, couleur: Teintes.blanc, entete: false);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class _Pensee extends StatelessWidget {
  const _Pensee(this.ouvrir);

  final void Function(Rect) ouvrir;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 22, 12, 0),
    child: Stack(
      children: [
        Builder(
          builder: (carte) => Appui(
            nom: 'Pensée du jour : ${penseeDuJour.lignes.join(' ')}, ${penseeDuJour.source}',
            quand: () {
              final b = carte.findRenderObject()! as RenderBox;
              ouvrir(b.localToGlobal(Offset.zero) & b.size);
            },
            enfonce: .98,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
              decoration: BoxDecoration(color: Teintes.tilleul, borderRadius: BorderRadius.circular(26)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'PENSÉE DU JOUR',
                          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                          style: etiquette(couleur: Teintes.encre),
                        ),
                      ),
                      const Icone('fleche2', taille: 23, trait: 2.2, couleur: Teintes.encre),
                    ],
                  ),
                  const SizedBox(height: 13),
                  TitreGeant(penseeDuJour.lignes, taille: 45, couleur: Teintes.encre),
                  const SizedBox(height: 14),
                  Text(penseeDuJour.source, style: archivo(14, poids: 600, couleur: Teintes.encre, hauteur: 1.2)),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 7,
          bottom: 4,
          child: Appui(
            nom: 'Partager',
            quand: () => ouvrirPartage(context, pensee),
            child: const SizedBox.square(
              dimension: 46,
              child: Center(child: Icone('export', couleur: Teintes.encre)),
            ),
          ),
        ),
      ],
    ),
  );
}

/// La barre noire qui remplace la photo quand on descend.
class _BarreNoire extends StatelessWidget {
  const _BarreNoire({required this.defile, required this.dh, required this.visible});

  final ScrollController defile;
  final double dh;
  final bool Function() visible;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: defile,
    builder: (context, _) {
      final v = visible(), d = Duration(milliseconds: sobre(context) ? 0 : 240);
      const filet = Color(0x80FCFAF5), rien = Color(0x00000000);
      return IgnorePointer(
        ignoring: !v,
        child: ExcludeSemantics(
          excluding: !v,
          child: AnimatedOpacity(
            opacity: v ? 1 : 0,
            duration: d,
            child: AnimatedSlide(
              offset: v ? Offset.zero : const Offset(0, -.2),
              duration: d,
              child: Container(
                height: 92 + dh,
                padding: EdgeInsets.fromLTRB(16, 36 + dh, 12, 0),
                decoration: const BoxDecoration(
                  color: Teintes.encre,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
                ),
                child: Row(
                  children: [
                    const MotSozo(27),
                    const Spacer(),
                    Rond('loupe', nom: 'Rechercher', dessin: 20, fond: rien, bord: filet, couleur: Teintes.blanc, quand: () => bientot('La recherche')),
                    const SizedBox(width: 9),
                    Rond(
                      'cloche',
                      nom: 'Notifications',
                      trait: 1.8,
                      fond: rien,
                      bord: filet,
                      couleur: Teintes.blanc,
                      quand: () => bientot('Les notifications'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
