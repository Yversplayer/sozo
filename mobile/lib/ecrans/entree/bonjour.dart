import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';
import '../accueil/ecran_accueil.dart';
import 'introduction.dart';

/// À chaque ouverture, pour qui est déjà connecté : une page presque blanche,
/// qui se replie dans le petit « Bonjour » de l'accueil, au même endroit.
class Bonjour extends StatefulWidget {
  const Bonjour({super.key, required this.prenom, required this.salut, required this.fini});

  final String prenom;
  final Salutation salut;
  final VoidCallback fini;

  @override
  State<Bonjour> createState() => _BonjourState();
}

class _BonjourState extends State<Bonjour> with TickerProviderStateMixin {
  late final _mots = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  late final _pli = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  final _cleTitre = GlobalKey();
  Rect? _pilule;
  Rect? _titre;
  bool _parti = false, _replie = false, _calme = false;

  List<String> get _lignes {
    final l = widget.salut.mots.split(' ');
    return [...l.sublist(0, l.length - 1), '${l.last},', '${widget.prenom}.'];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_parti) return;
    _parti = true;
    _calme = sobre(context);
    if (_calme) {
      _mots.value = 1;
      Future<void>.delayed(const Duration(milliseconds: 1600), _replier);
    } else {
      _mots.forward().whenComplete(_replier);
    }
  }

  Rect? _place(GlobalKey c) {
    final b = c.currentContext?.findRenderObject();
    return b is RenderBox && b.hasSize ? b.localToGlobal(Offset.zero) & b.size : null;
  }

  Future<void> _replier() async {
    if (_replie || !mounted) return;
    setState(() {
      _replie = true;
      _pilule = _calme ? null : _place(cleSalut);
      _titre = _place(_cleTitre);
      if (_pilule == null) _pli.duration = const Duration(milliseconds: 200);
    });
    await _pli.forward();
    if (mounted) widget.fini();
  }

  @override
  void dispose() {
    _mots.dispose();
    _pli.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context), lignes = _lignes, taille = tenir(lignes, s.width - 32, 86);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: signes(hautClair: _replie, basClair: false),
      child: Semantics(
        liveRegion: true,
        label: '${widget.salut.mots}, ${widget.prenom}. ${widget.salut.phrase}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _replier,
          child: AnimatedBuilder(
            animation: Listenable.merge([_mots, _pli]),
            builder: (context, _) {
              final p = _pilule, t = _titre, k = Courbes.pli.transform(_pli.value);
              double entre(double de, double d) => Courbes.douce.transform(((_mots.value * 1600 - de) / d).clamp(0, 1));
              final page = Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: Color.lerp(Teintes.blanc, Teintes.tilleul, ((k - .5) * 2).clamp(0, 1))!)),
                  Positioned(
                    left: marge,
                    right: marge,
                    top: 0,
                    bottom: s.height * .05,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform(
                          transform: p == null || t == null
                              ? Matrix4.identity()
                              : (Matrix4.translationValues((p.left - t.left + 14) * k, (p.top - t.top + 9) * k, 0)
                                  ..scaleByDouble(1 + ((p.width - 28) / t.width - 1) * k, 1 + ((p.width - 28) / t.width - 1) * k, 1, 1)),
                          child: Opacity(
                            opacity: 1 - ((k - .45) / .55).clamp(0, 1),
                            child: MediaQuery.withNoTextScaling(
                              child: Column(
                                key: _cleTitre,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final (i, l) in lignes.indexed)
                                    MotQuiMonte(l, taille: taille, avance: entre(60.0 + i * 90, 620), couleur: Teintes.encre),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Opacity(
                          opacity: entre(420, 460) * (1 - (_pli.value * 3.9).clamp(0, 1)),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 300),
                            child: Text(typo(widget.salut.phrase), style: literata(20, poids: 450, couleur: Teintes.encre, hauteur: 1.36)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (p != null)
                    Positioned.fromRect(
                      rect: p,
                      child: Opacity(
                        opacity: ((k - .62) / .38).clamp(0, 1),
                        child: Salut('${widget.salut.mots}, ${widget.prenom}.', fond: const Color(0x00000000)),
                      ),
                    ),
                ],
              );
              if (p == null) return Opacity(opacity: 1 - _pli.value, child: page);
              return ClipPath(
                clipper: _Pli(RRect.lerp(RRect.fromRectAndRadius(Offset.zero & s, Radius.zero), RRect.fromRectAndRadius(p, const Radius.circular(17)), k)!),
                child: page,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Pli extends CustomClipper<Path> {
  const _Pli(this.forme);

  final RRect forme;

  @override
  Path getClip(Size size) => Path()..addRRect(forme);

  @override
  bool shouldReclip(_Pli o) => o.forme != forme;
}
