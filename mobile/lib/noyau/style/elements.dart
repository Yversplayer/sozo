import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'couleurs.dart';
import 'icones.dart';
import 'textes.dart';

/// Vrai quand la personne, ou son téléphone, demande moins de mouvements.
bool sobre(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Les signes du téléphone, clairs ou foncés selon ce qui est derrière eux.
SystemUiOverlayStyle signes({required bool hautClair, required bool basClair}) => SystemUiOverlayStyle(
  statusBarColor: const Color(0x00000000),
  statusBarIconBrightness: hautClair ? Brightness.light : Brightness.dark,
  statusBarBrightness: hautClair ? Brightness.dark : Brightness.light,
  systemNavigationBarColor: const Color(0x00000000),
  systemNavigationBarIconBrightness: basClair ? Brightness.light : Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

/// Un cœur ou un pouce qu'on allume bat une fois.
final battement = TweenSequence([
  TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 35),
  TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 65),
]);

/// Tout ce qui se touche s'enfonce un peu, sans onde de couleur, et porte un nom lu à voix haute.
class Appui extends StatefulWidget {
  const Appui({
    super.key,
    required this.nom,
    required this.quand,
    required this.child,
    this.enfonce = .96,
    this.choisi,
    this.lireContenu = false,
    this.maintenu,
  });

  final String nom;
  final VoidCallback? quand;

  /// Un appui long. Ce qu'il fait existe toujours aussi par un bouton.
  final VoidCallback? maintenu;
  final Widget child;
  final double enfonce;
  final bool? choisi;
  final bool lireContenu;

  @override
  State<Appui> createState() => _AppuiState();
}

class _AppuiState extends State<Appui> {
  bool _bas = false;

  void _presser(bool b) => setState(() => _bas = b);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: widget.quand != null,
    label: widget.lireContenu ? null : widget.nom,
    selected: widget.choisi,
    excludeSemantics: !widget.lireContenu,
    onTap: widget.quand,
    onLongPress: widget.maintenu,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.quand == null ? null : (_) => _presser(true),
      onTapUp: (_) => _presser(false),
      onTapCancel: () => _presser(false),
      onTap: widget.quand,
      onLongPress: widget.maintenu,
      child: AnimatedScale(scale: _bas && !sobre(context) ? widget.enfonce : 1, duration: const Duration(milliseconds: 140), child: widget.child),
    ),
  );
}

/// Le bouton rond. On le touche sur 48 au moins, même s'il est dessiné plus petit.
class Rond extends StatelessWidget {
  const Rond(
    this.icone, {
    super.key,
    required this.nom,
    required this.quand,
    this.taille = 46,
    this.dessin = 21,
    this.trait = 2,
    this.fond = Teintes.blanc,
    this.bord = Teintes.encre,
    this.couleur = Teintes.encre,
    this.plein,
    this.point = false,
    this.choisi,
  });

  final String icone, nom;
  final VoidCallback? quand;
  final double taille, dessin, trait;
  final Color fond, bord, couleur;
  final Color? plein;
  final bool point;
  final bool? choisi;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom,
    quand: quand,
    choisi: choisi,
    child: Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fond,
        border: Border.all(color: bord, width: contour),
      ),
      child: Icone(icone, taille: dessin, trait: trait, couleur: couleur, plein: plein),
    ),
  );
}

/// Un mot souligné, pour aller plus loin. Il se touche sur 44 de haut.
class Lien extends StatelessWidget {
  const Lien(
    this.texte, {
    super.key,
    required this.quand,
    this.nom,
    this.couleur = Teintes.encre,
    this.taille = 14,
    this.retrait = 12,
    this.alignement = Alignment.bottomRight,
  });

  final String texte;
  final String? nom;
  final double retrait;
  final Alignment alignement;
  final VoidCallback quand;
  final Color couleur;
  final double taille;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom ?? texte,
    quand: quand,
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: EdgeInsets.only(left: retrait),
      alignment: alignement,
      child: Text(
        texte,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
        style: archivo(taille, poids: 650, couleur: couleur, hauteur: 1.2, trait: TextDecoration.underline),
      ),
    ),
  );
}

/// Le grand bouton : violet, une seule fois par écran.
class GrandBouton extends StatelessWidget {
  const GrandBouton(this.texte, {super.key, required this.quand, this.hauteur = 54, this.icone, this.fin, this.taille = 21, this.lilas = false});

  final String texte;

  /// Une icône avant le texte, ou après.
  final String? icone, fin;
  final VoidCallback quand;
  final double hauteur, taille;

  /// Lilas à contour, quand l'écran invite plus qu'il ne demande.
  final bool lilas;

