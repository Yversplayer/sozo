import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/exemples.dart';
import '../../donnees/notes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../plume/reglages.dart';

/// Ouvre la page d'un texte court : un nouveau, un ancien, ou une phrase gardée dont on fait un texte.
/// Rend vrai si la personne l'a gardé « Pour moi ».
Future<bool?> ouvrirEcrire(BuildContext context, {TexteAMoi? texte, String? phrase, String? livre}) {
  final calme = sobre(context);
  return Navigator.of(context).push<bool>(
    PageRouteBuilder(
      transitionDuration: Duration(milliseconds: calme ? 0 : 280),
      reverseTransitionDuration: Duration(milliseconds: calme ? 0 : 220),
      pageBuilder: (_, _, _) => EcranEcrire(depart: texte, phrase: phrase, livre: livre),
      transitionsBuilder: (_, a, _, page) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Courbes.douce)).animate(a),
        child: page,
      ),
    ),
  );
}

/// Une page de couleur, une phrase, deux lignes, deux choix. Le texte s'enregistre tout seul.
class EcranEcrire extends ConsumerStatefulWidget {
  const EcranEcrire({super.key, this.depart, this.phrase, this.livre});

  final TexteAMoi? depart;
  final String? phrase, livre;

  @override
  ConsumerState<EcranEcrire> createState() => _EcranEcrireState();
}

class _EcranEcrireState extends ConsumerState<EcranEcrire> {
  late final _texte = TextEditingController(text: widget.depart?.texte ?? widget.phrase ?? '');
  final _foyer = FocusNode();
  late final AppLifecycleListener _vie;
  late final String _id;
  late EtatTexte _etat = widget.depart?.etat ?? EtatTexte.brouillon;
  late String? _sujet = widget.depart?.sujet, _livre = widget.depart?.livre ?? widget.livre;
  late final _passage = widget.depart?.passage ?? widget.phrase;
  late String _garde = widget.depart?.texte ?? '';
  Timer? _attente;
  bool _ecrit = false, _enregistre = false;

  @override
  void initState() {
    super.initState();
    _id = widget.depart?.id ?? ref.read(etatProvider).notes.libre(ref.read(maintenantProvider)());
    _vie = AppLifecycleListener(onHide: _garder);
  }

  @override
  void dispose() {
    _attente?.cancel();
    _vie.dispose();
    _texte.dispose();
    _foyer.dispose();
    super.dispose();
  }

  TexteAMoi get _maintenant => TexteAMoi(
    id: _id,
    texte: _texte.text,
    etat: _etat,
    sujet: _sujet,
    livre: _livre,
    passage: _passage,
    le: ref.read(maintenantProvider)().millisecondsSinceEpoch,
  );

  /// Un brouillon vidé disparaît ; un texte déjà gardé reste comme il était.
  void _garder({bool force = false}) {
    _attente?.cancel();
    final t = _texte.text, notes = ref.read(etatProvider.notifier);
    if (t.trim().isEmpty) {
      if (_etat == EtatTexte.brouillon && _garde.isNotEmpty) notes.notes((n) => n.retirer(_id));
      if (_etat == EtatTexte.brouillon) _garde = '';
      return;
    }
    if (t == _garde && !force) return;
    _garde = t;
    notes.notes((n) => n.poser(_maintenant));
  }

