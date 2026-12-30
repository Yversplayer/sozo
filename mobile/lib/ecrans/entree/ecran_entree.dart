import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import 'introduction.dart';
import 'lois.dart';
import 'regles.dart';
import 'vague.dart';
import 'verre.dart';

/// La croix de chaque image, en points d'un écran de 360 sur 820. Elle s'ouvre comme une porte.
class Croix {
  const Croix(this.cx, this.cy, this.e, this.bras, this.haut, this.bas);

  final double cx, cy, e, bras, haut, bas;

  static const nuit = Croix(180, 157, 8, 70, 96, 330);
  static const violet = Croix(180, 114, 14, 104, 54, 355);

  static double echelle(Size s) => max(s.width / 360, s.height / 820);

  /// De 0 (la croix de l'image) à 1 (tout l'écran).
  Path ouverte(Size s, double t) {
    final z = echelle(s), x = (s.width - 360 * z) / 2 + cx * z, y = cy * z;
    final de = [e * z, bras * z, (haut - cy) * z, (bas - cy) * z];
    final mi = [de[0] * 2.6, de[1] * 1.5, -260.0 * z, 720.0 * z], fin = [380.0 * z, 420.0 * z, -420.0 * z, 900.0 * z];
    double v(int i) => t < .42 ? de[i] + (mi[i] - de[i]) * t / .42 : mi[i] + (fin[i] - mi[i]) * (t - .42) / .58;
    final a = v(0), b = v(1), h = v(2), p = v(3);
    return Path()..addPolygon([
      for (final (dx, dy) in [(-a, h), (a, h), (a, -a), (b, -a), (b, a), (a, a), (a, p), (-a, p), (-a, a), (-b, a), (-b, -a), (-a, -a)]) Offset(x + dx, y + dy),
    ], true);
  }
}

enum _Etape { inscription, cle }

/// Connexion dans la nuit, inscription dans le violet, une vague entre les deux.
class EcranEntree extends ConsumerStatefulWidget {
  const EcranEntree({super.key, required this.intro, required this.bienvenue, required this.entrer});

  final bool intro;

  /// Le compte est ouvert : l'accueil se prépare derrière.
  final VoidCallback bienvenue;

  /// La croix peut s'ouvrir.
  final void Function(Croix) entrer;

  @override
  ConsumerState<EcranEntree> createState() => _EcranEntreeState();
}

class _EcranEntreeState extends ConsumerState<EcranEntree> with TickerProviderStateMixin {
  final _mer = Mer();
  late final Ticker _houle = createTicker((d) {
    _mer.t = d.inMicroseconds / 1000;
    _mer.bouger();
  });
  late final _verse = AnimationController(vsync: this);
  late final _depart = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late bool _intro = widget.intro;
  bool _violet = false, _ouvrant = false, _cgu = false, _voir = false, _calme = false, _flouNuit = false, _flouViolet = false, _posee = false;
  double _voile = 1;
  _Etape _etape = _Etape.inscription;
  String? _bienvenue;
  bool _neuf = false;
  ImagesVerre? _images;
  int _secousse = 0;

  final _verreNuit = GlobalKey(), _verreViolet = GlobalKey();
  final _t = {for (final k in _champs) k: TextEditingController()};
  final _f = {for (final k in _champs) k: FocusNode()};
  final _erreurs = <String, String>{};
  static const _champs = ['email', 'mdp', 'nom', 'courriel', 'cle', 'cle2', 'cgu'];

