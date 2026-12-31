import 'dart:math';
import 'dart:ui' show Gradient;

import 'package:flutter/widgets.dart' hide Gradient;

import 'couleurs.dart';
import 'icones.dart';
import 'textes.dart';

// La plume du logo officiel (docs/logo/sozo-icone.svg) : ses deux côtés, et une tige qui s'amincit entre eux.
final _grandCote = tracer(
  'M514.1,201.2C586.9,233.3 642.5,301.7 659.7,380.9C666.1,413 662.9,443 651.1,472.9C662.9,461.2 673.6,446.2 681.1,426.9C683.2,502.9 652.2,565 569.8,609.9C597.6,605.6 622.2,594.9 644.7,574.6C616.9,637.7 559.1,676.2 488.5,694.4C458.5,701.9 435,710.5 413.6,725.5C428.5,704.1 449.9,684.8 475.6,661.3C544.1,599.2 595.5,513.6 595.5,404.5C595.5,325.3 565.5,254.7 514.1,201.2Z',
);
final _petitCote = tracer(
  'M531.3,241.8C552.7,282.5 559.1,323.1 550.5,359.5C542,394.8 530.2,417.3 534.5,454.8C527,441.9 520.6,428 519.5,409.8C483.1,441.9 463.9,483.6 467.1,554.3C458.5,542.5 453.1,529.7 452.1,513.6C416.8,556.4 397.5,603.5 400.7,654.8C401.8,682.7 400.7,699.8 394.3,714.8C413.6,691.2 436,669.8 461.7,646.3C529.1,586.4 577.3,502.9 578.3,404.5C579.4,342.4 562.3,286.8 531.3,241.8Z',
);
final _tige = tracer(
  'M301.5,837.3L313.9,825.3L326.5,813.0L338.8,800.3L350.6,786.8L362.6,773.3L374.6,759.8L386.8,746.3L399.1,733.0L411.5,719.8L423.9,706.9L436.4,694.3L449.0,682.0L461.6,670.1L474.1,658.4L487.4,645.6L500.3,632.2L512.5,618.0L524.0,603.3L534.8,588.0L544.9,572.2L554.1,555.7L562.4,538.6L569.7,521.0L576.1,502.9L581.4,484.2L585.6,464.9L588.7,445.1L590.5,424.8L591.1,404.1L590.7,392.1L589.9,380.4L588.6,368.8L587.1,357.3L585.1,346.0L582.8,334.9L580.2,324.0L577.2,313.2L573.9,302.7L570.3,292.3L566.4,282.2L562.2,272.2L557.8,262.6L553.0,253.1L548.0,244.0L548.0,244.0L552.3,253.5L556.4,263.2L560.3,273.0L563.9,283.1L567.2,293.3L570.3,303.7L573.0,314.3L575.5,325.1L577.6,336.0L579.3,347.0L580.8,358.2L581.9,369.5L582.6,380.9L582.9,392.4L582.9,403.9L581.8,424.2L579.6,443.9L576.1,463.0L571.6,481.6L566.1,499.6L559.5,517.0L552.0,533.8L543.6,550.1L534.4,565.8L524.3,580.8L513.6,595.4L502.1,609.3L490.0,622.6L477.3,635.3L463.9,647.6L451.2,659.1L438.6,671.4L426.1,684.0L413.7,697.0L401.3,710.3L389.1,723.8L376.9,737.4L364.9,751.2L353.0,764.9L341.2,778.7L329.6,792.4L318.8,806.5L308.6,820.7L298.5,834.7Z',
);

/// La plume de SŌZŌ, entièrement violette. Couchée dans un titre, debout au centre des onglets.
class Plume extends StatelessWidget {
  const Plume(this.largeur, {super.key, this.couchee = false, this.doree = false});

  final double largeur;
  final bool couchee, doree;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(largeur, couchee ? largeur * 32 / 70 : largeur), painter: _DessinPlume(couchee, doree)),
  );
}

class _DessinPlume extends CustomPainter {
  const _DessinPlume(this.couchee, this.doree);

  final bool couchee, doree;

  static Paint _degrade(Offset de, Offset vers, Color c, Color d) => Paint()..shader = Gradient.linear(de, vers, [c, d]);

