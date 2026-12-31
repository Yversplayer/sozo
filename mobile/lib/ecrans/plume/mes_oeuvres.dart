import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../accueil/ecran_accueil.dart' show bientot;
import 'carte.dart';
import 'fiche.dart';
import 'panneaux.dart';

/// Plume, les livres : tout ce qu'on a écrit, ce qu'on écrit, et de quoi commencer.
class EcranOeuvres extends ConsumerStatefulWidget {
  const EcranOeuvres({super.key, required this.defile});

  final ScrollController defile;

  @override
  ConsumerState<EcranOeuvres> createState() => _EcranOeuvresState();
}

class _EcranOeuvresState extends ConsumerState<EcranOeuvres> {
  Statut? _filtre;

  /// Changer de filtre depuis le haut réduit ramène au début de la liste, pas tout en haut de la page.
  void _filtrer(Statut? s) {
    final d = widget.defile;
    if (d.hasClients && d.offset > _seuil + 2) d.jumpTo(_seuil + 2);
    setState(() => _filtre = s);
  }

  double _seuil = 268;

  /// Une œuvre créée se montre tout de suite : la liste entière, depuis le haut.
  Future<void> _nouvelle() async {
    if (await ouvrirFiche(context) != true || !mounted) return;
    setState(() => _filtre = null);
    if (widget.defile.hasClients) widget.defile.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final sur = MediaQuery.viewPaddingOf(context), dh = max(0.0, sur.top - 36), k = min(1.15, MediaQuery.sizeOf(context).width / 360);
    final etat = ref.watch(etatProvider), mes = etat.oeuvres, maintenant = ref.watch(maintenantProvider)(), toutes = mes.visibles;
    final salut = '${ref.watch(salutProvider).mots}, ${etat.compte?.prenom ?? ''}.';
    _seuil = 268 + (k - 1) * 138;
    // Une seule page qui défile, vide ou pleine : elle garde le même contrôleur.
    final vide = toutes.isEmpty;
    final liste = mes.liste(_filtre, maintenant), compte = {for (final s in Statut.values) s: toutes.where((o) => o.statut == s).length};
    int n(Statut? s) => s == null ? toutes.length : compte[s]!;
    return ColoredBox(
      color: Teintes.papier,
      child: Stack(
        children: [
          CustomScrollView(
            controller: widget.defile,
            physics: const ClampingScrollPhysics(),
            slivers: [
              if (vide)
                SliverToBoxAdapter(
                  child: _PremiereFois(nouvelle: _nouvelle, salut: salut, dh: dh, k: k, bas: sur.bottom),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      const Positioned(left: 0, right: 0, top: 0, bottom: 29, child: _FondTete()),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Tete(dh: dh, k: k, phrase: '$salut Votre histoire vous attend.', marge: 10),
                          const SizedBox(height: 6),
                          _Chiffres(choisi: _filtre, n: n, quand: _filtrer),
                        ],
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(marge, 11, marge, 10),
                  sliver: SliverToBoxAdapter(
                    child: GrandBouton('Nouvelle œuvre', icone: 'plus', hauteur: 52, quand: _nouvelle),
                  ),
                ),
                if (liste.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
                      child: Text('Rien ici pour l’instant.', style: literata(21, couleur: Teintes.encre)),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: marge),
                    sliver: SliverList.separated(
                      itemCount: liste.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) =>
                          CarteOeuvre(liste[i], key: ValueKey(liste[i].id), maintenant: maintenant, grande: i == 0 && _filtre == null && mes.tri == Tri.recent),
                    ),
                  ),
                if (mes.exemples)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, marge, 0),
                      // Le rond « + » est à droite : le lien reste à gauche, sous la phrase.
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Des œuvres d’exemple, pour l’essai.', style: archivo(13, couleur: Teintes.gris, hauteur: 1.35)),
                          Row(
                            children: [
                              Lien(
                                'Les retirer',
                                nom: 'Retirer les œuvres d’exemple',
                                retrait: 0,
                                alignement: Alignment.centerLeft,
                                quand: () => montrerExemples(ref.read(etatProvider.notifier), false),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverToBoxAdapter(child: SizedBox(height: 116 + sur.bottom)),
              ],
            ],
          ),
          if (!vide) ...[
            _HautReduit(defile: widget.defile, seuil: _seuil, dh: dh, choisi: _filtre, n: n, quand: _filtrer),
            Positioned(
              right: marge,
              bottom: 94 + sur.bottom,
              child: _Paraitre(
                defile: widget.defile,
                seuil: _seuil + 92,
                de: const Offset(0, 0),
                echelle: .6,
                child: Appui(
                  nom: 'Nouvelle œuvre',
                  quand: _nouvelle,
                  child: Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Teintes.violet,
                      boxShadow: [BoxShadow(color: Teintes.papier, spreadRadius: 4)],
                    ),
                    child: const Icone('plus', taille: 30, trait: 2.8, couleur: Color(0xFFFFFFFF)),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FondTete extends StatelessWidget {
  const _FondTete();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: Teintes.lilas,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
    ),
  );
}

/// Le haut de la page : la bascule, la loupe, les trois points, le titre et sa photo.
class _Tete extends StatelessWidget {
  const _Tete({required this.dh, required this.k, required this.phrase, required this.marge});

  final double dh, k, marge;
  final String phrase;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 42 + dh, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _Bascule(),
            const Spacer(),
            Rond('loupe', nom: 'Chercher dans mes œuvres', trait: 2.1, quand: () => ouvrirRecherche(context)),
            const SizedBox(width: 8),
            const _Points(),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Transform.translate(
              offset: const Offset(-1, 0),
              child: TitreGeant(const ['Mes'], taille: 79 * k, couleur: Teintes.encre, entete: false),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                // La photo est agrandie : on voit la main et la page, pas toute la pièce.
                child: SizedBox(
                  height: 60,
                  child: LayoutBuilder(
                    builder: (_, c) {
                      final l = max(c.maxWidth * 1.72, 90.0);
                      return OverflowBox(
                        minWidth: l,
                        maxWidth: l,
                        minHeight: l / 1.5,
                        maxHeight: l / 1.5,
                        alignment: const Alignment(.28, .32),
                        child: const Photo('trail-ecriture'),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        Transform.translate(
          offset: const Offset(-1, 0),
          child: TitreGeant(const ['Œuvres'], taille: 79 * k, couleur: Teintes.encre, entete: false),
        ),
        Padding(
          padding: EdgeInsets.only(top: marge, left: 2),
          child: Text(phrase, style: archivo(14.5, poids: 600, couleur: Teintes.encre)),
        ),
      ],
    ),
  );
}

class _Points extends StatelessWidget {
  const _Points();

  @override
  Widget build(BuildContext context) =>
      Rond('points', nom: 'Trier, ranger, importer', dessin: 22, trait: .1, plein: Teintes.encre, quand: () => ouvrirTri(context));
}

/// Les livres d'un côté, les textes courts de l'autre.
class _Bascule extends StatelessWidget {
  const _Bascule();

  @override
  Widget build(BuildContext context) {
    Widget un(String t, bool ici, VoidCallback quand) => Appui(
      nom: t,
      choisi: ici,
      quand: quand,
      child: SizedBox(
        height: 46,
        child: Center(
          widthFactor: 1,
          child: Container(
            height: 35,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: ici ? Teintes.encre : null, borderRadius: BorderRadius.circular(18)),
            child: Text(
              t,
              style: archivo(13.5, poids: ici ? 700 : 650, couleur: ici ? Teintes.blanc : Teintes.encre, hauteur: 1),
            ),
          ),
        ),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Teintes.blanc.withValues(alpha: .45),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: Teintes.encre, width: contour),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.5),
            child: Row(mainAxisSize: MainAxisSize.min, children: [un('Œuvres', true, () {}), un('Textes', false, () => bientot('Vos textes courts'))]),
          ),
        ],
      ),
    );
  }
}

const _filtres = [null, ...Statut.values];
String _nomFiltre(Statut? s) => s?.pluriel ?? 'Toutes';

/// Les cinq chiffres, à cheval sur la tête. En toucher un ne montre que ces œuvres.
class _Chiffres extends StatelessWidget {
  const _Chiffres({required this.choisi, required this.n, required this.quand});