  @override
  void initState() {
    super.initState();
    if (_intro) _mer.fond = .75;
    _verse.addListener(_avancer);
    _depart.addListener(() {
      final x = _depart.value;
      _mer.fond = x * x * (3 - 2 * x);
      _mer.bouger();
    });
    ImagesVerre.charger().then((i) {
      if (mounted) setState(() => _images = i);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calme = sobre(context);
    if (!_calme && !_houle.isActive && _bienvenue == null) _houle.start();
    if (_calme && _houle.isActive) _houle.stop();
    final s = MediaQuery.sizeOf(context), p = MediaQuery.viewPaddingOf(context);
    _mer
      ..largeur = s.width
      ..hauteur = s.height
      ..enHaut = max(0, p.top - 36)
      ..enBas = p.bottom;
    if (!_posee) {
      _posee = true;
      for (final n in ['priere-nuit', 'priere-violet', 'priere-nuit-flou', 'priere-violet-flou']) {
        precacheImage(AssetImage('assets/images/$n.webp'), context);
      }
    }
  }

  @override
  void dispose() {
    _houle.dispose();
    _verse.dispose();
    _depart.dispose();
    _mer.dispose();
    for (final c in _t.values) {
      c.dispose();
    }
    for (final f in _f.values) {
      f.dispose();
    }
    super.dispose();
  }

  // ── La vague ──

  double _de = 0, _vers = 0;

  void _avancer() {
    _mer.p = _de + (_vers - _de) * Curves.easeInOutCubic.transform(_verse.value);
    if (_mer.fond > 0) _mer.fond = .75 * pow(max(0, 1 - 2 * _mer.p), 2);
    _mer.bouger();
    _monde();
  }

  void _monde() {
    if ((_mer.p > .5) != _violet) setState(() => _violet = !_violet);
  }

  Future<void> _verser(double vers, {int ms = 1150}) async {
    FocusScope.of(context).unfocus();
    _mer.sens = vers > _mer.p ? 1 : -1;
    if (_calme) {
      setState(() => _voile = 0);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      _mer
        ..p = vers
        ..fond = 0
        ..bouger();
      _monde();
      setState(() => _voile = 1);
      return;
    }
    _de = _mer.p;
    _vers = vers;
    _verse.duration = Duration(milliseconds: ms);
    await _verse.forward(from: 0).orCancel.catchError((_) {});
  }

  Future<void> _finIntro() async {
    ref.read(etatProvider.notifier).introVue();
    await _verser(1, ms: 1500);
    if (mounted) setState(() => _intro = false);
  }

  double _tire = 0;
  bool get _tirable => !_intro && _bienvenue == null && !_calme && MediaQuery.viewInsetsOf(context).bottom == 0;

  void _tirer(DragUpdateDetails d) {
    if (!_tirable) return;
    _verse.stop();
    _tire += d.delta.dy;
    _mer
      ..sens = _violet && _tire < 0 ? -1 : 1
      ..p = (_mer.p + d.delta.dy / 700).clamp(0, 1)
      ..bouger();
    _monde();
  }

  void _lacher(DragEndDetails d) {
    if (!_tirable) return;
    final garde = _tire.abs() / 700 > .16 || d.velocity.pixelsPerSecond.dy.abs() > 900;
    final vers = _tire > 0 ? (garde ? 1.0 : 0.0) : (garde ? 0.0 : 1.0);
    _tire = 0;
    if (_mer.p != vers) _verser(vers, ms: 620);
  }

  // ── Les formulaires ──

  bool _refuser(String champ, String texte) {
    setState(() {
      _erreurs[champ] = texte;
      _secousse++;
    });
    if (champ != 'cgu') _f[champ]!.requestFocus();
    return false;
  }

  bool _juste(Map<String, String? Function()> regles) {
    for (final MapEntry(key: champ, value: regle) in regles.entries) {
      if (regle() case final e?) return _refuser(champ, e);
    }
    return true;
  }

  String _v(String c) => _t[c]!.text;

  void _connexion() {
    if (!_juste({'email': () => erreurEmail(_v('email')), 'mdp': () => _v('mdp').isEmpty ? 'Indiquez votre mot de passe' : null})) return;
    final connu = ref.read(etatProvider).compte;
    if (connu == null || connu.email != _v('email').trim().toLowerCase()) {
      _refuser('email', 'Pas de compte avec cette adresse');
      return;
    }
    _accueillir(connu, neuf: false);
  }

  void _suivant() {
    if (!_juste({'nom': () => erreurNom(_v('nom')), 'courriel': () => erreurEmail(_v('courriel'))})) return;
    if (ref.read(etatProvider).compte?.email == _v('courriel').trim().toLowerCase()) {
      _refuser('courriel', 'Cette adresse a déjà un compte');
      return;
    }
    final clavier = MediaQuery.viewInsetsOf(context).bottom > 0;
    setState(() => _etape = _Etape.cle);
    // Le clavier reste ouvert d'un moment à l'autre.
    if (clavier) WidgetsBinding.instance.addPostFrameCallback((_) => _f['cle']!.requestFocus());
  }

  void _creer() {
    if (!_juste({
      'cle': () => erreurMotDePasse(_v('cle')),
      'cle2': () => erreurSecond(_v('cle'), _v('cle2')),
      'cgu': () => _cgu ? null : 'Acceptez les conditions pour continuer',
    })) {
      return;
    }
    _accueillir(Compte(_v('nom').trim(), _v('courriel').trim().toLowerCase()), neuf: true);
  }

  void _proposer() {
    final m = proposerMotDePasse();
    for (final c in ['cle', 'cle2']) {
      _t[c]!.text = m;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _voir = true;
      _erreurs.clear();
    });
  }

  /// Le verre s'en va, on voit enfin l'image entière.
  Future<void> _accueillir(Compte c, {required bool neuf}) async {
    FocusScope.of(context).unfocus();
    for (final k in ['mdp', 'cle', 'cle2']) {
      _t[k]!.clear();
    }
    ref.read(etatProvider.notifier).ouvrir(c);
    setState(() {
      _bienvenue = c.prenom;
      _neuf = neuf;
      _flouNuit = _flouViolet = false;
    });
    widget.bienvenue();
    if (_calme) {
      _depart.value = 1;
    } else {
      unawaited(_depart.forward());
    }
    if (neuf) return;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) _entrer();
  }