  @override
  void paint(Canvas c, Size s) {
    c
      ..translate(s.width / 2, s.height / 2)
      ..scale(s.width / (couchee ? 700 : 680))
      ..translate(couchee ? 31 : 0, couchee ? -23 : 0)
      ..rotate((couchee ? 60 : 8) * pi / 180);
    couchee ? c.translate(-478, -522) : c.translate(-490, -520);
    c
      ..drawPath(
        _grandCote,
        _degrade(const Offset(560, 230), const Offset(560, 700), doree ? Teintes.or : Teintes.violetVif, doree ? Teintes.orFonce : Teintes.violetProfond),
      )
      ..drawPath(
        _petitCote,
        _degrade(const Offset(540, 250), const Offset(420, 700), doree ? Teintes.orClair : Teintes.orchidee, doree ? Teintes.or : Teintes.violetMoyen),
      )
      ..drawPath(_tige, Paint()..color = doree ? Teintes.orClair : Teintes.violetNoir);
  }

  @override
  bool shouldRepaint(_DessinPlume o) => o.couchee != couchee || o.doree != doree;
}

/// SŌZŌ en lettres dessinées, dans un repère de 1960 sur 860. Les deux barres des O sont en orchidée.
void peindreMot(Canvas c, {Color lettres = const Color(0xFFFFFFFF), Color barres = Teintes.orchidee}) {
  final t = TextPainter(
    text: TextSpan(
      text: 'SOZO',
      style: archivo(1000, poids: 900, largeur: 62, couleur: lettres, hauteur: 1),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  t.paint(c, Offset(0, 833 - t.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  t.dispose();
  final p = Paint()..color = barres;
  for (final x in [598.0, 1587.0]) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, -14, 296, 88), const Radius.circular(14)), p);
  }
}

class MotSozo extends StatelessWidget {
  const MotSozo(this.hauteur, {super.key, this.lettres = const Color(0xFFFFFFFF), this.barres = Teintes.orchidee});

  final double hauteur;
  final Color lettres, barres;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'SŌZŌ',
    child: CustomPaint(size: Size(hauteur * 1960 / 860, hauteur), painter: _Mot(lettres, barres)),
  );
}

class _Mot extends CustomPainter {
  const _Mot(this.lettres, this.barres);

  final Color lettres, barres;

  @override
  void paint(Canvas c, Size s) {
    c
      ..scale(s.height / 860)
      ..translate(0, 20);
    peindreMot(c, lettres: lettres, barres: barres);
  }

  @override
  bool shouldRepaint(_Mot o) => o.lettres != lettres || o.barres != barres;
}

/// Sur la photo de l'accueil : SŌZŌ debout, et la lumière violette qui part du Z et descend jusqu'au livre.
class Signature extends StatelessWidget {
  const Signature({super.key, this.dh = 0});

  /// Ce que la barre du téléphone prend de plus en haut : le mot descend d'autant.
  final double dh;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'SŌZŌ',
    child: CustomPaint(painter: _Signature(dh), size: Size.infinite),
  );
}

class _Signature extends CustomPainter {
  const _Signature(this.dh);

  final double dh;

  void _repere(Canvas c) => c
    ..translate(97, 46 + dh)
    ..rotate(pi / 2)
    ..scale(.098);

  @override
  void paint(Canvas c, Size s) {
    double g(double y) => 1208 - .45 * (y - 340);
    const haut = 757.0, bas = -2700.0;
    c.save();
    _repere(c);
    c.drawPath(
      Path()..addPolygon([Offset(g(haut), haut), Offset(g(haut) + 195, haut), Offset(g(bas) + 195, bas), Offset(g(bas), bas)], true),
      Paint()
        ..blendMode = BlendMode.screen
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Teintes.violet.withValues(alpha: 0),
            Teintes.violet.withValues(alpha: .45),
            Teintes.orchidee.withValues(alpha: .56),
            Teintes.orchidee.withValues(alpha: .86),
          ],
          stops: const [0, .45, .78, 1],
        ).createShader(const Rect.fromLTRB(0, bas, 3000, haut)),
    );
    c.restore();
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x9E181010), Color(0x0D181010), Color(0x00181010), Color(0x4D181010), Color(0x9E181010)],
          stops: [0, .30, .50, .74, 1],
        ).createShader(Offset.zero & s),
    );
    c.save();
    _repere(c);
    peindreMot(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Signature o) => o.dh != dh;
}
