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

/// Tout ce qui se touche s'enfonce un peu, sans onde de couleur, et porte un nom lu à voix haute.
class Appui extends StatefulWidget {
  const Appui({super.key, required this.nom, required this.quand, required this.child, this.enfonce = .96, this.choisi, this.lireContenu = false});

  final String nom;
  final VoidCallback? quand;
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
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.quand == null ? null : (_) => _presser(true),
      onTapUp: (_) => _presser(false),
      onTapCancel: () => _presser(false),
      onTap: widget.quand,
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
  const Lien(this.texte, {super.key, required this.quand, this.nom, this.couleur = Teintes.encre, this.taille = 14});

  final String texte;
  final String? nom;
  final VoidCallback quand;
  final Color couleur;
  final double taille;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom ?? texte,
    quand: quand,
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.only(left: 12),
      alignment: Alignment.bottomRight,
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
  const GrandBouton(this.texte, {super.key, required this.quand, this.hauteur = 54});

  final String texte;
  final VoidCallback quand;
  final double hauteur;

  @override
  Widget build(BuildContext context) => Appui(
    nom: texte,
    quand: quand,
    child: Container(
      constraints: BoxConstraints(minHeight: hauteur),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(hauteur / 2)),
      child: Text(
        texte.toUpperCase(),
        textAlign: TextAlign.center,
        style: bouton(21, couleur: const Color(0xFFFFFFFF)),
      ),
    ),
  );
}

/// Une ligne à toucher, dans un cadre à contour.
class LigneAction extends StatelessWidget {
  const LigneAction(this.icone, this.texte, {super.key, required this.quand, this.premiere = false});

  final String icone, texte;
  final VoidCallback quand;
  final bool premiere;

  @override
  Widget build(BuildContext context) => Appui(
    nom: texte,
    quand: quand,
    enfonce: 1,
    child: Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: premiere
            ? null
            : const Border(
                top: BorderSide(width: contour, color: Teintes.encre),
              ),
      ),
      child: Row(
        children: [
          Icone(icone, taille: 23, couleur: Teintes.encre),
          const SizedBox(width: 14),
          Expanded(
            child: Text(texte, style: archivo(16, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
          ),
        ],
      ),
    ),
  );
}

/// Une phrase courte, en bas, trois secondes. Une seule à la fois.
final message = ValueNotifier<String?>(null);
int _tour = 0;
void dire(String t) {
  message.value = t;
  final moi = ++_tour;
  Future<void>.delayed(const Duration(milliseconds: 3200), () {
    if (moi == _tour) message.value = null;
  });
}

class Message extends StatelessWidget {
  const Message({super.key, this.bas = 98});

  final double bas;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: message,
    builder: (context, t, _) {
      final dessous = MediaQuery.viewInsetsOf(context).bottom, barre = MediaQuery.viewPaddingOf(context).bottom;
      return Positioned(
        left: 14,
        right: 14,
        bottom: dessous > 0 ? dessous + 14 : bas + barre,
        child: IgnorePointer(
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: sobre(context) ? 0 : 200),
            child: t == null
                ? const SizedBox.shrink()
                : Semantics(
                    key: ValueKey(t),
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                      decoration: BoxDecoration(color: Teintes.encre, borderRadius: BorderRadius.circular(20)),
                      child: Text(typo(t), style: archivo(15, couleur: Teintes.blanc)),
                    ),
                  ),
          ),
        ),
      );
    },
  );
}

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
