import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/fiche.dart';
import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../ecriture/ecran_ecriture.dart';
import 'reglages.dart';

/// Ouvre une nouvelle œuvre, ou les infos d'une œuvre qui existe. Rend vrai si une œuvre vient d'être créée.
Future<bool?> ouvrirFiche(BuildContext context, {Oeuvre? oeuvre}) {
  final calme = sobre(context);
  return Navigator.of(context).push(
    PageRouteBuilder<bool>(
      transitionDuration: Duration(milliseconds: calme ? 0 : 260),
      reverseTransitionDuration: Duration(milliseconds: calme ? 0 : 200),
      pageBuilder: (_, _, _) => EcranFiche(oeuvre: oeuvre),
      transitionsBuilder: (_, a, _, page) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, .04), end: Offset.zero).chain(CurveTween(curve: Courbes.douce)).animate(a),
          child: page,
        ),
      ),
    ),
  );
}

/// Le titre d'abord, le reste quand on veut. Tout s'enregistre seul : fermer ne perd rien.
class EcranFiche extends ConsumerStatefulWidget {
  const EcranFiche({super.key, this.oeuvre});

  final Oeuvre? oeuvre;

  @override
  ConsumerState<EcranFiche> createState() => _EcranFicheState();
}

class _EcranFicheState extends ConsumerState<EcranFiche> {
  late final EtatNotifier _etat = ref.read(etatProvider.notifier);
  late final ValueNotifier<Fiche> _fiche;
  late final TextEditingController _titre;
  late final AppLifecycleListener _vie;
  final _foyer = FocusNode();
  Oeuvre? _origine;
  Timer? _attente, _clavier;
  bool _change = false, _creee = false;

  bool get _neuve => widget.oeuvre == null;

  @override
  void initState() {
    super.initState();
    final mes = ref.read(etatProvider).oeuvres;
    if (widget.oeuvre case final o?) _origine = mes.origine(o.id);
    _fiche = ValueNotifier(widget.oeuvre?.fiche ?? mes.brouillon);
    _titre = TextEditingController(text: _fiche.value.titre);
    // Un appel, l'écran qui s'éteint : ce qui est tapé est déjà gardé.
    _vie = AppLifecycleListener(onInactive: _garder);
    if (_neuve && _titre.text.isEmpty) _clavier = Timer(const Duration(milliseconds: 320), _foyer.requestFocus);
  }

  @override
  void dispose() {
    _attente?.cancel();
    _clavier?.cancel();
    _vie.dispose();
    _fiche.dispose();
    _titre.dispose();
    _foyer.dispose();
    super.dispose();
  }