  void _entrer() {
    if (_ouvrant) return;
    _ouvrant = true;
    _houle.stop();
    widget.entrer(_violet ? Croix.violet : Croix.nuit);
  }

  /// La croix n'est jamais coupée à la hauteur de ses bras : si le verre monte trop haut, l'image devient floue.
  void _mesurer(Duration _) {
    if (!mounted || _bienvenue != null) return;
    final z = Croix.echelle(MediaQuery.sizeOf(context));
    bool couvre(GlobalKey k, double y) {
      final b = k.currentContext?.findRenderObject();
      return b is RenderBox && b.hasSize && b.localToGlobal(Offset.zero).dy < y * z;
    }

    final n = couvre(_verreNuit, 205), v = couvre(_verreViolet, 160);
    if (n != _flouNuit || v != _flouViolet) {
      setState(() {
        _flouNuit = n;
        _flouViolet = v;
      });
    }
  }

  // ── Le dessin ──

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_mesurer);
    final s = MediaQuery.sizeOf(context),
        clavier = MediaQuery.viewInsetsOf(context).bottom > 0,
        parti = _bienvenue != null,
        haut = _mer.enHaut,
        bas = _mer.enBas;
    final d = Duration(milliseconds: _calme ? 0 : 250), cache = _intro || parti || clavier;
    return PopScope(
      canPop: !_violet || parti,
      onPopInvokedWithResult: (fait, _) {
        if (fait || _intro) return;
        _etape == _Etape.cle ? setState(() => _etape = _Etape.inscription) : _verser(0);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: signes(hautClair: true, basClair: true),
        child: Material(
          color: TeintesEntree.nuit,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onVerticalDragStart: (_) => _tire = 0,
            onVerticalDragUpdate: _tirer,
            onVerticalDragEnd: _lacher,
            child: AnimatedOpacity(
              opacity: _voile,
              duration: const Duration(milliseconds: 100),
              child: NotificationListener<SizeChangedLayoutNotification>(
                onNotification: (_) {
                  WidgetsBinding.instance.addPostFrameCallback(_mesurer);
                  return true;
                },
                child: Stack(
                  children: [
                    if (_intro) Positioned.fill(child: Introduction(fini: _finIntro)) else Positioned.fill(child: _cote(violet: false, clavier: clavier)),
                    Positioned.fill(
                      child: ClipPath(
                        clipper: DecoupeVague(_mer),
                        child: RepaintBoundary(child: _cote(violet: true, clavier: clavier)),
                      ),
                    ),
                    if (!clavier)
                      Positioned.fill(
                        child: IgnorePointer(child: CustomPaint(painter: Vague(_mer), isComplex: true)),
                      ),
                    Positioned(
                      left: 15,
                      top: 38 + haut,
                      height: 40,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _intro || parti || (s.height < 620 && (_violet || clavier)) ? 0 : 1,
                          duration: d,
                          child: const Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: 1,
                            child: TitreGeant(['Sōzō'], taille: 29, couleur: Color(0xFFFFFFFF), entete: false),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 15 + bas,
                      height: 42,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          excluding: !_violet,
                          child: AnimatedBuilder(
                            animation: _mer,
                            builder: (_, w) => AnimatedOpacity(opacity: !cache && _mer.p > .93 ? 1 : 0, duration: d, child: w),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Déjà un compte ?',
                                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                                style: archivo(14.5, poids: 600, couleur: const Color(0xFFFFFFFF), hauteur: 1.2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _flotte(cache, d),
                    if (parti) Positioned(left: 0, right: 0, bottom: 0, child: _bonneArrivee(s, bas)),
                    const Message(bas: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _flotte(bool cache, Duration d) => AnimatedBuilder(
    animation: _mer,
    builder: (context, w) => Positioned(
      right: 8,
      top: _mer.bouton - 6,
      child: Transform.rotate(
        angle: _mer.pente * .1 * pi / 180,
        child: SizedBox(width: 115 + 25 * _mer.p, height: 54, child: w),
      ),
    ),
    child: IgnorePointer(
      ignoring: cache,
      child: ExcludeSemantics(
        excluding: cache,
        child: AnimatedOpacity(
          opacity: cache ? 0 : 1,
          duration: d,
          child: Appui(
            nom: _violet ? 'Se connecter' : 'S’inscrire',
            quand: () => _verse.isAnimating ? null : _verser(_violet ? 0 : 1),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(21)),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: d,
                    child: Text(
                      _violet ? 'Se connecter' : 'S’inscrire',
                      key: ValueKey(_violet),
                      softWrap: false,
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                      style: archivo(14.5, poids: 700, couleur: _violet ? TeintesEntree.encreVague : TeintesEntree.encreNuit, hauteur: 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _cote({required bool violet, required bool clavier}) {
    final s = MediaQuery.sizeOf(context),
        nom = violet ? 'priere-violet' : 'priere-nuit',
        parti = _bienvenue != null,
        actif = violet == _violet && !parti,
        flou = violet ? _flouViolet : _flouNuit;
    final repos = (violet ? 74.0 : 14.0) + _mer.enBas, bas = clavier ? max(repos, MediaQuery.viewInsetsOf(context).bottom + 12) : repos;
    final d = Duration(milliseconds: _calme ? 0 : 400);
    final scene = Stack(
      fit: StackFit.expand,
      children: [
        Photo(nom, y: 0),
        AnimatedOpacity(
          opacity: flou ? 1 : 0,
          duration: Duration(milliseconds: _calme ? 0 : 250),
          child: ClipRect(
            child: Transform.scale(scale: 2.2, alignment: Alignment.topCenter, child: Photo('$nom-flou', y: 0)),
          ),
        ),
      ],
    );
    return ExcludeFocus(
      excluding: !actif,
      child: IgnorePointer(
        ignoring: !actif,
        child: ExcludeSemantics(
          excluding: !actif,
          child: Stack(
            children: [
              Positioned.fill(
                child: violet && !_calme
                    ? AnimatedBuilder(
                        animation: _mer,
                        child: scene,
                        builder: (_, w) => Transform.scale(scale: 1.1 - .1 * _mer.p, alignment: const Alignment(0, -.6), child: w),
                      )
                    : scene,
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: bas,
                child: AnimatedOpacity(
                  opacity: parti ? 0 : 1,
                  duration: d,
                  child: AnimatedSlide(
                    offset: parti ? const Offset(0, .15) : Offset.zero,
                    duration: d,
                    child: SizeChangedLayoutNotifier(
                      child: CustomPaint(
                        key: violet ? _verreViolet : _verreNuit,
                        painter: PeintreVerre(images: _images, violet: violet, ecran: s, bas: bas),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: max(120, s.height - bas - max(36, MediaQuery.viewPaddingOf(context).top) - 6)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(18, clavier && s.height < 620 ? 11 : (violet ? 23 : 20), 18, clavier && s.height < 620 ? 12 : 18),
                                child: _Souple(
                                  child: AnimatedSwitcher(
                                    duration: Duration(milliseconds: _calme ? 0 : 240),
                                    layoutBuilder: (enCours, _) => enCours!,
                                    child: Column(
                                      key: ValueKey(violet ? _etape : null),
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        for (final (i, w)
                                            in (violet ? (_etape == _Etape.cle ? _cle(clavier) : _inscription(clavier)) : _connecter(clavier)).indexed)
                                          _Monte(key: w.key, rang: i, mer: violet ? _mer : null, child: w),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _blanc = Color(0xFFFFFFFF);

  /// Tant que l'application n'est pas reliée au serveur, elle le dit.
  Widget _essai() => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 12),
    child: Text('Essai : n’écrivez pas votre vrai mot de passe.', style: archivo(12.5, couleur: _blanc, hauteur: 1.3)),
  );

  /// « Bonjour », « Bon après-midi » ou « Bonsoir » à la première visite de la journée ; « Bon retour » ensuite.
  Widget _salut() {
    final [un, ...suite] = ref.watch(salutProvider).mots.split(' ');
    return TitreVerre(un, suite.join(' '), violet: false);
  }

  List<Widget> _connecter(bool clavier) => [
    if (!clavier) _salut(),
    _champ('email', 'courriel', 'Adresse e-mail', _f['mdp']!.requestFocus, clavier: TextInputType.emailAddress, remplissage: AutofillHints.email),
    _champ('mdp', 'cadenas', 'Mot de passe', _connexion, cache: true, dernier: true, fin: _oeil()),
    if (clavier) const SizedBox(height: 12) else _essai(),
    Suite('Se connecter', key: const ValueKey('suite'), violet: false, quand: _connexion),
  ];

  List<Widget> _inscription(bool clavier) => [
    if (!clavier) const TitreVerre('Première', 'fois', violet: true),
    _champ(
      'nom',
      'personne',
      'Nom ou pseudonyme',
      _f['courriel']!.requestFocus,
      clavier: TextInputType.name,
      remplissage: AutofillHints.name,
      capitales: TextCapitalization.words,
    ),
    _champ('courriel', 'courriel', 'Adresse e-mail', _suivant, clavier: TextInputType.emailAddress, remplissage: AutofillHints.email),
    const SizedBox(height: 12),
    Suite('Suivant', key: const ValueKey('suite'), violet: true, quand: _suivant),
  ];

  List<Widget> _cle(bool clavier) {
    final egal = _v('cle').length >= 8 && _v('cle') == _v('cle2'), v = _v('cle');
    return [
      if (!clavier)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Padding(padding: EdgeInsets.only(right: 8), child: TitreVerre('Votre mot', 'de passe', plume: false, violet: true)),
            ),
            Rond(
              'retour',
              nom: 'Revenir',
              dessin: 22,
              trait: 2.4,
              fond: const Color(0x1FFFFFFF),
              bord: const Color(0x4DFFFFFF),
              couleur: _blanc,
              quand: () => setState(() => _etape = _Etape.inscription),
            ),
          ],
        ),
      _champ(
        'cle',
        'cadenas',
        '8 signes au moins',
        _f['cle2']!.requestFocus,
        cache: true,
        remplissage: AutofillHints.newPassword,
        jauge: force(v),
        fin: v.isEmpty ? _bouton() : _oeil(),
      ),
      _champ(
        'cle2',
        'cadenas',
        'Encore une fois',
        _creer,
        cache: true,
        dernier: true,
        remplissage: AutofillHints.newPassword,
        fin: AnimatedOpacity(
          opacity: egal ? 1 : 0,
          duration: Duration(milliseconds: _calme ? 0 : 160),
          child: Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(right: 9),
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: _blanc),
            child: const Icone('coche', taille: 19, trait: 3, couleur: TeintesEntree.violetFonce),
          ),
        ),
      ),
      _conditions(),
      if (!clavier) Transform.translate(offset: const Offset(0, -8), child: _essai()),
      Suite('Créer mon compte', key: const ValueKey('suite'), violet: true, quand: _creer),
    ];
  }

  Widget _champ(
    String c,
    String icone,
    String texte,
    VoidCallback valider, {
    bool cache = false,
    bool dernier = false,
    TextInputType? clavier,
    String? remplissage,
    Widget? fin,
    double? jauge,
    TextCapitalization capitales = TextCapitalization.none,
  }) => ChampVerre(
    key: ValueKey(c),
    icone: icone,
    texte: texte,
    valeur: _t[c]!,
    foyer: _f[c]!,
    erreur: _erreurs[c],
    secousse: _secousse,
    cache: cache && !_voir,
    clavier: clavier,
    remplissage: remplissage == null ? null : [remplissage],
    suivant: !dernier,
    valider: valider,
    change: () => setState(() => _erreurs.remove(c)),
    fin: fin,
    jauge: jauge,
    capitales: capitales,
  );

  Widget _oeil() => Appui(
    nom: _voir ? 'Masquer le mot de passe' : 'Afficher le mot de passe',
    quand: () => setState(() => _voir = !_voir),
    child: SizedBox(
      width: 44,
      height: 48,
      child: Center(child: Icone(_voir ? 'oeilbarre' : 'oeil', taille: 21, trait: 1.8, couleur: _blanc)),
    ),
  );

  Widget _bouton() => Appui(
    nom: 'Proposer un mot de passe',
    quand: _proposer,
    child: Container(
      height: 48,
      padding: const EdgeInsets.only(right: 5),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(color: const Color(0x2BFFFFFF), borderRadius: BorderRadius.circular(16)),
        child: Text(
          'Proposer',
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
          style: archivo(13, poids: 650, couleur: _blanc),
        ),
      ),
    ),
  );

  Widget _conditions() {
    final faux = _erreurs.containsKey('cgu'),
        style = archivo(12.5, couleur: _blanc, hauteur: 1.3, espace: -.006),
        grand = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    void cocher() => setState(() {
      _cgu = !_cgu;
      _erreurs.remove('cgu');
    });
    Widget mot(String t) => ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: cocher,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(widthFactor: 1, child: Text(t, style: style)),
        ),
      ),
    );
    Widget lien(String t, String cle) => Appui(
      nom: 'Lire : $t',
      quand: () {
        FocusScope.of(context).unfocus();
        ouvrirLoi(context, cle);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Text(
            t,
            style: archivo(12.5, poids: 650, couleur: _blanc, hauteur: 1.3, espace: -.006, trait: TextDecoration.underline),
          ),
        ),
      ),
    );
    final phrase = [mot('J’accepte les '), lien('conditions', 'cgu'), mot(' et la '), lien('confidentialité', 'confidentialite')];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              container: true,
              checked: _cgu,
              label: faux ? _erreurs['cgu'] : 'J’accepte les conditions et la confidentialité',
              onTap: cocher,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: cocher,
                child: SizedBox(
                  width: 35,
                  height: 48,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _cgu ? _blanc : null,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: faux ? TeintesEntree.erreur : const Color(0xCCFFFFFF), width: faux ? 2 : 1.5),
                      ),
                      child: _cgu ? const Icone('coche', taille: 17, trait: 3, couleur: TeintesEntree.violetFonce) : null,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: grand
                  ? Wrap(children: phrase)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(children: phrase),
                    ),
            ),
          ],
        ),
        // La couleur ne suffit pas : l'erreur est aussi écrite.
        if (faux)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ExcludeSemantics(
              child: Text(_erreurs['cgu']!, style: archivo(12.5, poids: 600, couleur: TeintesEntree.erreurTexte, hauteur: 1.3)),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _bonneArrivee(Size s, double bas) {
    final lignes = _neuf ? ['Bienvenue', _bienvenue!] : [...ref.read(salutProvider).mots.split(' '), _bienvenue!];
    final fond = _violet ? const [Color(0x0026042A), Color(0xDB26042A), Color(0xF01E0321)] : const [Color(0x0005070E), Color(0xD105070E), Color(0xD105070E)];
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: _ouvrant ? 0.0 : 1.0),
      duration: Duration(milliseconds: _calme ? 0 : 450),
      builder: (_, o, w) => Opacity(opacity: o, child: w),
      child: Container(
        padding: EdgeInsets.fromLTRB(marge, 210, marge, 30 + bas),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: fond, stops: [0, _violet ? .56 : .62, 1]),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: TitreGeant(lignes, taille: tenir(lignes, s.width - 32, 86), couleur: _blanc, hauteur: .86),
            ),
            if (_neuf) ...[
              const SizedBox(height: 16),
              Text(typo('« Je suis la porte. »'), style: literata(20, poids: 500, couleur: _blanc, hauteur: 1.3, italique: true)),
              const SizedBox(height: 3),
              Text('Jean 10.9', style: archivo(13, poids: 600, couleur: const Color(0xDBFFFFFF))),
              const SizedBox(height: 26),
              Suite('Entrer', violet: _violet, quand: () => setState(_entrer)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Un élément du verre qui se lève à son tour : l'un après l'autre dans la nuit, au passage de la vague dans le violet.
class _Monte extends StatefulWidget {
  // Une clé fixe : quand le clavier efface le titre, le champ touché garde ce qu'on y écrit.
  const _Monte({super.key, required this.rang, required this.mer, required this.child});

  final int rang;
  final Mer? mer;
  final Widget child;

  @override
  State<_Monte> createState() => _MonteState();
}

class _MonteState extends State<_Monte> {
  bool _la = false;
  Timer? _attente;

  @override
  void initState() {
    super.initState();
    if (widget.mer case final m?) {
      _la = m.p == 1;
      m.addListener(_regarder);
    } else {
      _attente = Timer(Duration(milliseconds: 30 + 55 * widget.rang), () => setState(() => _la = true));
    }
  }

  void _regarder() {
    final b = context.findRenderObject();
    if (b is! RenderBox || !b.hasSize) return;
    final la = widget.mer!.p == 1 || widget.mer!.haut + 30 > b.localToGlobal(Offset.zero).dy;
    if (la != _la) setState(() => _la = la);
  }

  @override
  void dispose() {
    _attente?.cancel();
    widget.mer?.removeListener(_regarder);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(end: _la ? 0.0 : 1.0),
    duration: Duration(milliseconds: sobre(context) ? 0 : 500),
    curve: Courbes.douce,
    child: widget.child,
    builder: (_, r, w) => Transform.translate(
      offset: Offset(0, 26 * r),
      child: Opacity(opacity: 1 - r, child: w),
    ),
  );
}

/// Change de hauteur en douceur. Sans mouvement, il laisse faire.
class _Souple extends StatelessWidget {
  const _Souple({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      sobre(context) ? child : AnimatedSize(duration: const Duration(milliseconds: 300), curve: Courbes.douce, alignment: Alignment.bottomCenter, child: child);
}
