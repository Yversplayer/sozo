import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../noyau/etat.dart';
import '../noyau/style/couleurs.dart';
import '../noyau/style/elements.dart';
import '../noyau/style/icones.dart';
import '../noyau/style/marque.dart';
import '../noyau/style/textes.dart';
import '../donnees/textes.dart';
import '../noyau/style/affiche.dart';
import 'accueil/ecran_accueil.dart';
import 'inspiration/affiche.dart';
import 'inspiration/fil.dart';
import 'inspiration/pile.dart';
import 'notes/ecran_notes.dart';
import 'plume/mes_oeuvres.dart';
import 'profil/ecran_profil.dart';

const _onglets = [('maison', 'Accueil'), ('citation', 'Inspiration'), ('', 'Plume'), ('note', 'Notes'), ('personne', 'Mon profil')];

/// Les cinq menus, et la barre qui flotte au-dessus d'eux. Chaque menu garde sa place.
class Coquille extends ConsumerStatefulWidget {
  const Coquille({super.key, required this.barre, required this.revoirIntro});

  /// La barre attend que la croix se soit ouverte.
  final bool barre;
  final VoidCallback revoirIntro;

  @override
  ConsumerState<Coquille> createState() => CoquilleState();
}

class CoquilleState extends ConsumerState<Coquille> with SingleTickerProviderStateMixin {
  /// Un par menu, sauf Inspiration, qui a ses pages.
  final _defile = [for (var i = 0; i < 5; i++) ScrollController()], _inspiration = GlobalKey<EcranInspirationState>();
  late final _grandit = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  int _ou = 0;

  /// Un menu ne se prépare qu'à sa première visite : l'accueil s'ouvre plus vite.
  final _vus = {0};

  /// Le texte qu'on regarde : la barre et les signes du téléphone prennent sa couleur.
  TexteCourt _texte = pensee;

  /// La carte de l'accueil, pendant qu'elle devient la première affiche.
  Rect? _carte;

  @override
  void dispose() {
    for (final d in _defile) {
      d.dispose();
    }
    _grandit.dispose();
    super.dispose();
  }

  void aller(int i) {
    // Toucher le menu déjà ouvert remonte en haut.
    final d = _defile[i];
    if (i == _ou && d.hasClients) {
      sobre(context) ? d.jumpTo(0) : d.animateTo(0, duration: const Duration(milliseconds: 420), curve: Courbes.douce);
    }
    if (i == 1 && _ou == 1) _inspiration.currentState?.enHaut();
    setState(() {
      _ou = i;
      _vus.add(i);
    });
  }