  void _poser(Fiche f) {
    _fiche.value = f;
    _change = true;
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 400), _garder);
  }

  void _garder() {
    _attente?.cancel();
    if (!_change || _creee) return;
    _change = false;
    final f = _fiche.value, quand = ref.read(maintenantProvider)();
    _etat.oeuvres((m) => _neuve ? m.avec(brouillon: f) : m.modifier(widget.oeuvre!.id, f, quand));
  }

  void _creer({required bool ecrire}) {
    if (_creee) return;
    _creee = true;
    _attente?.cancel();
    final quand = ref.read(maintenantProvider)();
    _etat.oeuvres((m) => m.creer(_fiche.value, quand));
    final mes = ref.read(etatProvider).oeuvres;
    if (ecrire) return unawaited(ouvrirEcriture(context, mes.neuves.first, aLaPlace: true));
    Navigator.of(context).pop(true);
    dire(mes.tri == Tri.recent ? 'Gardée sur ce téléphone, en haut de la liste.' : 'Gardée sur ce téléphone.');
  }

  /// Le clavier se ferme d'abord : il ne revient pas quand le panneau se referme.
  void _ouvrir(Future<void> Function() panneau) {
    _clavier?.cancel();
    _foyer.unfocus();
    unawaited(panneau());
  }

  void _couverture() => _ouvrir(() => ouvrirCouverture(context, fiche: _fiche, dessin: _dessin, poser: _poser));

  DessinCouverture _dessin(Fiche f) => f.dessin(_origine?.titre, _origine?.dessin);

  @override
  Widget build(BuildContext context) {
    final vue = MediaQuery.viewPaddingOf(context), clavier = MediaQuery.viewInsetsOf(context).bottom, dh = max(0.0, vue.top - 36);
    return PopScope(
      onPopInvokedWithResult: (parti, _) {
        if (parti) _garder();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: signes(hautClair: false, basClair: false),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Teintes.papier,
          body: DefaultTextStyle(
            style: texteCourant,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.only(top: 42 + dh, bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: marge, bottom: 11),
                              child: Rond('croix', nom: 'Fermer', quand: () => Navigator.of(context).pop()),
                            ),
                            _haut(),
                            ValueListenableBuilder(valueListenable: _fiche, builder: (_, f, _) => _reste(f)),
                          ],
                        ),
                      ),
                      const Positioned(left: 0, right: 0, bottom: 0, height: 14, child: _Fondu()),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(marge, 0, marge, clavier > 0 ? clavier + 10 : 22 + vue.bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_neuve)
                        GrandBouton('Commencer à écrire', lilas: true, fin: 'fleche', hauteur: 60, taille: 23, quand: () => _creer(ecrire: true))
                      else
                        GrandBouton('C’est bon', lilas: true, hauteur: 60, taille: 23, quand: () => Navigator.of(context).pop()),
                      if (_neuve && clavier == 0) ...[
                        const SizedBox(height: 9),
                        BoutonSimple('Enregistrer pour plus tard', hauteur: 46, quand: () => _creer(ecrire: false)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Le titre géant, la couverture posée de travers, et le titre de l'œuvre.
  Widget _haut() {
    final double k = min(1.2, MediaQuery.sizeOf(context).width / 360), l = 84 * min(1.0, k);
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 144.4 * k + 48,
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, right: marge),
                  child: TitreGeant(_neuve ? const ['Nouvelle', 'œuvre'] : const ['Infos'], taille: 83 * k, couleur: Teintes.encre),
                ),
              ),
            ),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: marge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text('Titre', style: archivo(13.5, poids: 650, couleur: Teintes.encre, hauteur: 1.4)),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: Teintes.encre, width: 4)),
                      ),
                      child: Semantics(
                        label: 'Titre',
                        child: TextField(
                          contextMenuBuilder: menuChamp,
                          controller: _titre,
                          focusNode: _foyer,
                          minLines: 1,
                          maxLines: 3,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          inputFormatters: [LengthLimitingTextInputFormatter(60)],
                          cursorColor: Teintes.violet,
                          style: literata(28, couleur: Teintes.encre, hauteur: 1.2),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.only(top: 4, bottom: 7),
                            hintText: 'Sans titre',
                            hintStyle: literata(28, couleur: Teintes.gris.withValues(alpha: .9), hauteur: 1.2),
                          ),
                          onChanged: (t) => _poser(_fiche.value.avec(titre: propre(t))),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          right: 9,
          top: 72.2 * k + 10,
          child: Appui(
            nom: 'Changer la couverture',
            quand: _couverture,
            child: Transform.rotate(
              angle: 4 * pi / 180,
              alignment: Alignment.topRight,
              origin: const Offset(-10, 0),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10, bottom: 13),
                    child: ValueListenableBuilder(
                      valueListenable: _fiche,
                      builder: (_, f, _) => Couverture(_dessin(f), largeur: l),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Teintes.blanc,
                        border: Border.all(color: Teintes.encre, width: contour),
                      ),
                      child: const Icone('image', taille: 20, couleur: Teintes.encre),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reste(Fiche f) {
    final nom = ref.read(etatProvider).compte?.nom ?? '';
    void ligne(String titre, String dit, String valeur, int max, Fiche Function(String) avec, {bool long = false, bool personne = false}) =>
        _ouvrir(() => ouvrirChamp(context, titre: titre, dit: dit, valeur: valeur, signes: max, long: long, nom: personne, garder: (v) => _poser(avec(v))));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(marge, 5, marge, 0),
          child: _neuve ? Text('Tout le reste peut attendre.', style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.4)) : const SizedBox(height: 19),
        ),
        const SizedBox(height: 10),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: marge),
            child: Row(
              children: [
                for (final (i, g) in genres.indexed) ...[
                  if (i > 0) const SizedBox(width: 7),
                  _Genre(
                    g,
                    choisi: g == f.genre,
                    quand: () => _poser(_fiche.value.avec(genre: g)),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: marge),
          child: Lignes([
            _Champ(
              'Sous-titre',
              f.sousTitre,
              sinon: 'Ajouter',
              premiere: true,
              quand: () => ligne('Sous-titre', 'Sous-titre', f.sousTitre, 80, (v) => _fiche.value.avec(sousTitre: v)),
            ),
            _Champ(
              'Description',
              f.description.replaceAll('\n', ' '),
              sinon: 'Ajouter',
              quand: () => ligne('Description', 'Deux phrases pour donner envie', f.description, 240, (v) => _fiche.value.avec(description: v), long: true),
            ),
            _Champ(
              'Catégorie',
              f.categorie,
              sinon: 'Choisir',
              quand: () => _ouvrir(
                () => ouvrirChoix(
                  context,
                  titre: 'Catégorie',
                  liste: categories,
                  choisi: f.categorie,
                  poser: (v) => _poser(_fiche.value.avec(categorie: v)),
                ),
              ),
            ),
            _Champ(
              'Langue',
              f.langue,
              quand: () => _ouvrir(
                () => ouvrirChoix(
                  context,
                  titre: 'Langue',
                  liste: langues,
                  choisi: f.langue,
                  poser: (v) => _poser(_fiche.value.avec(langue: v)),
                ),
              ),
            ),
            _Champ(
              'Nom de plume',
              f.plume.isEmpty ? nom : f.plume,
              quand: () => ligne(
                'Nom de plume',
                'Le nom de l’auteur',
                f.plume.isEmpty ? nom : f.plume,
                40,
                // Le nom du compte ne se recopie pas : s'il change, l'œuvre suit.
                (v) => _fiche.value.avec(plume: v == nom ? '' : v),
                personne: true,
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

/// Le bas de la page s'efface sous les boutons.
class _Fondu extends StatelessWidget {
  const _Fondu();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00F3EEE5), Teintes.papier]),
      ),
    ),
  );
}

class _Genre extends StatelessWidget {
  const _Genre(this.nom, {required this.choisi, required this.quand});

  final String nom;
  final bool choisi;
  final VoidCallback quand;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom,
    choisi: choisi,
    quand: quand,
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: choisi ? Teintes.lilas : Teintes.blanc,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Teintes.encre, width: contour),
      ),
      child: Row(
        children: [
          if (choisi) ...[const Icone('coche', taille: 16, trait: 3, couleur: Teintes.encre), const SizedBox(width: 7)],
          Text(nom, style: archivo(14, poids: 650, couleur: Teintes.encre, hauteur: 1.2)),
        ],
      ),
    ),
  );
}

/// Un réglage : son nom, ce qu'on a mis, ou ce qu'on peut faire.
class _Champ extends StatelessWidget {
  const _Champ(this.nom, this.valeur, {required this.quand, this.sinon = '', this.premiere = false});

  final String nom, valeur, sinon;
  final VoidCallback quand;
  final bool premiere;

  @override
  Widget build(BuildContext context) {
    final vide = valeur.isEmpty;
    return Appui(
      nom: '$nom, ${vide ? sinon : valeur}',
      enfonce: 1,
      quand: quand,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(15, 6, 10, 6),
        decoration: BoxDecoration(
          border: premiere
              ? null
              : const Border(
                  top: BorderSide(color: Teintes.encre, width: contour),
                ),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: Row(
            children: [
              Text(nom, style: archivo(15, poids: 650, couleur: Teintes.encre, hauteur: 1.3)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  vide ? sinon : valeur,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: archivo(15, couleur: vide ? Teintes.gris : Teintes.encre, hauteur: 1.3),
                ),
              ),
              const SizedBox(width: 6),
              Icone(vide ? 'plus' : 'chevron', taille: 17, trait: 2.2, couleur: Teintes.encre),
            ],
          ),
        ),
      ),
    );
  }
}
