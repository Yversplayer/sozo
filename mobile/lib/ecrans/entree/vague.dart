import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// La mer entre les deux mondes. Un seul nombre commande : p, de 0 (la nuit) à 1 (le violet).
class Mer extends ChangeNotifier {
  double p = 0, t = 0, sens = 1, fond = 0;
  double largeur = 360, hauteur = 820, enHaut = 0, enBas = 0;

  void bouger() => notifyListeners();

  double get _m => sin(pi * p);
  double get _s => (150 + enBas + enHaut) * fond * (p > .5 ? 1 : -1);
  double get haut => -60 + (hauteur - enBas + 2) * p + _s;
  double get bas => 80 + enHaut + (hauteur - 18 - enHaut) * p + _s;
  double get creux => 6 + 24 * _m;
  double get pente => sens * 64 * _m;
  double get q => t * .0011;

  /// Le bouton flotte dessus.
  double get bouton => 40 + enHaut + (hauteur - enBas - enHaut - 97) * p + sin(q * 1.4) * 1.4 + pente * .34 + _s;

  List<Offset> onde(double base, double amp, double ph, double pente, double k) => [
    for (var x = -12.0; x <= largeur + 12; x += 8)
      Offset(x, base + amp * (sin(x / largeur * k * 6.283 + ph) * .64 + sin(x / largeur * k * 12.1 - ph * 1.3 + 1.1) * .36) + pente * (x / largeur - .5)),
  ];

  List<Offset> get crete => onde(haut, creux * .9, q + .9, pente * .8, 1);
}

/// Au-dessus de la vague, le monde violet.
class DecoupeVague extends CustomClipper<Path> {
  DecoupeVague(this.mer) : super(reclip: mer);

  final Mer mer;

  @override
  Path getClip(Size size) => Path()..addPolygon([...mer.crete, Offset(size.width + 12, -240), const Offset(-12, -240)], true);

  @override
  bool shouldReclip(DecoupeVague o) => o.mer != mer;
}

class Vague extends CustomPainter {
  Vague(this.mer) : super(repaint: mer);

  final Mer mer;

  static Path _ligne(List<Offset> l) => Path()..addPolygon(l, false);

  @override
  void paint(Canvas c, Size s) {
    final m = mer, k = sin(pi * m.p), a = m.creux, pen = m.pente, q = m.q, crete = m.crete;
    if (m.bas < -40 || m.haut > s.height + 60) return;
    final bas = m.onde(m.bas, a, q, pen, 1.1), ombre = m.onde(m.bas + 11 + 26 * k, a * 1.15, q * .8 + 2.3, pen * 1.2, .9);
    c
      ..drawPath(Path()..addPolygon([...crete, ...ombre.reversed], true), Paint()..color = const Color(0x4D4F86FF))
      ..drawPath(
        Path()..addPolygon([...crete, ...bas.reversed], true),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, m.haut),
            Offset(0, m.bas),
            const [Color(0xFF1A3FB4), Color(0xF22A60E8), Color(0xE06F9FF8)],
            const [0, .72, 1],
          ),
      );
    void trait(List<Offset> l, double e, double o) => c.drawPath(
      _ligne(l),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = e
        ..color = Color.fromRGBO(255, 255, 255, o),
    );
    trait(bas, 1.6, .85);
    trait(m.onde(m.bas - 17 - 10 * k, a * .9, q * 1.1 + .5, pen, 1.15), 1, .34);
    trait(m.onde(m.bas - 36 - 20 * k, a * .8, q * .9 + 1, pen, 1.2), 1, .20);
    trait(crete, 1.6, .6);
  }

  @override
  bool shouldRepaint(Vague o) => o.mer != mer;
}
