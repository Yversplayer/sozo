import 'package:flutter/widgets.dart';

import 'icones_donnees.dart';

/// Lit un tracé SVG : M L H V C S A Z, en absolu et en relatif. Suffisant pour les dessins de SŌZŌ.
Path tracer(String d) {
  final p = Path(), mots = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)').allMatches(d).map((m) => m[0]!).toList();
  var i = 0, x = 0.0, y = 0.0, x0 = 0.0, y0 = 0.0, cx = 0.0, cy = 0.0;
  var c = '';
  double n() => double.parse(mots[i++]);
  while (i < mots.length) {
    if (RegExp('[a-zA-Z]').hasMatch(mots[i])) c = mots[i++];
    final rel = c == c.toLowerCase(), dx = rel ? x : 0.0, dy = rel ? y : 0.0;
    var courbe = false;
    switch (c.toUpperCase()) {
      case 'M':
        x = n() + dx;
        y = n() + dy;
        x0 = x;
        y0 = y;
        p.moveTo(x, y);
        c = rel ? 'l' : 'L';
      case 'L':
        x = n() + dx;
        y = n() + dy;
        p.lineTo(x, y);
      case 'H':
        x = n() + dx;
        p.lineTo(x, y);
      case 'V':
        y = n() + dy;
        p.lineTo(x, y);
      case 'C' || 'S':
        final doux = c.toUpperCase() == 'S';
        final ax = doux ? 2 * x - cx : n() + dx, ay = doux ? 2 * y - cy : n() + dy;
        cx = n() + dx;
        cy = n() + dy;
        x = n() + dx;
        y = n() + dy;
        p.cubicTo(ax, ay, cx, cy, x, y);
        courbe = true;
      case 'A':
        final rx = n(), ry = n(), r = n(), grand = n() != 0, sens = n() != 0;
        x = n() + dx;
        y = n() + dy;
        p.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx, ry), rotation: r, largeArc: grand, clockwise: sens);
      case 'Z':
        p.close();
        x = x0;
        y = y0;
      default:
        throw FormatException('Tracé inconnu : $c');
    }
    if (!courbe) {
      cx = x;
      cy = y;
    }
  }
  return p;
}

final _traces = <String, Path>{};

/// Une icône de SŌZŌ : un trait, des bouts ronds. Son nom est donné par le bouton qui la porte.
class Icone extends StatelessWidget {
  const Icone(this.nom, {super.key, this.taille = 22, this.trait = 2, this.couleur, this.plein});

  final String nom;
  final double taille;
  final double trait;
  final Color? couleur;
  final Color? plein;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(taille),
    painter: _Dessin(_traces.putIfAbsent(nom, () => tracer(icones[nom]!)), trait, couleur ?? DefaultTextStyle.of(context).style.color!, plein),
  );
}

class _Dessin extends CustomPainter {
  const _Dessin(this.trace, this.trait, this.couleur, this.plein);

  final Path trace;
  final double trait;
  final Color couleur;
  final Color? plein;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    if (plein != null) canvas.drawPath(trace, Paint()..color = plein!);
    canvas.drawPath(
      trace,
      Paint()
        ..color = couleur
        ..style = PaintingStyle.stroke
        ..strokeWidth = trait
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Dessin o) => o.trace != trace || o.trait != trait || o.couleur != couleur || o.plein != plein;
}