  /// La pensée du jour grandit jusqu'à devenir la première affiche d'Inspiration.
  Future<void> _ouvrirPensee(Rect carte) async {
    if (_carte != null) return;
    if (sobre(context) || !visible(pensee, ref.read(etatProvider))) {
      if (_vus.contains(1)) _inspiration.currentState?.enHaut();
      return aller(1);
    }
    setState(() {
      _carte = carte;
      _vus.add(1);
    });
    _inspiration.currentState?.surPensee();
    await _grandit.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _carte = null;
      _ou = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ici = _carte != null ? 1 : _ou, texte = _carte != null ? pensee : _texte;
    return PopScope(
      canPop: _ou == 0,
      onPopInvokedWithResult: (fait, _) {
        if (!fait) aller(0);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: signes(hautClair: ici == 1 ? hautFonce(texte) : ici == 0 || ici >= 3, basClair: ici == 1 ? foncee(basDe(texte)) : ici == 3),
        child: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _ou,
                children: [
                  EcranAccueil(defile: _defile[0], versInspiration: () => aller(1), ouvrirPensee: _ouvrirPensee),
                  if (_vus.contains(1))
                    EcranInspiration(
                      key: _inspiration,
                      actif: _ou == 1,
                      penseeVue: _carte != null,
                      vue: (p) {
                        if (p.id != _texte.id) setState(() => _texte = p);
                      },
                    )
                  else
                    const SizedBox(),
                  if (_vus.contains(2)) EcranOeuvres(defile: _defile[2]) else const SizedBox(),
                  if (_vus.contains(3)) EcranNotes(defile: _defile[3], aller: aller) else const SizedBox(),
                  if (_vus.contains(4)) EcranProfil(defile: _defile[4], revoirIntro: widget.revoirIntro, aller: aller) else const SizedBox(),
                ],
              ),
            ),
            if (_carte case final carte?)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: _grandit,
                    child: Affiche(pensee, mesures: Mesures.de(context, Cadrage.fil)),
                    builder: (context, affiche) => ClipPath(clipper: _Grandir(carte, const Cubic(.3, .6, .1, 1).transform(_grandit.value)), child: affiche),
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: Duration(milliseconds: sobre(context) ? 0 : 350),
              curve: Courbes.douce,
              left: 0,
              right: 0,
              bottom: widget.barre ? 0 : -160,
              child: TweenAnimationBuilder(
                tween: ColorTween(end: ici == 1 ? basDe(texte) : (ici == 3 ? Teintes.encre : Teintes.papier)),
                duration: Duration(milliseconds: ici == 1 && !sobre(context) ? 240 : 0),
                builder: (_, fond, _) => BarreOnglets(ou: ici, aller: aller, fond: fond!, relevee: ici == 3 || ici == 1 && _fondNoir(texte)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sur du noir ou une photo, la pastille s'éclaircit un peu : sinon elle disparaît.
  bool _fondNoir(TexteCourt p) => !aUnBloc(p) && (p.surPhoto || p.ton == Ton.noir || p.ton == Ton.brun);
}

/// Du rectangle de la carte à tout l'écran.
class _Grandir extends CustomClipper<Path> {
  const _Grandir(this.carte, this.t);

  final Rect carte;
  final double t;

  @override
  Path getClip(Size size) => Path()..addRRect(RRect.fromRectAndRadius(Rect.lerp(carte, Offset.zero & size, t)!, Radius.circular(26 * (1 - t))));

  @override
  bool shouldReclip(_Grandir o) => o.t != t || o.carte != carte;
}

/// La pastille noire. La lumière violette glisse d'un onglet à l'autre ; le propriétaire y tient.
class BarreOnglets extends StatelessWidget {
  const BarreOnglets({super.key, required this.ou, required this.aller, required this.fond, this.relevee = false});

  final int ou;
  final void Function(int) aller;
  final Color fond;
  final bool relevee;

  @override
  Widget build(BuildContext context) {
    final bas = MediaQuery.viewPaddingOf(context).bottom, l = MediaQuery.sizeOf(context).width, c = (l - 110) / 4, calme = sobre(context);
    final x = [6 + c / 2, 6 + c * 1.5, 43 + c * 2, 80 + c * 2.5, 80 + c * 3.5][ou];
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SizedBox(
        height: 104 + bas,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 92 + bas,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [fond.withValues(alpha: 0), fond, fond],
                      stops: const [0, .56, 1],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 14 + bas,
              height: 66,
              child: Container(
                decoration: BoxDecoration(color: relevee ? const Color(0xFF2D2622) : Teintes.encre, borderRadius: BorderRadius.circular(25)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedPositioned(
                      duration: Duration(milliseconds: calme ? 0 : 420),
                      curve: Courbes.lumiere,
                      left: x - 28,
                      top: 0,
                      width: 56,
                      height: 66,
                      child: AnimatedOpacity(
                        opacity: ou == 2 ? 0 : 1,
                        duration: Duration(milliseconds: calme ? 0 : 200),
                        child: const CustomPaint(painter: _Lumiere()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, (icone, nom)) in _onglets.indexed)
                            if (i == 2) SizedBox(width: 74, child: _bouton(i, icone, nom, calme)) else Expanded(child: _bouton(i, icone, nom, calme)),
                        ],
                      ),
                    ),
                    // Le disque de la plume dépasse de la barre : il se touche aussi là où il dépasse.
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12 + 6 + 2 * c + 8,
              bottom: 14 + bas + 66 + 21 - 58,
              child: Appui(
                nom: 'Plume, écrire',
                choisi: ou == 2,
                quand: () => aller(2),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: calme ? 0 : 250),
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ou == 2 ? const Color(0xFFFFFFFF) : Teintes.lilas,
                    boxShadow: [BoxShadow(color: ou == 2 ? Teintes.orchidee : fond, spreadRadius: 4)],
                  ),
                  child: const Plume(51),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bouton(int i, String icone, String nom, bool calme) {
    final choisi = i == ou, couleur = choisi ? const Color(0xFFFFFFFF) : Teintes.grisBarre;
    final corps = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (icone.isNotEmpty)
          AnimatedScale(
            scale: choisi ? 1.06 : 1,
            duration: Duration(milliseconds: calme ? 0 : 300),
            child: Icone(icone, taille: 21, trait: 1.9, couleur: couleur),
          ),
        const SizedBox(height: 6),
        Text(
          nom,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          style: archivo(11, poids: choisi ? 750 : 600, couleur: couleur, hauteur: 1, espace: -.01),
        ),
        const SizedBox(height: 10),
      ],
    );
    return i == 2
        ? ExcludeSemantics(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => aller(i), child: corps),
          )
        : Appui(nom: nom, choisi: choisi, quand: () => aller(i), enfonce: 1, child: corps);
  }
}

class _Lumiere extends CustomPainter {
  const _Lumiere();

  @override
  void paint(Canvas c, Size s) {
    c
      ..drawRRect(
        RRect.fromRectAndCorners(const Rect.fromLTWH(14, 0, 28, 5), bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4)),
        Paint()..color = Teintes.orchidee,
      )
      ..drawPath(
        Path()..addPolygon(const [Offset(14, 5), Offset(42, 5), Offset(56, 51), Offset(0, 51)], true),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x75BF70D7), Color(0x00BF70D7)],
          ).createShader(const Rect.fromLTWH(0, 5, 56, 46)),
      );
  }

  @override
  bool shouldRepaint(_Lumiere o) => false;
}
