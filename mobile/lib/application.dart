import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart' show FlutterQuillLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ecrans/coquille.dart';
import 'ecrans/ecriture/ecran_ecriture.dart';
import 'ecrans/entree/bonjour.dart';
import 'ecrans/entree/ecran_entree.dart';
import 'ecrans/entree/introduction.dart';
import 'noyau/etat.dart';
import 'noyau/style/couleurs.dart';
import 'noyau/style/elements.dart';
import 'noyau/style/textes.dart';

class ApplicationSozo extends ConsumerWidget {
  const ApplicationSozo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'SŌZŌ',
    debugShowCheckedModeBanner: false,
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, FlutterQuillLocalizations.delegate],
    theme: ThemeData(
      fontFamily: 'Archivo',
      scaffoldBackgroundColor: Teintes.papier,
      colorScheme: ColorScheme.fromSeed(seedColor: Teintes.violet),
      splashFactory: NoSplash.splashFactory,
      textSelectionTheme: const TextSelectionThemeData(cursorColor: Teintes.violet, selectionColor: Color(0x66BF70D7), selectionHandleColor: Teintes.orchidee),
    ),
    // « Moins de mouvements » se choisit dans le téléphone, ou dans Mon profil.
    builder: (context, page) {
      final m = MediaQuery.of(context);
      return MediaQuery(
        data: m.copyWith(disableAnimations: m.disableAnimations || ref.watch(etatProvider.select((e) => e.moi.calme))),
        child: page!,
      );
    },
    home: const Racine(),
  );
}

/// L'entrée, puis l'accueil qui s'ouvre dans la croix. À chaque ouverture suivante, un bonjour.
class Racine extends ConsumerStatefulWidget {
  const Racine({super.key});

  @override
  ConsumerState<Racine> createState() => _RacineState();
}

enum _Lieu { entree, seuil, ouverture, dedans }

class _RacineState extends ConsumerState<Racine> with SingleTickerProviderStateMixin {
  late final _porte = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late _Lieu _lieu;
  late bool _bonjour, _intro;
  bool _revoir = false;
  late final AppLifecycleListener _vie;
  Croix _croix = Croix.nuit;

  @override
  void initState() {
    super.initState();
    final etat = ref.read(etatProvider.notifier);
    _vie = AppLifecycleListener(onHide: etat.partir, onResume: etat.revenir);
    final e = ref.read(etatProvider);
    _lieu = e.ouvert ? _Lieu.dedans : _Lieu.entree;
    _bonjour = e.ouvert;
    _intro = !e.vuIntro && e.compte == null;
  }

  @override
  void dispose() {
    _vie.dispose();
    _porte.dispose();
    super.dispose();
  }

  Future<void> _ouvrir(Croix c) async {
    setState(() {
      _croix = c;
      _lieu = _Lieu.ouverture;
    });
    if (sobre(context)) _porte.duration = const Duration(milliseconds: 200);
    await _porte.forward(from: 0);
    if (mounted) setState(() => _lieu = _Lieu.dedans);
  }

  /// Le téléphone a fermé l'application pendant qu'on écrivait, il y a moins d'une demi-journée : on revient à la même page.
  void _reprendre() {
    setState(() => _bonjour = false);
    final e = ref.read(etatProvider).oeuvres.enEcriture;
    if (e == null) return;
    final depuis = ref.read(maintenantProvider)().difference(DateTime.fromMillisecondsSinceEpoch(e.le));
    if (depuis.inHours < 12) unawaited(ouvrirEcriture(context, e.id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(etatProvider.select((e) => e.ouvert), (avant, ouvert) {
      if (ouvert || _lieu != _Lieu.dedans) return;
      setState(() {
        _lieu = _Lieu.entree;
        _intro = false;
      });
    });
    final calme = sobre(context), dedans = _lieu == _Lieu.dedans;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: _lieu == _Lieu.entree ? TeintesEntree.noir : Teintes.papier,
      body: DefaultTextStyle(
        style: texteCourant,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!dedans)
              EcranEntree(
                intro: _intro,
                // L'accueil se prépare derrière : la croix s'ouvre sans attendre une image.
                bienvenue: () => setState(() => _lieu = _Lieu.seuil),
                entrer: _ouvrir,
              ),
            if (_lieu != _Lieu.entree)
              ExcludeSemantics(
                key: const ValueKey('dedans'),
                excluding: !dedans || _bonjour || _revoir,
                child: IgnorePointer(
                  ignoring: !dedans,
                  child: AnimatedBuilder(
                    animation: _porte,
                    child: Stack(
                      children: [
                        Coquille(barre: dedans, revoirIntro: () => setState(() => _revoir = true)),
                        const Message(),
                      ],
                    ),
                    builder: (context, page) {
                      final ouvre = _lieu == _Lieu.ouverture, v = _porte.value;
                      return Opacity(
                        opacity: ouvre && calme ? v : 1,
                        child: ClipPath(
                          clipper: _Porte(_croix, dedans || (ouvre && calme) ? null : (ouvre ? Courbes.croix.transform((v * 900 / 880).clamp(0, 1)) : -1)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              page!,
                              if (ouvre && !calme && v < 1)
                                IgnorePointer(
                                  child: ColoredBox(
                                    color: const Color(0xFFFFFDF8).withValues(alpha: 1 - Curves.easeOut.transform(((v - .35) / .65).clamp(0, 1))),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            if (_bonjour) Bonjour(prenom: ref.read(etatProvider).compte!.prenom, salut: ref.read(salutProvider), fini: _reprendre),
            if (_revoir)
              AnnotatedRegion<SystemUiOverlayStyle>(
                value: signes(hautClair: true, basClair: true),
                child: Introduction(fini: () => setState(() => _revoir = false)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Rien (-1), la croix qui grandit (0 à 1), ou tout l'écran (vide).
class _Porte extends CustomClipper<Path> {
  const _Porte(this.croix, this.t);

  final Croix croix;
  final double? t;

  @override
  Path getClip(Size size) => switch (t) {
    null => Path()..addRect(Offset.zero & size),
    < 0 => Path(),
    final v => croix.ouverte(size, v),
  };

  @override
  bool shouldReclip(_Porte o) => o.t != t || o.croix != croix;
}
