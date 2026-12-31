import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/marque.dart';
import '../../noyau/style/textes.dart';

/// Le verre montre une copie déjà floue de l'image, au même endroit. Aucun flou calculé en direct.
class ImagesVerre {
  const ImagesVerre(this.nuit, this.violet, this.grain);

  final ui.Image nuit, violet, grain;

  static Future<ImagesVerre>? _pretes;
  static Future<ImagesVerre> charger() => _pretes ??= () async {
    Future<ui.Image> lire(String n) async {
      final d = await rootBundle.load('assets/images/$n.webp');
      final c = await ui.instantiateImageCodec(d.buffer.asUint8List());
      return (await c.getNextFrame()).image;
    }

    final points = Uint8List(128 * 128 * 4);
    var s = 7;
    for (var i = 0; i < points.length; i += 4) {
      s = s * 16807 % 2147483647;
      // Le gris est déjà multiplié par sa transparence (40 sur 255).
      points[i] = points[i + 1] = points[i + 2] = (s % 256) * 40 ~/ 255;
      points[i + 3] = 40;
    }
    final grain = Completer<ui.Image>();
    ui.decodeImageFromPixels(points, 128, 128, ui.PixelFormat.rgba8888, grain.complete);
    return ImagesVerre(await lire('priere-nuit-flou'), await lire('priere-violet-flou'), await grain.future);
  }();
}

class PeintreVerre extends CustomPainter {
  const PeintreVerre({required this.images, required this.violet, required this.ecran, required this.bas, this.gauche = 14});

  final ImagesVerre? images;
  final bool violet;
  final Size ecran;

  /// L'écart entre le verre et le bas de l'écran : il dit quelle partie de l'image est derrière.
  final double bas, gauche;

  @override
  void paint(Canvas c, Size s) {
    final forme = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(34)),
        tout = Rect.fromLTWH(-gauche, s.height + bas - ecran.height, ecran.width, ecran.height);
    c
      ..save()
      ..clipRRect(forme);
    final im = images == null ? null : (violet ? images!.violet : images!.nuit);
    if (im != null) {
      final z = max(tout.width / im.width, tout.height / im.height);
      c.drawImageRect(
        im,
        Rect.fromLTWH(0, 0, im.width.toDouble(), im.height.toDouble()),
        Rect.fromLTWH(tout.center.dx - im.width * z / 2, tout.top, im.width * z, im.height * z),
        Paint()..filterQuality = FilterQuality.low,
      );
    } else {
      c.drawRect(tout, Paint()..color = violet ? const Color(0xFF6A0B70) : const Color(0xFF16233F));
    }
    void lineaire(List<Color> l, List<double> a, {Alignment de = Alignment.topRight, Alignment vers = Alignment.bottomLeft}) =>
        c.drawRect(tout, Paint()..shader = LinearGradient(begin: de, end: vers, colors: l, stops: a).createShader(tout));
    void rond(Offset o, double rx, double ry, List<Color> l, List<double> a) {
      c
        ..save()
        ..translate(tout.left + o.dx * tout.width / 360, tout.top + o.dy * tout.height / 820)
        ..scale(1, ry / rx)
        ..drawCircle(Offset.zero, rx, Paint()..shader = ui.Gradient.radial(Offset.zero, rx, l, a))
        ..restore();
    }