  final Statut? choisi;
  final int Function(Statut?) n;
  final void Function(Statut?) quand;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: Container(
      height: 58,
      margin: const EdgeInsets.symmetric(horizontal: marge),
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(18)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in _filtres.indexed)
            Expanded(
              child: Appui(
                nom: '${_nomFiltre(s)}, ${n(s)}',
                choisi: s == choisi,
                enfonce: 1,
                quand: () => quand(s),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: sobre(context) ? 0 : 200),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: s == choisi ? Teintes.encre : Teintes.blanc,
                    border: i == 0
                        ? null
                        : const Border(
                            left: BorderSide(color: Teintes.encre, width: contour),
                          ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${n(s)}', style: archivo(28, poids: 900, largeur: 62, couleur: s == choisi ? Teintes.blanc : Teintes.encre, hauteur: .9)),
                        const SizedBox(height: 3),
                        Text(_nomFiltre(s), style: archivo(11, poids: 650, couleur: s == choisi ? Teintes.blanc : Teintes.encre, hauteur: 1, espace: -.01)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Ce qui se montre une fois qu'on est descendu : invisible, on ne peut ni le toucher ni l'entendre.
class _Paraitre extends StatelessWidget {
  const _Paraitre({required this.defile, required this.seuil, required this.de, this.echelle = 1, required this.child});

  final ScrollController defile;
  final double seuil, echelle;
  final Offset de;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: defile,
    child: child,
    builder: (context, child) {
      final v = defile.hasClients && defile.offset > seuil, d = Duration(milliseconds: sobre(context) ? 0 : 240);
      return IgnorePointer(
        ignoring: !v,
        child: ExcludeSemantics(
          excluding: !v,
          child: AnimatedOpacity(
            opacity: v ? 1 : 0,
            duration: d,
            child: AnimatedSlide(
              offset: v ? Offset.zero : de,
              duration: d,
              child: AnimatedScale(scale: v ? 1 : echelle, duration: d, child: child),
            ),
          ),
        ),
      );
    },
  );
}

/// La tête, réduite : le titre sur une ligne, et les filtres en pastilles.
class _HautReduit extends StatelessWidget {
  const _HautReduit({required this.defile, required this.seuil, required this.dh, required this.choisi, required this.n, required this.quand});

  final ScrollController defile;
  final double seuil, dh;
  final Statut? choisi;
  final int Function(Statut?) n;
  final void Function(Statut?) quand;

  @override
  Widget build(BuildContext context) => _Paraitre(
    defile: defile,
    seuil: seuil,
    de: const Offset(0, -.12),
    child: Container(
      height: 156 + dh,
      padding: EdgeInsets.only(top: 44 + dh),
      decoration: const BoxDecoration(
        color: Teintes.lilas,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(marge, 0, marge, 10),
            child: Row(
              children: [
                Expanded(child: TitreGeant(['Mes œuvres'], taille: 36, couleur: Teintes.encre, entete: false)),
                SizedBox(width: 12),
                _Points(),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: marge),
              itemCount: _filtres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final s = _filtres[i], ici = s == choisi, couleur = ici ? Teintes.blanc : Teintes.encre;
                return MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Appui(
                    nom: '${_nomFiltre(s)}, ${n(s)}',
                    choisi: ici,
                    quand: () => quand(s),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: sobre(context) ? 0 : 200),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ici ? Teintes.encre : Teintes.blanc,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Teintes.encre, width: contour),
                      ),
                      child: Row(
                        children: [
                          Text(_nomFiltre(s), style: archivo(14, poids: 650, couleur: couleur, hauteur: 1.2)),
                          const SizedBox(width: 7),
                          Text('${n(s)}', style: archivo(14, poids: 850, couleur: couleur, hauteur: 1.2)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

/// Rien d'écrit encore : pas de zéros, une invitation.
class _PremiereFois extends StatelessWidget {
  const _PremiereFois({required this.nouvelle, required this.salut, required this.dh, required this.k, required this.bas});

  final VoidCallback nouvelle;
  final String salut;
  final double dh, k, bas;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Stack(
        children: [
          const Positioned.fill(child: _FondTete()),
          Padding(
            padding: const EdgeInsets.only(bottom: 31),
            child: _Tete(dh: dh, k: k, phrase: '$salut Tout commence ici.', marge: 13),
          ),
        ],
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(marge, 18, marge, 14),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 19),
        decoration: BoxDecoration(color: Teintes.tilleul, borderRadius: BorderRadius.circular(26)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitreGeant(['La première', 'phrase a le', 'droit d’être', 'mauvaise.'], taille: 47, couleur: Teintes.encre),
            const SizedBox(height: 15),
            Text('Vous la changerez demain.', style: archivo(14.5, poids: 650, couleur: Teintes.encre)),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(marge, 0, marge, 116 + bas),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GrandBouton('Nouvelle œuvre', icone: 'plus', hauteur: 56, taille: 23, quand: nouvelle),
            const SizedBox(height: 9),
            BoutonSimple('Importer un texte', quand: () => bientot('Importer un texte')),
          ],
        ),
      ),
    ],
  );
}
