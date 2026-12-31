import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/manuscrit.dart';
import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';

/// Les chapitres d'une œuvre : en ouvrir un, le nommer, le déplacer, le copier, le retirer, en ajouter.
Future<void> ouvrirChapitres(BuildContext context, String oeuvre) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0x00000000),
  barrierColor: const Color(0x80181010),
  barrierLabel: 'Fermer',
  sheetAnimationStyle: sobre(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(curve: Courbes.douce, duration: Duration(milliseconds: 340), reverseDuration: Duration(milliseconds: 220)),
  builder: (_) => _Chapitres(oeuvre),
);

class _Chapitres extends ConsumerStatefulWidget {
  const _Chapitres(this.oeuvre);

  final String oeuvre;

  @override
  ConsumerState<_Chapitres> createState() => _ChapitresState();
}

class _ChapitresState extends ConsumerState<_Chapitres> {
  final _defile = ScrollController(), _titre = TextEditingController(), _foyer = FocusNode();

  /// Le chapitre qu'on renomme.
  String? _regle;
  bool _retires = false;
  Timer? _vers;

  @override
  void initState() {
    super.initState();
    // La liste s'ouvre sur le chapitre où l'on est.
    final rang = _m.rang;
    if (rang > 3) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_defile.hasClients) _defile.jumpTo(((rang - 2) * _haut).clamp(0, _defile.position.maxScrollExtent));
      });
    }
  }

  @override
  void dispose() {
    _vers?.cancel();
    _defile.dispose();
    _titre.dispose();
    _foyer.dispose();
    super.dispose();
  }

  double get _haut => 64 * MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(10) / 10;
  Manuscrit get _m => ref.read(etatProvider).oeuvres.manuscritDe(widget.oeuvre)!;
  void _changer(Manuscrit Function(Manuscrit) f, {bool touche = true}) =>
      ref.read(etatProvider.notifier).oeuvres((o) => o.ecrire(widget.oeuvre, f, touche ? ref.read(maintenantProvider)() : null));

  void _nommer() {
    final id = _regle;
    if (id == null) return;
    final t = _titre.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t != _m.chapitre(id)?.titre) _changer((m) => m.changer(id, (c) => c.avec(titre: t)));
    _foyer.unfocus();
    setState(() => _regle = null);
  }

  void _regler(Chapitre c) {
    _nommer();
    _titre.text = c.titre;
    setState(() => _regle = c.id);
    _foyer.requestFocus();
    _montrer(c.id);
  }

  /// Le clavier monte : la ligne qu'on écrit reste sous les yeux.
  void _montrer(String id) {
    _vers?.cancel();
    _vers = Timer(const Duration(milliseconds: 380), () {
      if (!mounted || !_defile.hasClients) return;
      final i = _m.chapitres.indexWhere((c) => c.id == id), p = _defile.position;
      final cible = (i * _haut - (p.viewportDimension - 120) / 2).clamp(0.0, p.maxScrollExtent);
      sobre(context) ? _defile.jumpTo(cible) : _defile.animateTo(cible, duration: const Duration(milliseconds: 220), curve: Courbes.douce);
    });
  }

  void _ouvrir(Chapitre c) {
    _nommer();
    if (c.id != _m.ouvert) _changer((m) => m.avec(ouvert: c.id), touche: false);
    Navigator.of(context).pop();
  }

  void _ajouter() {
    _nommer();
    final id = _m.libre;
    _changer((m) => m.ajouter().avec(ouvert: id));
    _regler(_m.chapitre(id)!);
  }

  Future<void> _doubler(Chapitre c) async {
    _nommer();
    final memoire = ref.read(memoireProvider), id = _m.libre;
    try {
      if (await memoire.lireTexte(widget.oeuvre, c.id) case final t?) await memoire.garderTexte(widget.oeuvre, id, t);
    } on PlatformException {
      return dire('La copie n’a pas pu se faire. Rien n’a changé.');
    }
    if (mounted) _changer((m) => m.doubler(c.id));
  }

  void _retirer(Chapitre c) {
    setState(() => _regle = null);
    _foyer.unfocus();
    final avant = _m;
    if (avant.chapitres.length < 2) return dire('Il en faut au moins un.');
    final etat = ref.read(etatProvider.notifier), rang = avant.chapitres.indexWhere((x) => x.id == c.id), quand = ref.read(maintenantProvider)();
    _changer((m) => m.retirer(c.id));
    dire(
      'Chapitre retiré.',
      annuler: () => etat.oeuvres(
        (o) => o.ecrire(widget.oeuvre, (m) {
          final n = m.remettre(c.id, rang);
          return avant.ouvert == c.id ? n.avec(ouvert: c.id) : n;
        }, quand),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(etatProvider.select((e) => e.oeuvres.manuscritDe(widget.oeuvre)))!;
    final taille = MediaQuery.sizeOf(context),
        sur = MediaQuery.viewPaddingOf(context),
        clavier = MediaQuery.viewInsetsOf(context).bottom,
        n = m.chapitres.length;
    return PopScope(
      onPopInvokedWithResult: (_, _) => _nommer(),
      child: Stack(
        children: [
          Container(
            constraints: BoxConstraints(maxHeight: clavier > 0 ? taille.height - sur.top - 6 : taille.height * .88),
            margin: EdgeInsets.only(top: sur.top),
            decoration: const BoxDecoration(
              color: Teintes.papier,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(color: Teintes.encre, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(marge, 16, marge, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          label: 'Chapitres, $n',
                          excludeSemantics: true,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Flexible(child: TitreGeant(['Chapitres'], taille: 46, couleur: Teintes.encre)),
                              const SizedBox(width: 6),
                              Text(
                                '($n)',
                                textScaler: TextScaler.noScaling,
                                style: geant(20, couleur: Teintes.encre, hauteur: 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Rond('croix', nom: 'Fermer', quand: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: marge),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Teintes.blanc,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Teintes.encre, width: contour),
                    ),
                    child: ReorderableListView.builder(
                      scrollController: _defile,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      buildDefaultDragHandles: false,
                      itemCount: n,
                      onReorderStart: (_) => HapticFeedback.selectionClick(),
                      onReorderItem: (de, vers) => _changer((m) => m.deplacer(de, vers)),
                      proxyDecorator: (enfant, _, _) => Material(color: Teintes.tilleul, child: enfant),
                      itemBuilder: (_, i) {
                        final c = m.chapitres[i];
                        return KeyedSubtree(key: ValueKey(c.id), child: c.id == _regle ? _reglage(c, i) : _rang(c, i, m));
                      },
                      footer: m.retires.isEmpty ? null : _corbeille(m),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(marge, 14, marge, clavier > 0 ? clavier + 12 : 24 + sur.bottom),
                  child: GrandBouton('Ajouter un chapitre', icone: 'plus', hauteur: 56, quand: _ajouter),
                ),
              ],
            ),
          ),
          // La phrase couvre un instant le bouton du bas, jamais un chapitre.
          const Message(bas: 24),
        ],
      ),
    );
  }

  Border? _dessus(int i) => i == 0
      ? null
      : const Border(
          top: BorderSide(color: Teintes.encre, width: contour),
        );

  Widget _numero(int i) => SizedBox(
    width: 30,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        '${i + 1}',
        textScaler: TextScaler.noScaling,
        style: geant(26, couleur: Teintes.encre, hauteur: 1),
      ),
    ),
  );

  Widget _rang(Chapitre c, int i, Manuscrit m) {
    final ici = c.id == m.ouvert, mots = c.mots > 0 ? motsDe(c.mots) : 'vide';
    final note = ici ? 'Ouvert, $mots' : '${mots[0].toUpperCase()}${mots.substring(1)}';
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        height: _haut,
        decoration: BoxDecoration(border: _dessus(i), color: ici ? Teintes.lilas : null),
        child: Row(
          children: [
            Expanded(
              child: Appui(
                nom: 'Chapitre ${i + 1}, ${c.titreDit}, $note',
                choisi: ici,
                enfonce: 1,
                quand: () => _ouvrir(c),
                child: Padding(
                  padding: const EdgeInsets.only(left: 13),
                  child: Row(
                    children: [
                      _numero(i),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.titreDit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: literata(17, couleur: Teintes.encre, hauteur: 1.2),
                            ),
                            Text(note, maxLines: 1, style: archivo(12.5, couleur: ici ? Teintes.encre : Teintes.gris, hauteur: 1.3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Appui(
              nom: 'Renommer, dupliquer ou supprimer ${c.titreDit}',
              quand: () => _regler(c),
              child: const SizedBox(
                width: 44,
                height: 64,
                child: Center(child: Icone('pointsv', taille: 20, couleur: Teintes.encre)),
              ),
            ),
            // Un lecteur d'écran déplace avec ses propres commandes.
            ReorderableDragStartListener(
              index: i,
              child: const SizedBox(
                width: 44,
                height: 64,
                child: ColoredBox(
                  color: Color(0x00000000),
                  child: Center(child: Icone('poignee', taille: 22, trait: 2.2, couleur: Teintes.encre)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reglage(Chapitre c, int i) {
    Widget action(String icone, String nom, VoidCallback f) => Appui(
      nom: nom,
      quand: f,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icone(icone, taille: 19, trait: 1.9, couleur: Teintes.encre),
            const SizedBox(width: 7),
            Text(nom, style: archivo(14, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
          ],
        ),
      ),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        decoration: BoxDecoration(border: _dessus(i), color: Teintes.tilleul),
        padding: const EdgeInsets.fromLTRB(13, 6, 9, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _numero(i),
                const SizedBox(width: 7),
                Expanded(
                  child: Semantics(
                    label: 'Titre du chapitre',
                    child: TextField(
                      contextMenuBuilder: menuChamp,
                      controller: _titre,
                      focusNode: _foyer,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      onSubmitted: (_) => _nommer(),
                      cursorColor: Teintes.violet,
                      style: literata(17, couleur: Teintes.encre, hauteur: 1.3),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Titre du chapitre',
                        hintStyle: literata(17, poids: 450, couleur: Teintes.gris, hauteur: 1.3),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Teintes.encre, width: 3)),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Teintes.encre, width: 3)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Rond(
                  'coche',
                  nom: 'Garder ce titre',
                  quand: _nommer,
                  taille: 44,
                  trait: 2.8,
                  fond: Teintes.violet,
                  bord: Teintes.violet,
                  couleur: const Color(0xFFFFFFFF),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 37),
              child: Wrap(
                spacing: 20,
                children: [action('copier', 'Dupliquer', () => unawaited(_doubler(c))), action('corbeille', 'Supprimer', () => _retirer(c))],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ce qu'on a retiré attend ici, avec son texte.
  Widget _corbeille(Manuscrit m) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LigneAction('corbeille', 'Chapitres retirés', valeur: '${m.retires.length}', quand: () => setState(() => _retires = !_retires)),
      if (_retires)
        for (final c in m.retires)
          Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.only(left: 16, right: 14),
            decoration: const BoxDecoration(
              color: Teintes.papier,
              border: Border(top: BorderSide(color: Color(0x59181010))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.titreDit,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: literata(16, couleur: Teintes.encre, hauteur: 1.25),
                      ),
                      Text(c.mots > 0 ? motsDe(c.mots) : 'Vide', style: archivo(12.5, couleur: Teintes.gris, hauteur: 1.3)),
                    ],
                  ),
                ),
                Lien('Remettre', nom: 'Remettre ${c.titreDit}', alignement: Alignment.center, quand: () => _changer((m) => m.remettre(c.id))),
              ],
            ),
          ),
    ],
  );
}
