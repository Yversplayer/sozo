import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';
import 'affiche.dart';
import 'fil.dart';
import 'gestes.dart';

class _Entree {
  _Entree(this.p, {this.vue = false});

  final TexteCourt p;
  final cle = UniqueKey();

  /// Ses lignes sont déjà montées.
  bool vue;
}

/// Un texte à la fois, et la page se pose en une demi-seconde : ensuite on peut toucher.
/// Le ressort d'origine en met une entière, et les touchers y sont perdus.
class PoseVite extends PageScrollPhysics {
  const PoseVite({super.parent});

  @override
  PoseVite applyTo(ScrollPhysics? ancestor) => PoseVite(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(mass: .5, stiffness: 240);

  @override
  Tolerance toleranceFor(ScrollMetrics metrics) => const Tolerance(distance: .5, velocity: 20);
}

/// Des affiches l'une sous l'autre : un geste, un texte. La page s'arrête toujours juste.
class Pile extends ConsumerStatefulWidget {
  const Pile({
    super.key,
    required this.depart,
    this.premier = 0,
    this.suite,
    this.cadrage = Cadrage.fil,
    this.actif = true,
    this.premiereVue = false,
    required this.vue,
    this.vide,
  });

  final List<TexteCourt> depart;
  final int premier;

  /// La suite du fil, sans fin. Sans elle, la liste s'arrête.
  final List<TexteCourt> Function(int combien)? suite;
  final Cadrage cadrage;
  final bool actif;

  /// La première affiche est arrivée en grandissant : ses lignes ne remontent pas.
  final bool premiereVue;

  /// Le texte qu'on regarde maintenant.
  final void Function(TexteCourt) vue;

  /// Plus rien à montrer.
  final VoidCallback? vide;

  @override
  ConsumerState<Pile> createState() => PileState();
}

class PileState extends ConsumerState<Pile> {
  late final _page = PageController(initialPage: widget.premier);
  late var _l = [for (final (i, p) in widget.depart.indexed) _Entree(p, vue: i == 0 && widget.premiereVue)];
  late int _ici = widget.premier;

  /// La liste d'avant, le temps d'« Annuler ».
  (List<_Entree>, int)? _avant;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _regarder(_ici));
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  TexteCourt? get ici => _ici < _l.length ? _l[_ici].p : null;

  void _regarder(int i) {
    if (!mounted || i >= _l.length) return;
    _ici = i;
    widget.vue(_l[i].p);
    // La suite se charge quatre écrans avant qu'on y arrive.
    if (widget.suite case final suite? when _l.length - i < 5) setState(() => _l.addAll(suite(4).map(_Entree.new)));
    // Et les deux affiches d'après se calculent pendant qu'on lit celle-ci.
    final m = Mesures.de(context, widget.cadrage);
    for (final e in _l.skip(i + 1).take(2)) {
      Future<void>.delayed(const Duration(milliseconds: 60), () {
        if (!mounted) return;
        Plan.de(e.p, m);
        if (photoDe(e.p) case final photo?) precacheImage(photo.image, context);
      });
    }
  }

  void surLaPremiere() {
    if (_page.hasClients && _ici != 0) _page.jumpToPage(0);
  }

  void enHaut() {
    if (!_page.hasClients || _ici == 0) return;
    if (sobre(context)) return _page.jumpToPage(0);
    if (_ici > 2) _page.jumpToPage(2);
    _page.animateToPage(0, duration: const Duration(milliseconds: 420), curve: Courbes.douce);
  }

  /// La toute première fois, la page se soulève pour montrer qu'elle glisse, puis se repose.
  Future<void> montrerLeGeste() async {
    if (!_page.hasClients || _page.offset > 4) return;
    await _page.animateTo(74, duration: const Duration(milliseconds: 460), curve: const Cubic(.3, .6, .2, 1));
    if (mounted && _page.offset > 70 && _page.offset < 78) {
      await _page.animateTo(0, duration: const Duration(milliseconds: 640), curve: const Cubic(.4, 0, .3, 1));
    }
  }

  /// Un texte signalé, une personne bloquée : l'affiche part et la suivante prend sa place. « Annuler » la ramène.
  Future<void> _trier() async {
    final e = ref.read(etatProvider);
    if (_avant case (final l, final i)? when l.every((x) => visible(x.p, e))) {
      setState(() => _l = l);
      _avant = null;
      _page.jumpToPage(i);
      return _regarder(i);
    }
    if (_l.every((x) => visible(x.p, e))) return;
    final i = _ici;
    if (_avant == null || !_avant!.$1.contains(_l[i])) _avant = ([..._l], i);
    final reste = [..._l.skip(i + 1).where((x) => visible(x.p, e))];
    if (reste.length < 2 && widget.suite != null) reste.addAll(widget.suite!(4).map(_Entree.new));
    final debut = [..._l.take(i + 1)], garde = [...debut.where((x) => visible(x.p, e))];
    if (visible(_l[i].p, e)) {
      setState(() => _l = [...garde, ...reste]);
      _page.jumpToPage(garde.length - 1);
      return _regarder(garde.length - 1);
    }
    if (garde.isEmpty && reste.isEmpty) return widget.vide?.call();
    if (reste.isNotEmpty) {
      setState(() => _l = [...debut, ...reste]);
      if (widget.actif && !sobre(context)) await _page.animateToPage(i + 1, duration: const Duration(milliseconds: 320), curve: Courbes.douce);
      if (!mounted) return;
    }
    final n = reste.isNotEmpty ? garde.length : garde.length - 1;
    setState(() => _l = [...garde, ...reste]);
    _page.jumpToPage(n);
    _regarder(n);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(etatProvider.select((e) => (e.textes['caches'], e.textes['bloques'])), (_, _) => _trier());
    final m = Mesures.de(context, widget.cadrage);
    return ColoredBox(
      color: Teintes.encre,
      child: PageView.builder(
        controller: _page,
        scrollDirection: Axis.vertical,
        physics: const PoseVite(parent: ClampingScrollPhysics()),
        pageSnapping: false,
        itemCount: _l.length,
        onPageChanged: _regarder,
        itemBuilder: (context, i) => _Page(_l[i], _page, i, m, widget.actif, key: _l[i].cle),
      ),
    );
  }
}

