import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/manuscrit.dart';
import '../../noyau/etat.dart';
import '../../noyau/memoire.dart';
import '../../noyau/style/affiche.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import 'chapitres.dart';
import 'lien.dart';
import 'moteur.dart';
import 'options.dart';
import 'outils.dart';
import 'page.dart';

/// Ouvre une œuvre là où l'on s'était arrêté, ou au chapitre de rang [rang].
/// [aLaPlace] : elle remplace la page d'où l'on vient, qui rend [aLaPlace].
Future<void> ouvrirEcriture(BuildContext context, String oeuvre, {int? rang, bool? aLaPlace}) async {
  final boite = ProviderScope.containerOf(context, listen: false), etat = boite.read(etatProvider.notifier), quand = boite.read(maintenantProvider)();
  final m = boite.read(etatProvider).oeuvres.manuscritDe(oeuvre);
  if (m == null) return;
  etat.oeuvres((o) {
    final n = rang == null ? o : o.ecrire(oeuvre, (m) => m.avec(ouvert: m.chapitres[min(rang, m.chapitres.length - 1)].id));
    return n.avec(enEcriture: () => (id: oeuvre, le: quand.millisecondsSinceEpoch));
  });
  final calme = sobre(context);
  final page = PageRouteBuilder<void>(
    transitionDuration: Duration(milliseconds: calme ? 0 : 260),
    reverseTransitionDuration: Duration(milliseconds: calme ? 0 : 200),
    pageBuilder: (_, _, _) => EcranEcriture(oeuvre: oeuvre),
    transitionsBuilder: (_, a, _, page) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, .04), end: Offset.zero).chain(CurveTween(curve: Courbes.douce)).animate(a),
        child: page,
      ),
    ),
  );
  if (aLaPlace != null) {
    await Navigator.of(context).pushReplacement<void, bool>(page, result: aLaPlace);
  } else {
    await Navigator.of(context).push(page);
  }
}

enum _Garde { rien, enCours, fait, rate }

/// La page où l'on écrit. Tout s'enregistre seul : à chaque pause, au changement de chapitre, quand on sort, quand l'écran s'éteint.
class EcranEcriture extends ConsumerStatefulWidget {
  const EcranEcriture({super.key, required this.oeuvre});

  final String oeuvre;

  @override
  ConsumerState<EcranEcriture> createState() => _EcranEcritureState();
}

class _EcranEcritureState extends ConsumerState<EcranEcriture> with WidgetsBindingObserver {
  /// La hauteur du clavier de ce téléphone, connue dès qu'il s'est ouvert une fois : les outils prennent exactement sa place.
  static double _clavierConnu = 0;

  /// Le jour dont l'objectif a déjà fait vibrer.
  static String? _fete;

  /// La ligne du chapitre n'a pas la place de se montrer.
  bool _serre = false;

  late final EtatNotifier _etat = ref.read(etatProvider.notifier);
  late final Memoire _memoire = ref.read(memoireProvider);
  late final AppLifecycleListener _vie;
  final _foyer = FocusNode(debugLabel: 'texte');

  /// Un moteur par chapitre ouvert depuis qu'on est là : chacun garde de quoi revenir en arrière.
  final _moteurs = <String, MoteurTexte>{};
  final _defile = <String, ScrollController>{};

  /// Le tour de chaque texte tel qu'il est dans le téléphone.
  final _gardes = <String, int>{};
  final _garde = ValueNotifier(_Garde.rien);
  final _boutons = ValueNotifier<Boutons>((formes: 0, annuler: false, retablir: false, vierge: false));

  String _chapitre = '';

  /// Les mots de chaque chapitre au dernier enregistrement : la différence compte pour l'objectif du jour.
  final _comptes = <String, int>{};

  bool _abime = false, _outils = false, _seul = false, _enBas = false, _sorti = false;
  Timer? _pause, _pose, _entree;
  DateTime? _depuis;