  @override
  Widget build(BuildContext context) {
    final encre = lilas ? Teintes.encre : const Color(0xFFFFFFFF);
    final mots = Text(
      texte.toUpperCase(),
      textAlign: TextAlign.center,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
      style: bouton(taille, couleur: encre),
    );
    return Appui(
      nom: texte,
      quand: quand,
      child: Container(
        constraints: BoxConstraints(minHeight: hauteur),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: lilas ? Teintes.lilas : Teintes.violet,
          borderRadius: BorderRadius.circular(hauteur / 2),
          border: lilas ? Border.all(color: Teintes.encre, width: contour) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone case final i?) ...[Icone(i, taille: taille + 3, trait: 3, couleur: encre), const SizedBox(width: 10)],
            Flexible(
              // Suivi d'une icône, il reste sur une ligne : il rétrécit plutôt que de se couper.
              child: fin == null ? mots : FittedBox(fit: BoxFit.scaleDown, child: mots),
            ),
            if (fin case final i?) ...[const SizedBox(width: 12), Icone(i, taille: taille + 2, trait: 2.6, couleur: encre)],
          ],
        ),
      ),
    );
  }
}

/// Le second bouton : un simple contour.
class BoutonSimple extends StatelessWidget {
  const BoutonSimple(this.texte, {super.key, required this.quand, this.hauteur = 48, this.icone});

  final String texte;
  final String? icone;
  final VoidCallback quand;
  final double hauteur;

  @override
  Widget build(BuildContext context) => Appui(
    nom: texte,
    quand: quand,
    child: Container(
      constraints: BoxConstraints(minHeight: hauteur),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(hauteur / 2),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icone case final i?) ...[Icone(i, taille: 21, couleur: Teintes.encre), const SizedBox(width: 9)],
          Flexible(
            child: Text(
              texte,
              textAlign: TextAlign.center,
              style: archivo(15, poids: 650, couleur: Teintes.encre, hauteur: 1.2),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Un cadre à contour, pour des lignes à toucher.
class Lignes extends StatelessWidget {
  const Lignes(this.lignes, {super.key});

  final List<Widget> lignes;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Teintes.blanc,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Teintes.encre, width: contour),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: lignes),
  );
}

/// Une ligne à toucher, dans un cadre à contour.
class LigneAction extends StatelessWidget {
  const LigneAction(
    this.icone,
    this.texte, {
    super.key,
    required this.quand,
    this.premiere = false,
    this.fin,
    this.note,
    this.valeur,
    this.choisi,
    this.couleur = Teintes.encre,
  });

  final String? icone;
  final String texte;

  /// L'icône au bout de la ligne.
  final String? fin;

  /// Une précision, sous le texte. Une valeur, à droite.
  final String? note, valeur;
  final VoidCallback quand;
  final bool premiere;
  final bool? choisi;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Appui(
    nom: [texte, ?note, ?valeur].join(', '),
    quand: quand,
    choisi: choisi,
    enfonce: 1,
    child: Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: choisi == true ? Teintes.lilas : null,
        border: premiere
            ? null
            : const Border(
                top: BorderSide(width: contour, color: Teintes.encre),
              ),
      ),
      child: Row(
        children: [
          if (icone case final i?) ...[Icone(i, taille: 23, couleur: couleur), const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texte,
                  // Un mot long ne se coupe pas en deux, même en très grands caractères.
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: valeur == null ? 1.7 : 1.5),
                  style: archivo(16, poids: 700, couleur: couleur, hauteur: 1.2),
                ),
                if (note case final n?) Text(n, style: archivo(12.5, couleur: couleur.withValues(alpha: .84), hauteur: 1.3)),
              ],
            ),
          ),
          if (valeur case final v?)
            Text(
              v,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
              style: archivo(15, poids: 600, couleur: couleur, hauteur: 1.2),
            ),
          if (fin case final f?) ...[const SizedBox(width: 8), Icone(f, taille: 20, couleur: couleur)],
        ],
      ),
    ),
  );
}

/// Une phrase courte, en bas, trois secondes. Une seule à la fois. Avec « Annuler » quand on peut revenir en arrière.
typedef Avis = ({String texte, VoidCallback? annuler});
final message = ValueNotifier<Avis?>(null);
int _tour = 0;
void dire(String t, {VoidCallback? annuler}) {
  message.value = (texte: t, annuler: annuler);
  final moi = ++_tour;
  Future<void>.delayed(Duration(milliseconds: annuler == null ? 3200 : 5000), () {
    if (moi == _tour) message.value = null;
  });
}

class Message extends StatelessWidget {
  const Message({super.key, this.bas = 98, this.dessus = 0, this.nuit = false});

  final double bas;

  /// La hauteur de ce qui est posé sur le clavier.
  final double dessus;

