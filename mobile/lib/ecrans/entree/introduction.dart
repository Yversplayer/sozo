import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';

/// Tout noir, une seule fois. Le logo s'éclaire, sa vague se trace, les mots montent.
class Introduction extends StatefulWidget {
  const Introduction({super.key, required this.fini});

  static const duree = Duration(milliseconds: 2450);

  final VoidCallback fini;

  @override
  State<Introduction> createState() => _IntroductionState();
}

class _IntroductionState extends State<Introduction> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: Introduction.duree);
  bool _parti = false, _dit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_parti) return;
    _parti = true;
    if (sobre(context)) _t.value = 1;
    // Les trois calques d'abord : le logo ne doit pas paraître par morceaux.
    Future.wait([
      for (final n in ['ovale', 'vague', 'plume']) precacheImage(AssetImage('assets/logo/$n.png'), context),
    ]).then((_) async {
      if (!mounted) return;
      if (_t.value == 1) {
        await Future<void>.delayed(const Duration(seconds: 2));
      } else {
        await _t.forward();
      }
      _finir();
    });
  }

  void _finir() {
    if (_dit || !mounted) return;
    _dit = true;
    widget.fini();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  double _entre(double de, double duree, [Curve c = Curves.easeOut]) => c.transform(((_t.value * 2450 - de) / duree).clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context), taille = tenir(const ['Bienvenue', 'dans Sōzō.'], s.width - 32, 86);
    Widget calque(String n) => Image.asset('assets/logo/$n.png', width: 208, height: 208, excludeFromSemantics: true);
    return Semantics(
      label: 'Bienvenue dans SŌZŌ. Toucher pour continuer.',
      button: true,
      excludeSemantics: true,
      onTap: _finir,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finir,
        child: ColoredBox(
          color: TeintesEntree.noir,
          child: AnimatedBuilder(
            animation: _t,
            builder: (context, _) {
              final monte = _entre(980, 760, const Cubic(.3, 0, .1, 1)),
                  plume = _entre(320, 900, const Cubic(.4, 0, .3, 1)),
                  vague = _entre(760, 640, const Cubic(.45, 0, .3, 1)),
                  haut = s.height * .375 - 104;
              return Stack(
                children: [
                  Positioned(
                    left: s.width / 2 - 104,
                    top: haut + (s.height / 2 - 104 - haut) * (1 - monte),
                    width: 208,
                    height: 208,
                    child: Stack(
                      children: [
                        Opacity(opacity: _entre(120, 620), child: calque('ovale')),
                        _Devoile(vague, debut: Alignment.centerLeft, fin: Alignment.centerRight, child: calque('vague')),
                        Opacity(
                          opacity: min(1, plume / .3),
                          child: _Devoile(plume, debut: Alignment.topRight, fin: Alignment.bottomLeft, child: calque('plume')),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: marge,
                    right: 0,
                    bottom: s.height * .115,
                    child: MediaQuery.withNoTextScaling(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (i, l) in const ['Bienvenue', 'dans Sōzō.'].indexed)
                            MotQuiMonte(l, taille: taille, avance: _entre(1120 + i * 120, 700, Courbes.douce), couleur: const Color(0xFFFFFFFF)),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Fait paraître un dessin d'un bord à l'autre.
class _Devoile extends StatelessWidget {
  const _Devoile(this.avance, {required this.debut, required this.fin, required this.child});

  final double avance;
  final Alignment debut, fin;
  final Widget child;

  @override
  Widget build(BuildContext context) => avance >= 1
      ? child
      : avance <= 0
      ? const SizedBox.shrink()
      : ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => LinearGradient(
            begin: debut,
            end: fin,
            colors: const [Color(0xFF000000), Color(0x00000000)],
            stops: [max(0, avance * 1.16 - .16), min(1, avance * 1.16)],
          ).createShader(r),
          child: child,
        );
}

/// Une ligne géante qui se lève derrière un bord invisible.
class MotQuiMonte extends StatelessWidget {
  const MotQuiMonte(this.texte, {super.key, required this.taille, required this.avance, required this.couleur});

  final String texte;
  final double taille, avance;
  final Color couleur;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Align(
      alignment: Alignment.bottomLeft,
      heightFactor: 1,
      child: Transform.translate(
        offset: Offset(0, taille * 1.14 * (1 - avance)),
        child: Text(texte.toUpperCase(), softWrap: false, style: geant(taille, couleur: couleur, hauteur: 1)),
      ),
    ),
  );
}