  void _change(String _) {
    setState(() => _ecrit = true);
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 400), () {
      _garder();
      if (mounted) {
        setState(() {
          _ecrit = false;
          _enregistre = _texte.text.trim().isNotEmpty;
        });
      }
    });
  }

  bool _vide() {
    if (_texte.text.trim().isNotEmpty) return false;
    _foyer.requestFocus();
    dire('Écrivez d’abord quelques mots.');
    return true;
  }

  void _pourMoi() {
    if (_vide()) return;
    _etat = EtatTexte.prive;
    _garder(force: true);
    Navigator.of(context).pop(true);
    dire('Gardé dans Notes. Personne d’autre ne le voit.');
  }

  void _publier() {
    if (_vide()) return;
    _garder(force: true);
    setState(() => _enregistre = true);
    dire('Publier : quand SŌZŌ sera en ligne. Votre texte est gardé.');
  }

  /// Le clavier se ferme pour choisir, et le choix se garde avec le texte.
  void _regler(VoidCallback f) {
    setState(f);
    if (_texte.text.trim().isNotEmpty) _garder(force: true);
  }

  Future<void> _choisirSujet() async {
    _foyer.unfocus();
    await ouvrirChoix(context, titre: 'Le sujet', liste: sujets, choisi: _sujet ?? '', poser: (x) => _regler(() => _sujet = x == _sujet ? null : x));
  }

  Future<void> _choisirLivre() async {
    _foyer.unfocus();
    await ouvrirBas(
      context,
      titre: (const ['Le livre'], 46),
      enfant: _Livres(choisi: _livre, poser: (id) => _regler(() => _livre = id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sur = MediaQuery.viewPaddingOf(context),
        clavier = MediaQuery.viewInsetsOf(context).bottom,
        haut = MediaQuery.sizeOf(context).height,
        n = _texte.text.characters.length,
        reste = signesTexte - n;
    // Sur un petit téléphone, quand le clavier est ouvert, la place va au texte.
    final serre = clavier > 0 && haut - clavier < 400;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: signes(hautClair: false, basClair: clavier == 0),
      child: PopScope(
        onPopInvokedWithResult: (_, _) => _garder(),
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: Teintes.lilas,
          body: DefaultTextStyle(
            style: texteCourant,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(14, sur.top > 36 ? sur.top + 2 : 38, marge, 0),
                      child: Row(
                        children: [
                          Rond('croix', nom: 'Fermer', quand: () => Navigator.of(context).maybePop()),
                          const Spacer(),
                          Semantics(
                            liveRegion: true,
                            child: Row(
                              children: [
                                if (reste >= 60 && !_ecrit && _enregistre) ...[
                                  const Icone('coche', taille: 15, trait: 3, couleur: Teintes.encre),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  reste < 60
                                      ? '$reste'
                                      : _ecrit
                                      ? '…'
                                      : _enregistre
                                      ? 'Sur ce téléphone'
                                      : '',
                                  style: archivo(13, poids: 650, couleur: Teintes.encre, hauteur: 1.2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(17, 16, 17, 8),
                        child: Semantics(
                          label: 'Votre texte',
                          child: TextField(
                            contextMenuBuilder: menuChamp,
                            controller: _texte,
                            focusNode: _foyer,
                            autofocus: true,
                            expands: true,
                            maxLines: null,
                            textAlignVertical: TextAlignVertical.top,
                            textCapitalization: TextCapitalization.sentences,
                            keyboardType: TextInputType.multiline,
                            inputFormatters: [LengthLimitingTextInputFormatter(signesTexte)],
                            cursorColor: Teintes.violet,
                            style: _lettre(n, Teintes.prune),
                            decoration: InputDecoration.collapsed(
                              hintText: 'Qu’avez-vous sur le cœur\u00A0?',
                              hintStyle: _lettre(0, Teintes.prune.withValues(alpha: .78)),
                              hintMaxLines: 4,
                            ),
                            onChanged: _change,
                          ),
                        ),
                      ),
                    ),
                    if (!serre)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: marge),
                        child: Column(
                          children: [
                            _Rang('Sujet', _sujet, _choisirSujet),
                            _Rang(_maintenant.cite ? 'Tiré de' : 'Livre', _livre == null ? null : livres[_livre]!.titre, _choisirLivre),
                          ],
                        ),
                      ),
                    _DeuxChoix(bas: clavier > 0 ? 0 : sur.bottom, pourMoi: _pourMoi, publier: _publier),
                  ],
                ),
                const Message(bas: 90),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// La phrase est grande tant qu'elle est courte.
  static TextStyle _lettre(int n, Color c) => literata(
    n < 70
        ? 34
        : n < 150
        ? 29
        : n < 250
        ? 24
        : 20,
    couleur: c,
    hauteur: 1.2,
  );
}

class _Rang extends StatelessWidget {
  const _Rang(this.nom, this.valeur, this.quand);

  final String nom;
  final String? valeur;
  final VoidCallback quand;

  @override
  Widget build(BuildContext context) => Appui(
    nom: '$nom, ${valeur ?? 'ajouter'}',
    quand: quand,
    enfonce: .99,
    child: Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x80181010))),
      ),
      child: Row(
        children: [
          TitreGeant([nom], taille: 21, couleur: Teintes.encre, entete: false),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              valeur ?? 'Ajouter',
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
              style: archivo(14, poids: 650, couleur: Teintes.encre, hauteur: 1.2),
            ),
          ),
          const SizedBox(width: 9),
          Icone(valeur == null ? 'plus' : 'chevron', taille: 17, trait: 2.3, couleur: Teintes.encre),
        ],
      ),
    ),
  );
}

/// Garder pour soi, ou publier. Les deux touchent les bords de l'écran.
class _DeuxChoix extends StatelessWidget {
  const _DeuxChoix({required this.bas, required this.pourMoi, required this.publier});

  final double bas;
  final VoidCallback pourMoi, publier;

  @override
  Widget build(BuildContext context) {
    Widget un(String nom, Color fond, Color encre, VoidCallback quand, {String? avant, String? apres}) => Expanded(
      child: Appui(
        nom: nom,
        quand: quand,
        enfonce: 1,
        child: Container(
          color: fond,
          padding: EdgeInsets.fromLTRB(marge, 0, 14, bas),
          child: Row(
            children: [
              if (avant != null) ...[Icone(avant, taille: 21, couleur: encre), const SizedBox(width: 9)],
              Expanded(child: TitreGeant([nom], taille: 31, couleur: encre, entete: false)),
              if (apres != null) Icone(apres, taille: 28, trait: 2.4, couleur: encre),
            ],
          ),
        ),
      ),
    );
    return Container(
      height: 70 + bas,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x80181010))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          un('Pour moi', Teintes.lilas, Teintes.encre, pourMoi, avant: 'cadenas'),
          un('Publier', Teintes.violet, const Color(0xFFFFFFFF), publier, apres: 'fleche'),
        ],
      ),
    );
  }
}

class _Livres extends StatelessWidget {
  const _Livres({required this.choisi, required this.poser});

  final String? choisi;
  final ValueChanged<String?> poser;

  @override
  Widget build(BuildContext context) {
    void prendre(String? id) {
      Navigator.of(context).pop();
      poser(id);
    }

    return Lignes([
      if (choisi != null) LigneAction('croix', 'Aucun livre', premiere: true, quand: () => prendre(null)),
      for (final (i, MapEntry(key: id, value: l)) in livres.entries.indexed)
        Appui(
          nom: '${l.titre}, de ${l.auteur}',
          choisi: id == choisi,
          enfonce: 1,
          quand: () => prendre(id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: id == choisi ? Teintes.lilas : null,
              border: i == 0 && choisi == null
                  ? null
                  : const Border(
                      top: BorderSide(color: Teintes.encre, width: contour),
                    ),
            ),
            child: Row(
              children: [
                Couverture(l.dessin, largeur: 40, rayon: const BorderRadius.all(Radius.circular(6))),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.titre, style: archivo(16, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
                      const SizedBox(height: 3),
                      Text(l.auteur, style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}