    if (violet) {
      lineaire(const [Color(0x854A0450), Color(0x664A0450)], const [0, 1], de: Alignment.topCenter, vers: Alignment.bottomCenter);
      lineaire(const [Color(0x2BFFE8FF), Color(0x08FFE1FF), Color(0x0FFFE1FF)], const [0, .5, 1]);
      rond(const Offset(180, 470), 150, 260, const [Color(0x754A0850), Color(0x004A0850)], const [0, 1]);
    } else {
      lineaire(const [Color(0x33D6E6FF), Color(0x336092FF), Color(0x21A0BEFF)], const [0, .46, 1]);
      rond(const Offset(180, 400), 210, 190, const [Color(0x57C4DAFF), Color(0x1F96BAFF), Color(0x0096BAFF)], const [0, .55, 1]);
    }
    if (images != null) {
      c.drawRect(
        Offset.zero & s,
        Paint()
          ..blendMode = BlendMode.overlay
          ..color = const Color(0x80000000)
          ..shader = ImageShader(images!.grain, TileMode.repeated, TileMode.repeated, Matrix4.identity().storage),
      );
    }
    c
      ..restore()
      ..drawRRect(
        forme.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: violet ? const [Color(0xA8FFECFF), Color(0x52FFDCFF), Color(0x2EFFDCFF)] : const [Color(0x9EE2EEFF), Color(0x4DC8DCFF), Color(0x29C8DCFF)],
            stops: const [0, .12, 1],
          ).createShader(Offset.zero & s),
      );
  }

  @override
  bool shouldRepaint(PeintreVerre o) => o.images != images || o.violet != violet || o.ecran != ecran || o.bas != bas;
}

/// « BON (plume) RETOUR ». Sur un petit téléphone, le titre tient sur une ligne, sans la plume.
class TitreVerre extends StatelessWidget {
  const TitreVerre(this.un, this.deux, {super.key, this.plume = true, required this.violet});

  final String un, deux;
  final bool plume, violet;