  Manuscrit get _m => ref.read(etatProvider).oeuvres.manuscritDe(widget.oeuvre)!;
  MoteurTexte? get _moteur => _moteurs[_chapitre];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Un appel, l'écran qui s'éteint : ce qui est tapé part tout de suite vers le téléphone.
    _vie = AppLifecycleListener(onInactive: _garder, onHide: _garder);
    unawaited(_ouvrir(_m.ouvert));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final t in [_pause, _pose, _entree]) {
      t?.cancel();
    }
    _vie.dispose();
    for (final m in _moteurs.values) {
      m.dispose();
    }
    for (final d in _defile.values) {
      d.dispose();
    }
    _foyer.dispose();
    _garde.dispose();
    _boutons.dispose();
    super.dispose();
  }

  // ── Le chapitre ─────────────────────────────────────────────────────

  Future<void> _ouvrir(String id) async {
    _pause?.cancel();
    setState(() {
      _chapitre = id;
      _abime = false;
    });
    if (!_moteurs.containsKey(id)) {
      final c = _m.chapitre(id)!;
      MoteurTexte m;
      try {
        final t = await _memoire.lireTexte(widget.oeuvre, id);
        if (!mounted || _moteurs.containsKey(id)) return;
        m = MoteurTexte(t ?? (c.debut.isEmpty ? null : MoteurTexte.deTexte(c.debut)), c.curseur);
      } on Object {
        // Un texte qui ne se lit pas ne s'écrase jamais : on n'écrit pas par-dessus.
        if (mounted && _chapitre == id) setState(() => _abime = true);
        return;
      }
      _moteurs[id] = m;
      _defile[id] = ScrollController();
      _gardes[id] = m.tour;
      _comptes[id] = m.mots;
      m.addListener(() => _bouge(id));
      // La liste avait un autre compte : le téléphone s'est éteint juste avant de la corriger.
      if (!c.exemple && c.mots != m.mots) _etat.oeuvres((o) => o.ecrire(widget.oeuvre, (x) => x.changer(id, (c) => c.avec(mots: m.mots))));
      if (_chapitre != id) return;
    }
    final m = _moteurs[id]!;
    _garde.value = m.mots > 0 ? _Garde.fait : _Garde.rien;
    _voir();
    setState(() {});
    if (m.vierge && !_m.chapitre(id)!.exemple) {
      _entree?.cancel();
      _entree = Timer(const Duration(milliseconds: 320), _foyer.requestFocus);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revenir(id));
    }
  }

  /// Remet sous les yeux l'endroit où l'on écrivait.
  void _revenir(String id) {
    final d = _defile[id], y = _moteurs[id]?.hauteurCurseur;
    if (!mounted || id != _chapitre || d == null || !d.hasClients || y == null || _foyer.hasFocus) return;
    if (y > d.position.viewportDimension * .7) d.jumpTo(min(y - d.position.viewportDimension * .4, d.position.maxScrollExtent));
  }

  void _voir() {
    final m = _moteur;
    if (m == null) return;
    var formes = 0;
    for (final f in Forme.values) {
      if (m.a(f)) formes |= 1 << f.index;
    }
    _boutons.value = (formes: formes, annuler: m.peutAnnuler, retablir: m.peutRetablir, vierge: m.vierge);
  }

  // ── Garder ──────────────────────────────────────────────────────────

  bool get _toutGarde => _moteurs.entries.every((e) => _gardes[e.key] == e.value.tour);

  void _bouge(String id) {
    if (!mounted) return;
    if (id == _chapitre) _voir();
    if (_moteurs[id]!.tour == _gardes[id]) return;
    final m = DateTime.now();
    if (_garde.value != _Garde.enCours) {
      _garde.value = _Garde.enCours;
      _depuis = m;
    }
    // Une pause d'un peu plus d'une demi-seconde ; sans pause, toutes les trois secondes.
    final reste = 3000 - m.difference(_depuis!).inMilliseconds;
    _pause?.cancel();
    _pause = Timer(Duration(milliseconds: reste.clamp(0, 600)), _garder);
  }

  /// Écrit dans le téléphone tout ce qui a changé. Faux si le téléphone n'a pas pu.
  Future<bool> _garder() async {
    _pause?.cancel();
    final quand = ref.read(maintenantProvider)();
    var bien = true;
    for (final MapEntry(key: id, value: m) in _moteurs.entries.toList()) {
      final tour = m.tour;
      if (tour == _gardes[id]) continue;
      final texte = m.texte, mots = compterMots(texte), curseur = m.curseur;
      try {
        await _memoire.garderTexte(widget.oeuvre, id, m.json);
      } on PlatformException {
        bien = false;
        continue;
      }
      _gardes[id] = tour;
      final ecrits = mots - _comptes[id]!;
      _comptes[id] = mots;
      final jour = jourDe(quand), avant = ref.read(etatProvider).ecriture;
      Chapitre neuf(Chapitre c) => c.avec(mots: mots, debut: debutDe(texte), curseur: curseur, exemple: false);
      _etat.ecrit(
        (o) => o
            .ecrire(widget.oeuvre, (m) => m.changer(id, neuf), quand)
            .avec(enEcriture: _sorti ? null : () => (id: widget.oeuvre, le: quand.millisecondsSinceEpoch)),
        (e) => e.compter(jour, ecrits),
      );
      // L'objectif du jour vient d'être atteint : une petite vibration, rien à lire.
      if (_fete != jour && avant.motsDu(jour) < avant.but && ref.read(etatProvider).ecriture.motsDu(jour) >= avant.but) {
        _fete = jour;
        unawaited(HapticFeedback.mediumImpact());
      }
    }
    if (!mounted) return bien;
    if (!bien) {
      _garde.value = _Garde.rate;
      if (_serre && !_seul) dire('Pas enregistré. Le téléphone manque peut-être de place.');
      _pause = Timer(const Duration(seconds: 3), _garder);
    } else if (_toutGarde) {
      if (_garde.value != _Garde.rien || _moteur != null) _garde.value = (_moteur?.vierge ?? true) ? _Garde.rien : _Garde.fait;
    }
    return bien;
  }

  /// Retient l'endroit où l'on écrivait, sans dire qu'on y a touché.
  void _marquer() {
    if (_moteurs.isEmpty) return;
    _etat.oeuvres(
      (o) => o.ecrire(widget.oeuvre, (m) {
        for (final MapEntry(:key, :value) in _moteurs.entries) {
          m = m.changer(key, (c) => c.avec(curseur: value.curseur));
        }
        return m;
      }),
    );
  }

  // ── Entrer et sortir ────────────────────────────────────────────────

  bool _sort = false;

  Future<void> _sortir() async {
    // Un double toucher ne fait sortir qu'une fois.
    if (_sort) return;
    _sort = true;
    await _essayerDeSortir();
    _sort = false;
  }

  Future<void> _essayerDeSortir() async {
    _fermerClavier();
    if (await _garder()) {
      // L'état garde tout : la page peut partir.
      if (mounted) Navigator.of(context).pop();
    } else if (mounted) {
      unawaited(_pasGarde());
    }
  }

  Future<void> _pasGarde() => ouvrirBas(
    context,
    titre: (const ['Pas enregistré'], 40),
    enfant: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Le téléphone n’a pas pu garder ce texte. Il manque peut-être de place.', style: archivo(15, couleur: Teintes.encre)),
        const SizedBox(height: 18),
        GrandBouton(
          'Réessayer',
          hauteur: 56,
          quand: () {
            Navigator.of(context).pop();
            unawaited(_sortir());
          },
        ),
        const SizedBox(height: 9),
        BoutonSimple(
          'Copier le texte',
          icone: 'copier',
          hauteur: 54,
          quand: () {
            Clipboard.setData(ClipboardData(text: _moteur?.texte ?? ''));
            Navigator.of(context).pop();
            dire('Copié. Collez-le dans un message ou une note.');
          },
        ),
      ],
    ),
  );

  void _parti() {
    _sorti = true;
    _marquer();
    _etat.oeuvres((o) => o.avec(enEcriture: () => null));
  }

  void _fermerClavier() {
    _entree?.cancel();
    if (_outils) setState(() => _outils = false);
    _foyer.unfocus();
  }

  Future<void> _chapitres() async {
    _fermerClavier();
    await _garder();
    _marquer();
    if (!mounted) return;
    await ouvrirChapitres(context, widget.oeuvre);
    if (!mounted) return;
    if (_m.ouvert != _chapitre) {
      await _ouvrir(_m.ouvert);
    } else {
      setState(() {});
    }
  }

  Future<void> _options() async {
    final ecrivait = _outils || _inset > 0;
    _fermerClavier();
    await _garder();
    if (!mounted) return;
    await ouvrirOptions(context, widget.oeuvre, concentrer: () => setState(() => _seul = true));
    // Elle reprend sa phrase là où elle l'a laissée, sans avoir à retoucher la page.
    if (mounted && ecrivait) _foyer.requestFocus();
  }

  // ── Les outils ──────────────────────────────────────────────────────

  double get _inset {
    final v = View.of(context);
    return v.viewInsets.bottom / v.devicePixelRatio;
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    if (_inset == 0) _enBas = true;
    _pose?.cancel();
    // Le clavier monte ou descend image par image : on attend qu'il se pose.
    _pose = Timer(const Duration(milliseconds: 140), () {
      if (!mounted || _inset < 120) return;
      _clavierConnu = _inset;
      if (_outils && _enBas) setState(() => _outils = false);
    });
  }

  void _basculerOutils() {
    if (_outils) {
      _foyer.requestFocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
      // Avec un clavier à part, rien ne monte : les outils se ferment quand même.
      _pose?.cancel();
      _pose = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _outils = false);
      });
    } else {
      _pose?.cancel();
      _enBas = false;
      setState(() => _outils = true);
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    }
  }

  void _former(Forme f) {
    final m = _moteur;
    if (m == null) return;
    HapticFeedback.selectionClick();
    m.former(f);
  }

  Future<void> _lier() async {
    final m = _moteur;
    if (m == null) return;
    m.choisirLien();
    final clavier = !_outils;
    _fermerClavier();
    await ouvrirLien(context, m);
    if (mounted && clavier) _foyer.requestFocus();
  }

  Future<void> _toucherLien(String adresse) => ouvrirBas(
    context,
    titre: (const ['Le lien'], 46),
    enfant: Lignes([
      LigneAction(
        'fleche',
        'Ouvrir',
        note: adresse,
        premiere: true,
        quand: () async {
          Navigator.of(context).pop();
          if (!await _memoire.ouvrirAdresse(adresse)) dire('Rien, sur ce téléphone, n’ouvre ce lien.');
        },
      ),
      LigneAction(
        'crayon',
        'Modifier',
        quand: () {
          Navigator.of(context).pop();
          unawaited(_lier());
        },
      ),
      LigneAction(
        'corbeille',
        'Enlever',
        note: 'Les mots restent',
        quand: () {
          Navigator.of(context).pop();
          _moteur
            ?..choisirLien()
            ..lier('');
        },
      ),
    ]),
  );

  // ── La page ─────────────────────────────────────────────────────────

  (String, double, Size, TextScaler, PageEcriture, bool, double)? _clefVue;
  Widget? _vue;

  /// Une autre taille allonge ou raccourcit la page : on reste au même endroit du texte.
  void _garderLaPlace() {
    final d = _defile[_chapitre];
    if (d == null || !d.hasClients || d.position.maxScrollExtent == 0) return;
    final part = d.offset / d.position.maxScrollExtent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (d.hasClients) d.jumpTo((part * d.position.maxScrollExtent).clamp(0, d.position.maxScrollExtent));
    });
  }

  /// La page de texte se reconstruit seulement quand le chapitre ou la taille change : jamais pendant que le clavier monte.
  Widget _texte(MoteurTexte m, double haut, PageEcriture p) {
    final clef = (_chapitre, haut, MediaQuery.sizeOf(context), MediaQuery.textScalerOf(context), p, _seul, _clavierConnu);
    // La place qui reste sous la croix quand le clavier est là.
    final h = clef.$3.height, libre = h - (_clavierConnu > 0 ? _clavierConnu : h * .4) - 96;
    if (_clefVue != clef) {
      if (_clefVue case (final c, _, _, _, final avant, _, _) when c == _chapitre && avant != p) _garderLaPlace();
      _clefVue = clef;
      _vue = KeyedSubtree(
        key: ValueKey(_chapitre),
        child: m.vue(
          foyer: _foyer,
          defile: _defile[_chapitre]!,
          haut: haut,
          // En concentration, la ligne qu'on écrit reste au milieu de la place libre.
          bas: _seul ? h * .3 : 48,
          sousLigne: _seul ? max(28, libre * .4) : 28,
          page: p,
          lien: _toucherLien,
        ),
      );
    }
    return _vue!;
  }

  @override
  Widget build(BuildContext context) {
    final man = ref.watch(etatProvider.select((e) => e.oeuvres.manuscritDe(widget.oeuvre)))!;
    final p = PageEcriture.de(ref.watch(etatProvider.select((e) => e.ecriture)));
    final titre = ref.watch(etatProvider.select((e) => e.oeuvres.oeuvre(widget.oeuvre)?.titre)) ?? '';
    final ici = man.chapitre(_chapitre) ?? man.ici, taille = MediaQuery.sizeOf(context), sur = MediaQuery.viewPaddingOf(context);
    final clavier = MediaQuery.viewInsetsOf(context).bottom, hOutils = _clavierConnu >= 238 + sur.bottom ? _clavierConnu : 262 + sur.bottom;
    final ouvert = clavier > 0 || _outils, occupe = max(clavier, _outils ? hOutils : 0.0), barre = occupe + (ouvert && !_seul ? 66 : 0);
    final y = sur.top > 36 ? sur.top + 2 : 38.0;
    // Sur un petit téléphone, quand le clavier est ouvert, la place va au texte.
    final serre = ouvert && taille.height - barre - y - 118 < 190, haut = y + (serre || _seul ? 54 : 118);
    _serre = serre;
    final affiche = ici.titre.isEmpty ? null : composer(ici.titre, taille.width - 40, 84, 39);
    final agrandi = min(1.15, MediaQuery.textScalerOf(context).scale(10) / 10);
    final hTitre = affiche == null ? 0.0 : hauteurDe(affiche) * agrandi, debut = affiche == null ? 6.0 : hTitre + 23;
    final m = _moteur;
    // On ne quitte la page que quand tout est dans le téléphone.
    return ValueListenableBuilder(
      valueListenable: _garde,
      builder: (_, g, page) => PopScope(
        canPop: !_outils && !_seul && (g == _Garde.fait || g == _Garde.rien),
        onPopInvokedWithResult: (parti, _) {
          if (parti) return _parti();
          if (_outils) return setState(() => _outils = false);
          if (_seul) return setState(() => _seul = false);
          unawaited(_sortir());
        },
        child: page!,
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: signes(hautClair: p.nuit, basClair: p.nuit),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: p.fond,
          body: DefaultTextStyle(
            style: texteCourant,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: haut,
                  bottom: barre,
                  child: _abime
                      ? _Abime(page: p, reessayer: () => unawaited(_ouvrir(_chapitre)))
                      : m == null
                      ? const SizedBox.shrink()
                      : ClipRect(
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: MediaQuery(
                                  data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
                                  child: Semantics(container: true, label: 'Le texte du chapitre', child: _texte(m, debut, p)),
                                ),
                              ),
                              Positioned(
                                left: 20,
                                right: 20,
                                top: 0,
                                child: IgnorePointer(
                                  child: AnimatedBuilder(
                                    animation: _defile[_chapitre]!,
                                    builder: (_, enfant) {
                                      final d = _defile[_chapitre]!;
                                      return Transform.translate(offset: Offset(0, d.hasClients ? -d.offset : 0), child: enfant);
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        if (affiche != null)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 8, bottom: 15),
                                            child: SizedBox(
                                              height: hTitre,
                                              child: FittedBox(
                                                alignment: Alignment.topLeft,
                                                fit: BoxFit.scaleDown,
                                                child: TitreGeant(affiche.$1, taille: affiche.$2, couleur: p.encre),
                                              ),
                                            ),
                                          )
                                        else
                                          const SizedBox(height: 6),
                                        ValueListenableBuilder(
                                          valueListenable: _boutons,
                                          builder: (_, b, _) => !b.vierge
                                              ? const SizedBox.shrink()
                                              : Text(
                                                  ici.exemple
                                                      ? 'Un chapitre d’exemple, sans texte.\nVous pouvez écrire ici.'
                                                      : 'Écrivez.\nLa première phrase a le droit d’être mauvaise.',
                                                  style: p.corps.copyWith(color: p.gris),
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                // Le reste est caché, pas ce qui met le texte en danger.
                if (_seul)
                  Positioned(
                    left: 20,
                    right: 74,
                    top: y,
                    height: 46,
                    child: ValueListenableBuilder(
                      valueListenable: _garde,
                      builder: (_, g, _) => Align(
                        alignment: Alignment.centerRight,
                        child: g != _Garde.rate
                            ? null
                            : Semantics(
                                liveRegion: true,
                                child: Text('Pas enregistré', maxLines: 1, style: archivo(12.5, poids: 750, couleur: p.marque, hauteur: 1.2)),
                              ),
                      ),
                    ),
                  ),
                if (_seul)
                  Positioned(
                    right: 14,
                    top: y,
                    child: Rond(
                      'croix',
                      nom: 'Quitter la concentration',
                      fond: p.bouton,
                      bord: p.bord,
                      couleur: p.encre,
                      quand: () => setState(() => _seul = false),
                    ),
                  )
                else
                  _Haut(
                    page: p,
                    options: _options,
                    y: y,
                    boutons: _boutons,
                    moteur: () => _moteur,
                    retour: _sortir,
                    fini: () => ouvert ? _fermerClavier() : unawaited(_sortir()),
                  ),
                if (!serre && !_seul)
                  Positioned(
                    left: 14,
                    right: 18,
                    top: y + 58,
                    child: _Ligne(
                      page: p,
                      titre: titre,
                      rang: man.chapitres.indexWhere((c) => c.id == ici.id),
                      sur: man.chapitres.length,
                      garde: _garde,
                      quand: _chapitres,
                    ),
                  ),
                if (ouvert && !_seul) ...[
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: occupe + 7,
                    child: BarreOutils(page: p, boutons: _boutons, outils: _outils, former: _former, basculer: _basculerOutils),
                  ),
                  if (_outils)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: hOutils,
                      child: PanneauOutils(
                        page: p,
                        boutons: _boutons,
                        former: _former,
                        sansStyle: () => _moteur?.sansStyle(),
                        lier: _lier,
                        separer: () => _moteur?.separer(),
                      ),
                    ),
                ],
                Message(bas: 26, dessus: ouvert && !_seul ? 66 : 0, nuit: p.nuit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Les premières lignes d'un chapitre, pour les listes et la recherche.
String debutDe(String t) {
  final d = t.trimLeft();
  return d.length <= 400 ? d.trimRight() : d.substring(0, 400);
}

/// Retour, annuler et rétablir, les options, terminer.
class _Haut extends StatelessWidget {
  const _Haut({
    required this.page,
    required this.options,
    required this.y,
    required this.boutons,
    required this.moteur,
    required this.retour,
    required this.fini,
  });

  final PageEcriture page;
  final VoidCallback options;
  final double y;
  final ValueListenable<Boutons> boutons;
  final MoteurTexte? Function() moteur;
  final VoidCallback retour, fini;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 14,
    right: 14,
    top: y,
    child: Row(
      children: [
        Rond('retour', nom: 'Retour', fond: page.bouton, bord: page.bord, couleur: page.encre, quand: retour),
        const Spacer(),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: page.bouton,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: page.bord, width: contour),
          ),
          child: ValueListenableBuilder(
            valueListenable: boutons,
            builder: (_, b, _) => Row(
              children: [
                for (final (icone, nom, peut, f) in [
                  ('annuler', 'Annuler', b.annuler, () => moteur()?.annuler()),
                  ('retablir', 'Rétablir', b.retablir, () => moteur()?.retablir()),
                ])
                  Appui(
                    nom: nom,
                    quand: peut ? f : null,
                    child: Opacity(
                      opacity: peut ? 1 : .36,
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: Center(child: Icone(icone, taille: 21, couleur: page.encre)),
                      ),
                    ),
                  ),
                Appui(
                  nom: 'Options',
                  quand: options,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: Center(
                      child: Icone('points', taille: 22, trait: .1, couleur: page.encre, plein: page.encre),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Rond('coche', nom: 'Terminer', quand: fini, fond: Teintes.or, dessin: 24, trait: 2.8),
      ],
    ),
  );
}

/// L'œuvre, le chapitre où l'on est, et si le texte est gardé. Toucher ouvre les chapitres.
class _Ligne extends StatelessWidget {
  const _Ligne({required this.page, required this.titre, required this.rang, required this.sur, required this.garde, required this.quand});

  final PageEcriture page;
  final String titre;
  final int rang, sur;
  final ValueListenable<_Garde> garde;
  final VoidCallback quand;

  @override
  Widget build(BuildContext context) {
    final ou = 'Chapitre ${rang + 1}${sur > 1 ? ' sur $sur' : ''}';
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Appui(
        nom: '$titre, $ou. Voir les chapitres',
        quand: quand,
        enfonce: .985,
        child: SizedBox(
          height: 46,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Teintes.lilas,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Teintes.encre, width: contour),
                ),
                child: const Icone('chapitres', taille: 21, trait: 2.3, couleur: Teintes.encre),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: archivo(14, poids: 700, couleur: page.encre, hauteur: 1.25),
                    ),
                    Text(ou, maxLines: 1, style: archivo(12.5, couleur: page.gris, hauteur: 1.25)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder(
                valueListenable: garde,
                builder: (_, g, _) => Row(
                  children: [
                    if (g == _Garde.fait) ...[Icone('coche', taille: 14, trait: 3, couleur: page.gris), const SizedBox(width: 6)],
                    Text(switch (g) {
                      _Garde.rien => '',
                      _Garde.enCours => '…',
                      _Garde.fait => 'Sur ce téléphone',
                      _Garde.rate => 'Pas enregistré',
                    }, style: archivo(12.5, poids: g == _Garde.rate ? 750 : 650, couleur: g == _Garde.rate ? page.marque : page.gris, hauteur: 1.2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le fichier du chapitre ne se lit pas. On le dit, et on n'y touche pas.
class _Abime extends StatelessWidget {
  const _Abime({required this.page, required this.reessayer});

  final PageEcriture page;
  final VoidCallback reessayer;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TitreGeant(const ['Ce chapitre', 'ne s’ouvre pas.'], taille: 40, couleur: page.encre),
        const SizedBox(height: 14),
        Text('Son texte est toujours dans ce téléphone. Rien n’a été effacé.', style: archivo(15, couleur: page.encre)),
        const SizedBox(height: 18),
        BoutonSimple('Réessayer', hauteur: 54, quand: reessayer),
      ],
    ),
  );
}