  /// Sur une page noire, il s'éclaircit pour qu'on le voie.
  final bool nuit;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: message,
    builder: (context, t, _) {
      final dessous = MediaQuery.viewInsetsOf(context).bottom, barre = MediaQuery.viewPaddingOf(context).bottom;
      return Positioned(
        left: 14,
        right: 14,
        bottom: dessous > 0 ? dessous + 14 + dessus : bas + barre + dessus,
        child: IgnorePointer(
          ignoring: t?.annuler == null,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: sobre(context) ? 0 : 200),
            child: t == null
                ? const SizedBox.shrink()
                : Semantics(
                    key: ValueKey(t),
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 18, vertical: t.annuler == null ? 15 : 2),
                      decoration: BoxDecoration(color: nuit ? const Color(0xFF3D3530) : Teintes.encre, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(typo(t.texte), style: archivo(15, couleur: Teintes.blanc)),
                          ),
                          if (t.annuler case final annuler?)
                            Appui(
                              nom: 'Annuler',
                              quand: () {
                                message.value = null;
                                annuler();
                              },
                              child: Container(
                                height: 48,
                                alignment: Alignment.center,
                                padding: const EdgeInsets.only(left: 14),
                                child: Text('Annuler', style: archivo(15, poids: 750, couleur: Teintes.orchidee)),
                              ),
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

/// Un petit panneau, juste à la hauteur de ce qu'il contient. Il se ferme comme l'autre.
/// Avec [large], ce qu'il contient va d'un bord à l'autre et règle ses propres marges.
/// À la place du titre, [tete] peut porter autre chose : une couverture, par exemple.
Future<void> ouvrirBas(BuildContext context, {(List<String>, double)? titre, Widget? tete, required Widget enfant, double dessous = 26, bool large = false}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      barrierColor: const Color(0x80181010),
      barrierLabel: 'Fermer',
      sheetAnimationStyle: sobre(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(curve: Courbes.douce, duration: Duration(milliseconds: 340), reverseDuration: Duration(milliseconds: 220)),
      builder: (context) => Container(
        // Le clavier pousse le panneau, qui prend alors toute la place qui reste.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.viewInsetsOf(context).bottom > 0
              ? MediaQuery.sizeOf(context).height - MediaQuery.viewPaddingOf(context).top - 6
              : MediaQuery.sizeOf(context).height * .88,
        ),
        decoration: const BoxDecoration(
          color: Teintes.papier,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          12,
          0,
          MediaQuery.viewInsetsOf(context).bottom > 0 ? MediaQuery.viewInsetsOf(context).bottom + 12 : dessous + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: Teintes.encre, borderRadius: BorderRadius.circular(3)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(marge, 16, marge, 17),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child:
                        tete ??
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: TitreGeant(titre!.$1, taille: titre.$2, couleur: Teintes.encre),
                        ),
                  ),
                  const SizedBox(width: 12),
                  Rond('croix', nom: 'Fermer', quand: () => Navigator.of(context).pop()),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: large ? 0 : marge),
                child: enfant,
              ),
            ),
          ],
        ),
      ),
    );

/// Un panneau qui monte du bas : il se ferme par la croix, en touchant à côté, en le tirant, ou par le retour d'Android.
Future<void> ouvrirPanneau(BuildContext context, {required String titre, double taille = 46, required Widget Function(ScrollController) contenu}) {
  final calme = sobre(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0x00000000),
    barrierColor: const Color(0x80181010),
    barrierLabel: 'Fermer',
    sheetAnimationStyle: calme
        ? AnimationStyle.noAnimation
        : const AnimationStyle(curve: Courbes.douce, duration: Duration(milliseconds: 340), reverseDuration: Duration(milliseconds: 220)),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .88,
      maxChildSize: .88,
      minChildSize: .5,
      builder: (context, defile) => Container(
        decoration: const BoxDecoration(
          color: Teintes.papier,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: marge),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: Teintes.encre, borderRadius: BorderRadius.circular(3)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: TitreGeant([titre], taille: taille, couleur: Teintes.encre),
                  ),
                  const SizedBox(width: 12),
                  Rond('croix', nom: 'Fermer', quand: () => Navigator.of(context).pop()),
                ],
              ),
            ),
            Expanded(child: contenu(defile)),
          ],
        ),
      ),
    ),
  );
}

/// Couper, Copier, Coller : le menu d'un mot choisi, dans nos caractères et non dans ceux du téléphone.
Widget menuTexte(List<ContextMenuButtonItem> choix, TextSelectionToolbarAnchors ou) => Builder(
  builder: (context) => TextSelectionToolbar(
    anchorAbove: ou.primaryAnchor,
    anchorBelow: ou.secondaryAnchor ?? ou.primaryAnchor,
    toolbarBuilder: (_, enfant) => Material(
      color: Teintes.blanc,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Teintes.encre, width: contour),
      ),
      child: enfant,
    ),
    children: [
      for (final (i, c) in choix.indexed)
        TextSelectionToolbarTextButton(
          padding: TextSelectionToolbarTextButton.getPadding(i, choix.length),
          alignment: AlignmentDirectional.centerStart,
          onPressed: c.onPressed,
          child: Text(AdaptiveTextSelectionToolbar.getButtonLabel(context, c), style: archivo(14.5, poids: 650, couleur: Teintes.encre)),
        ),
    ],
  ),
);

/// Le même menu, pour un champ simple.
Widget menuChamp(BuildContext context, EditableTextState champ) => menuTexte(champ.contextMenuButtonItems, champ.contextMenuAnchors);