  @override
  Widget build(BuildContext context) {
    final nom = '$un $deux'.trim();
    final h = MediaQuery.sizeOf(context).height, blanc = const Color(0xFFFFFFFF);
    if (h < 720) {
      return Padding(
        padding: EdgeInsets.only(bottom: h < 620 ? 11 : 13),
        child: TitreGeant([nom], taille: h < 620 ? 43 : 48, couleur: blanc, hauteur: .86),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Semantics(
        container: true,
        header: true,
        label: nom,
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (plume && (deux.isEmpty || un.length < 6))
                Row(
                  children: [
                    TitreGeant([un], taille: 58, couleur: blanc, hauteur: .86),
                    _cache(),
                  ],
                )
              else
                TitreGeant([un], taille: 58, couleur: blanc, hauteur: .86),
              if (deux.isNotEmpty) SizedBox(height: RegExp('[ÉÈÊ]').hasMatch(deux.toUpperCase()) ? 8 : 0),
              if (deux.isNotEmpty)
                Row(
                  children: [
                    TitreGeant([deux], taille: 58, couleur: blanc, hauteur: .86),
                    if (plume && un.length >= 6) _cache(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cache() => Container(
    width: 104,
    height: 44,
    margin: const EdgeInsets.only(left: 9),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: violet ? const Color(0xFFFBEFFD) : TeintesEntree.boutonNuit, borderRadius: BorderRadius.circular(22)),
    child: const Plume(80, couchee: true),
  );
}

/// Un champ de verre. Une erreur se dit dans le champ, à la place de son nom, et s'efface dès qu'on écrit.
class ChampVerre extends StatefulWidget {
  const ChampVerre({
    super.key,
    required this.icone,
    required this.texte,
    required this.valeur,
    required this.foyer,
    this.erreur,
    this.secousse = 0,
    this.cache = false,
    this.clavier,
    this.remplissage,
    this.suivant = true,
    required this.valider,
    required this.change,
    this.fin,
    this.jauge,
    this.capitales = TextCapitalization.none,
  });

  final String icone, texte;
  final TextEditingController valeur;
  final FocusNode foyer;
  final String? erreur;
  final int secousse;
  final bool cache, suivant;
  final TextInputType? clavier;
  final List<String>? remplissage;
  final VoidCallback valider;
  final VoidCallback change;
  final Widget? fin;
  final double? jauge;
  final TextCapitalization capitales;

  @override
  State<ChampVerre> createState() => _ChampVerreState();
}

class _ChampVerreState extends State<ChampVerre> with SingleTickerProviderStateMixin {
  late final _non = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));

  @override
  void initState() {
    super.initState();
    widget.foyer.addListener(_maj);
    widget.valeur.addListener(_maj);
  }

  void _maj() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(ChampVerre o) {
    super.didUpdateWidget(o);
    if (widget.erreur != null && widget.secousse != o.secousse && !sobre(context)) _non.forward(from: 0);
  }

  @override
  void dispose() {
    widget.foyer.removeListener(_maj);
    widget.valeur.removeListener(_maj);
    _non.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const blanc = Color(0xFFFFFFFF);
    final faux = widget.erreur != null,
        actif = widget.foyer.hasFocus,
        monte = actif || widget.valeur.text.isNotEmpty,
        d = Duration(milliseconds: sobre(context) ? 0 : 180);
    final ts = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3), h = ts.scale(54);
    return AnimatedBuilder(
      animation: _non,
      builder: (_, w) => Transform.translate(offset: Offset(sin(_non.value * pi * 3) * 6 * (1 - _non.value), 0), child: w),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.foyer.requestFocus,
        child: AnimatedContainer(
          duration: d,
          height: h,
          margin: const EdgeInsets.only(top: 9),
          padding: const EdgeInsets.only(left: 15, right: 6),
          decoration: BoxDecoration(
            color: faux
                ? const Color(0x6B160422)
                : actif
                ? const Color(0x2BFFFFFF)
                : const Color(0x1AFFFFFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: faux
                  ? TeintesEntree.erreur
                  : actif
                  ? blanc
                  : const Color(0x3DFFFFFF),
              width: faux || actif ? 1.5 : 1,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Icone(widget.icone, trait: 1.8, couleur: const Color(0xDBFFFFFF)),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: EdgeInsets.only(top: ts.scale(18)),
                            child: MergeSemantics(
                              child: Semantics(
                                label: widget.erreur ?? widget.texte,
                                child: TextField(
                                  contextMenuBuilder: menuChamp,
                                  controller: widget.valeur,
                                  focusNode: widget.foyer,
                                  obscureText: widget.cache,
                                  keyboardType: widget.clavier,
                                  autofillHints: widget.remplissage,
                                  textCapitalization: widget.capitales,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  textInputAction: widget.suivant ? TextInputAction.next : TextInputAction.done,
                                  onEditingComplete: widget.valider,
                                  onChanged: (_) => widget.change(),
                                  cursorColor: blanc,
                                  style: archivo(16, poids: 600, couleur: blanc, hauteur: 1.2),
                                  decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: AnimatedAlign(
                                duration: d,
                                curve: Courbes.douce,
                                alignment: Alignment(-1, monte ? -.72 : 0),
                                child: AnimatedDefaultTextStyle(
                                  duration: d,
                                  curve: Courbes.douce,
                                  style: archivo(
                                    monte ? 11.7 : 15,
                                    poids: 550,
                                    couleur: faux ? TeintesEntree.erreurTexte : const Color(0xE0FFFFFF),
                                    hauteur: 1.1,
                                  ),
                                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.erreur ?? widget.texte, softWrap: false)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?widget.fin,
                ],
              ),
              if (widget.jauge case final j?)
                Positioned(
                  left: 1,
                  right: 10,
                  bottom: 0,
                  height: 3,
                  child: AnimatedFractionallySizedBox(
                    duration: Duration(milliseconds: sobre(context) ? 0 : 300),
                    alignment: Alignment.centerLeft,
                    widthFactor: j,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: blanc, borderRadius: BorderRadius.all(Radius.circular(2))),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le bouton principal d'un verre.
class Suite extends StatelessWidget {
  const Suite(this.texte, {super.key, required this.quand, required this.violet});

  final String texte;
  final VoidCallback quand;
  final bool violet;

  @override
  Widget build(BuildContext context) {
    final encre = violet ? TeintesEntree.violetFonce : TeintesEntree.encreNuit;
    return Appui(
      nom: texte,
      quand: quand,
      enfonce: .975,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: violet ? const Color(0xFFFFFFFF) : TeintesEntree.boutonNuit, borderRadius: BorderRadius.circular(29)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texte.toUpperCase(),
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                  style: bouton(21, couleur: encre),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Icone('fleche', taille: 23, trait: 2.6, couleur: encre),
          ],
        ),
      ),
    );
  }
}