/// Une page : ses lignes montent quand on en voit le tiers, la première fois seulement.
class _Page extends ConsumerStatefulWidget {
  const _Page(this.entree, this.page, this.i, this.m, this.actif, {super.key});

  final _Entree entree;
  final PageController page;
  final int i;
  final Mesures m;
  final bool actif;

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> with SingleTickerProviderStateMixin {
  late final AnimationController _arrive;

  @override
  void initState() {
    super.initState();
    _arrive = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: Montee.duree),
      value: widget.entree.vue ? 1 : 0,
    );
    if (!widget.entree.vue) {
      widget.page.addListener(_voir);
      WidgetsBinding.instance.addPostFrameCallback((_) => _voir());
    }
  }

  @override
  void didUpdateWidget(_Page oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.actif && !oldWidget.actif) WidgetsBinding.instance.addPostFrameCallback((_) => _voir());
  }

  void _voir() {
    if (!mounted || !widget.actif || widget.entree.vue || !widget.page.hasClients || !widget.page.position.haveDimensions) return;
    if ((widget.page.page! - widget.i).abs() > .7) return;
    widget.entree.vue = true;
    widget.page.removeListener(_voir);
    sobre(context) ? _arrive.value = 1 : _arrive.forward();
  }

  @override
  void dispose() {
    widget.page.removeListener(_voir);
    _arrive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Affiche(widget.entree.p, mesures: widget.m, arrivee: _arrive, geste: (g, p) => faire(context, ref, g, p)),
  );
}

/// Le menu Inspiration : on tombe directement sur un texte.
class EcranInspiration extends ConsumerStatefulWidget {
  const EcranInspiration({super.key, required this.actif, this.penseeVue = false, required this.vue});

  final bool actif, penseeVue;
  final void Function(TexteCourt) vue;

  @override
  ConsumerState<EcranInspiration> createState() => EcranInspirationState();
}

class EcranInspirationState extends ConsumerState<EcranInspiration> {
  final _pile = GlobalKey<PileState>();
  late final _fil = Fil(() => ref.read(etatProvider));
  late final _debut = _fil.debut();
  Timer? _attente;

  @override
  void initState() {
    super.initState();
    _guetter();
  }

  @override
  void didUpdateWidget(EcranInspiration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.actif != oldWidget.actif) _guetter();
  }

  void _guetter() {
    _attente?.cancel();
    if (!widget.actif || ref.read(etatProvider).vus.contains('fil')) return;
    _attente = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || sobre(context) || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      if (_pile.currentState?.ici?.id != _debut.first.id) return;
      if (ref.read(etatProvider.notifier).premiereFois('fil')) _pile.currentState?.montrerLeGeste();
    });
  }

  void enHaut() => _pile.currentState?.enHaut();
  void surPensee() => _pile.currentState?.surLaPremiere();

  @override
  void dispose() {
    _attente?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Pile(key: _pile, depart: _debut, suite: _fil.suite, actif: widget.actif, premiereVue: widget.penseeVue, vue: widget.vue);
}

/// Une suite de textes, ouverte depuis l'accueil : exactement les mêmes affiches.
void ouvrirSuite(BuildContext context, List<String> ids, String id) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    transitionDuration: Duration(milliseconds: sobre(context) ? 0 : 260),
    reverseTransitionDuration: Duration(milliseconds: sobre(context) ? 0 : 200),
    pageBuilder: (_, _, _) => _Suite([for (final i in ids) texteDe(i)], ids.indexOf(id)),
    transitionsBuilder: (_, a, _, page) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, .04), end: Offset.zero).chain(CurveTween(curve: Courbes.douce)).animate(a),
        child: page,
      ),
    ),
  ),
);

class _Suite extends StatefulWidget {
  const _Suite(this.textes, this.premier);

  final List<TexteCourt> textes;
  final int premier;

  @override
  State<_Suite> createState() => _SuiteState();
}

class _SuiteState extends State<_Suite> {
  late final _vue = ValueNotifier(widget.textes[widget.premier]);

  @override
  void dispose() {
    _vue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = Mesures.de(context, Cadrage.suite);
    return ValueListenableBuilder(
      valueListenable: _vue,
      child: DefaultTextStyle(
        style: texteCourant,
        child: Stack(
          children: [
            Pile(depart: widget.textes, premier: widget.premier, cadrage: Cadrage.suite, vue: (p) => _vue.value = p, vide: () => Navigator.of(context).pop()),
            Positioned(
              left: 14,
              top: 36 + m.dh,
              child: Rond('retour', nom: 'Retour', fond: const Color(0xF0FCFAF5), quand: () => Navigator.of(context).pop()),
            ),
            const Message(bas: 150),
          ],
        ),
      ),
      builder: (context, p, page) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: signes(hautClair: hautFonce(p), basClair: foncee(basDe(p))),
        child: page!,
      ),
    );
  }
}
