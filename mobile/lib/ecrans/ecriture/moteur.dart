// Quill marque comme « à l’essai » tout ce qui touche au collage : on s’y tient à la version exacte du pubspec.
// ignore_for_file: experimental_member_use, deprecated_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:math';

// Quill porte encore les anciens widgets de Flutter : on n'en prend que ce qu'il réclame.
import 'package:flutter/material.dart' as ancien show TextSelectionThemeData;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart' as q;
import 'package:flutter_quill/internal.dart' show ClipboardServiceProvider;
import 'package:flutter_quill/quill_delta.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/manuscrit.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart' show menuTexte;
import '../../noyau/style/textes.dart';
import 'collage.dart';
import 'page.dart';

/// Ce qu'on peut faire à des mots, ou à un paragraphe.
enum Forme {
  gras(q.Attribute.bold),
  italique(q.Attribute.italic),
  souligne(q.Attribute.underline),
  barre(q.Attribute.strikeThrough),
  sousTitre(q.Attribute.h2),
  citation(q.Attribute.blockQuote),
  puces(q.Attribute.ul),
  numeros(q.Attribute.ol),
  gauche(null),
  centre(q.Attribute.centerAlignment),
  droite(q.Attribute.rightAlignment),
  justifie(q.Attribute.justifyAlignment);

  const Forme(this._attribut);

  final q.Attribute<dynamic>? _attribut;
}

/// Le contrôleur de Quill rouvre le clavier à chaque changement. Quand c'est un bouton qui change le texte, le clavier reste comme il est.
class _Controleur extends q.QuillController {
  _Controleur({required super.document, required super.selection, super.config});

  bool parBouton = false;

  @override
  bool get skipRequestKeyboard => parBouton;
  @override
  set skipRequestKeyboard(bool v) {}
}

enum _Geste { rien, taper, effacer, autre }

/// Le texte d'un chapitre pendant qu'on l'écrit. Le reste de l'application ne connaît que cette classe : Quill ne sort pas d'ici.
class MoteurTexte extends ChangeNotifier {
  MoteurTexte([String? json, int curseur = 0]) {
    final document = json == null ? q.Document() : q.Document.fromJson(jsonDecode(json) as List<dynamic>);
    _c = _Controleur(
      document: document,
      selection: TextSelection.collapsed(offset: curseur.clamp(0, document.length - 1)),
      config: q.QuillControllerConfig(clipboardConfig: q.QuillClipboardConfig(onClipboardPaste: _coller)),
    );
    _c
      ..onReplaceText = _avantDeChanger
      ..addListener(notifyListeners);
    // Quill annonce le changement après avoir prévenu : sans ce second appel, une annulation faite en dernier attendrait la sortie pour s'enregistrer.
    _suite = _c.document.changes.listen((_) {
      tour++;
      notifyListeners();
    });
  }

  /// Un texte simple devient un chapitre : une ligne, un paragraphe.
  static String deTexte(String t) => jsonEncode([
    {'insert': t.endsWith('\n') ? t : '$t\n'},
  ]);

  late final _Controleur _c;
  late final StreamSubscription<Object?> _suite;

  /// Avance à chaque changement du texte. Bouger le curseur ne compte pas.
  int tour = 0;

  @override
  void dispose() {
    _suite.cancel();
    _c.dispose();
    super.dispose();
  }

  String get json => jsonEncode(_c.document.toDelta().toJson());
  String get texte => _c.document.toPlainText().replaceAll('\uFFFC', '');
  int get mots => compterMots(texte);

  /// Rien d'écrit, et aucune mise en forme commencée.
  bool get vierge => _c.document.length == 1 && _c.document.root.children.first is q.Line && _c.document.root.children.first.style.isEmpty;

  int get curseur => _c.selection.extentOffset;
  bool get choisi => !_c.selection.isCollapsed;

  // ── Revenir en arrière ──────────────────────────────────────────────

  _Geste _dernier = _Geste.rien;
  int _suivis = 0;

  /// Annuler retire une phrase, pas une lettre : ce qui se tape d'affilée reste ensemble, jusqu'à une seconde d'arrêt ou soixante signes.
  bool _avantDeChanger(int ou, int n, Object? mis) {
    final h = _c.document.history, court = mis is String && mis.length <= 24 && !mis.contains('\n');
    final geste = court && mis.isNotEmpty
        ? _Geste.taper
        : court && n <= 24
        ? _Geste.effacer
        : _Geste.autre;
    final maintenant = DateTime.now().millisecondsSinceEpoch;
    _suivis = geste == _dernier ? _suivis + 1 : 0;
    if (geste == _Geste.autre || geste != _dernier || (_suivis > 60 && mis == ' ')) {
      _suivis = 0;
      h.lastRecorded = 0;
    } else if (maintenant - h.lastRecorded < 1000 + h.interval) {
      h.lastRecorded = maintenant + 1000 - h.interval;
    }
    _dernier = geste;
    return true;
  }

  /// Une action à elle seule : ni collée à la frappe d'avant, ni à celle d'après.
  void _agir(VoidCallback f) {
    _c.document.history.lastRecorded = 0;
    _dernier = _Geste.autre;
    _c.parBouton = true;
    try {
      f();
    } finally {
      _c.parBouton = false;
      _c.document.history.lastRecorded = 0;
    }
  }

  bool get peutAnnuler => _c.hasUndo;
  bool get peutRetablir => _c.hasRedo;
  void annuler() => _agir(_c.undo);
  void retablir() => _agir(_c.redo);

  // ── Mettre en forme ─────────────────────────────────────────────────

  static q.Attribute<dynamic> _sans(q.Attribute<dynamic> a) => q.Attribute.clone(a, null);

  /// Vrai si les mots choisis, ou l'endroit où l'on écrit, ont déjà cette forme.
  bool a(Forme f) {
    final s = _c.getSelectionStyle().attributes, attribut = f._attribut;
    if (attribut == null) return !s.containsKey(q.Attribute.align.key);
    return s[attribut.key]?.value == attribut.value;
  }

  /// Donne une forme, ou la retire si elle y est déjà.
  void former(Forme f) => _agir(() {
    final attribut = f._attribut;
    if (attribut == null) return _c.formatSelection(_sans(q.Attribute.centerAlignment));
    _c.formatSelection(a(f) && f.index < Forme.gauche.index ? _sans(attribut) : attribut);
  });

  /// Retire toutes les formes des mots choisis, ou du paragraphe où l'on est.
  void sansStyle() => _agir(() {
    var de = _c.selection.start, n = _c.selection.end - de;
    if (n == 0) {
      final ligne = _c.document.queryChild(de).node;
      if (ligne != null) {
        de = ligne.documentOffset;
        n = ligne.length - 1;
      }
    }
    for (final x in <q.Attribute<dynamic>>[q.Attribute.h2, q.Attribute.blockQuote, q.Attribute.ul, q.Attribute.centerAlignment]) {
      if (_c.document.collectAllStyles(de, n).any((s) => s.containsKey(x.key))) _c.formatText(de, n, _sans(x));
    }
    if (n == 0) return;
    for (final x in <q.Attribute<dynamic>>[q.Attribute.bold, q.Attribute.italic, q.Attribute.underline, q.Attribute.strikeThrough, q.Attribute.link]) {
      if (_c.document.collectAllStyles(de, n).any((s) => s.containsKey(x.key))) _c.formatText(de, n, _sans(x));
    }
  });

  /// Un petit trait, seul sur sa ligne. On continue dessous.
  void separer() => _agir(() {
    final de = _c.selection.start, n = _c.selection.end - de, texte = _c.document.toPlainText();
    final seul = de == 0 || texte[de - 1] == '\n';
    _c.document.compose(
      Delta()
        ..retain(de)
        ..insert(seul ? '' : '\n')
        ..insert({separation: ''})
        ..insert('\n')
        ..delete(n),
      q.ChangeSource.local,
    );
    _c.updateSelection(TextSelection.collapsed(offset: de + (seul ? 2 : 3)), q.ChangeSource.local);
  });

  /// L'adresse du lien où l'on est, s'il y en a un.
  String? get lien => _c.getSelectionStyle().attributes[q.Attribute.link.key]?.value as String?;

  /// Si l'on est dans un lien, le choisit en entier.
  void choisirLien() {
    final l = lien;
    if (l == null || choisi) return;
    q.Node? lie(q.Node? n) => n != null && n.style.attributes[q.Attribute.link.key]?.value == l ? n : null;
    final ici = lie(_c.queryNode(curseur)) ?? lie(_c.queryNode(max(0, curseur - 1)));
    if (ici == null) return;
    var de = ici, a = ici;
    while (lie(de.previous) != null) {
      de = de.previous!;
    }
    while (lie(a.next) != null) {
      a = a.next!;
    }
    choisir(de.documentOffset, a.documentOffset + a.length);
  }

  /// Les mots choisis, pour proposer un lien.
  String get motsChoisis => _c.document.getPlainText(_c.selection.start, _c.selection.end - _c.selection.start);

  /// Pose un lien sur les mots choisis. Sans mots choisis, on écrit [mots]. Une adresse vide retire le lien.
  void lier(String adresse, {String mots = ''}) => _agir(() {
    final de = _c.selection.start, n = _c.selection.end - de;
    if (adresse.isEmpty) {
      _c.formatSelection(_sans(q.Attribute.link));
    } else if (n > 0) {
      _c.formatText(de, n, q.LinkAttribute(adresse));
    } else {
      final t = mots.isEmpty ? adresse : mots;
      _c.document.compose(
        Delta()
          ..retain(de)
          ..insert(t, {q.Attribute.link.key: adresse}),
        q.ChangeSource.local,
      );
      _c.updateSelection(TextSelection.collapsed(offset: de + t.length), q.ChangeSource.local);
    }
  });

  /// Coller garde les titres, le gras, l'italique, les listes, les citations et les liens. Jamais une couleur, une police ou une image.
  Future<bool> _coller() async {
    final brut = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    Delta? d;
    if (brut != null && brut.isNotEmpty && brut == _c.pastePlainText && _c.pasteDelta.isNotEmpty) {
      d = _c.pasteDelta;
    } else {
      try {
        if (await ClipboardServiceProvider.instance.getHtmlText() case final h? when h.trim().isNotEmpty) d = deHtml(h);
      } on Object {
        // Le téléphone n’a pas su lire la mise en forme : le texte seul se colle quand même.
        d = null;
      }
    }
    if ((d == null || d.isEmpty) && (brut == null || brut.isEmpty)) return true;
    poser(d == null || d.isEmpty ? (Delta()..insert(brut!.replaceAll('\r\n', '\n').replaceAll('\r', '\n'))) : propre(d));
    return true;
  }

  @visibleForTesting
  Future<void> collerPourEssai() => _c.clipboardPaste();

  /// Pose un morceau de texte là où l’on est, et laisse le curseur après lui.
  void poser(Delta d) => _agir(() {
    final de = _c.selection.start, n = _c.selection.end - de;
    final change = Delta()..retain(de);
    d.toList().forEach(change.push);
    _c.document.compose(change..delete(n), q.ChangeSource.local);
    _c.updateSelection(TextSelection.collapsed(offset: de + d.toList().fold(0, (s, o) => s + o.length!)), q.ChangeSource.local);
  });

  /// Choisit des mots. Pour les essais, et pour revenir où l'on était.
  void choisir(int de, [int? a]) {
    final fin = _c.document.length - 1;
    _agir(() => _c.updateSelection(TextSelection(baseOffset: de.clamp(0, fin), extentOffset: (a ?? de).clamp(0, fin)), q.ChangeSource.local));
  }

  /// Remplace des signes comme le ferait le clavier.
  void remplacer(int de, int n, String t) => _c.replaceText(de, n, t, TextSelection.collapsed(offset: de + t.length));

  final _clef = GlobalKey<q.EditorState>();

  /// À quelle hauteur de la page se trouve le curseur, une fois la page dessinée.
  double? get hauteurCurseur => _clef.currentState?.renderEditor.getLocalRectForCaret(TextPosition(offset: curseur)).top;

  // ── Montrer ─────────────────────────────────────────────────────────

  static q.DefaultTextBlockStyle _bloc(TextStyle s, {double haut = 0, double bas = 0, double entre = 0, BoxDecoration? cadre}) =>
      q.DefaultTextBlockStyle(s, q.HorizontalSpacing.zero, q.VerticalSpacing(haut, bas), q.VerticalSpacing(0, entre), cadre);

  static q.DefaultStyles _styles(PageEcriture p) {
    final corps = p.corps, k = p.points / 18.5;
    return q.DefaultStyles(
      paragraph: _bloc(corps, bas: 11 * k),
      align: _bloc(corps, bas: 11 * k),
      h2: _bloc(archivo(27 * k, poids: 900, largeur: 66, couleur: p.encre, hauteur: 1.06, espace: -.008), haut: 13, bas: 9),
      // La liste et la citation ont leur propre espace, une seule fois, à la fin.
      lists: q.DefaultListBlockStyle(corps, q.HorizontalSpacing.zero, const q.VerticalSpacing(0, 11), const q.VerticalSpacing(0, 4), null, null),
      leading: _bloc(corps),
      quote: _bloc(
        corps.merge(const TextStyle(fontStyle: FontStyle.italic)),
        bas: 13,
        entre: 4,
        cadre: BoxDecoration(
          border: Border(left: BorderSide(color: p.marque, width: 4)),
        ),
      ),
      bold: TextStyle(
        fontVariations: p.nette ? archivo(p.points, poids: 760).fontVariations : [FontVariation('opsz', p.points), const FontVariation('wght', 760)],
      ),
      italic: const TextStyle(fontStyle: FontStyle.italic),
      underline: const TextStyle(decoration: TextDecoration.underline),
      strikeThrough: const TextStyle(decoration: TextDecoration.lineThrough),
      link: const TextStyle(decoration: TextDecoration.underline, decorationColor: Teintes.orchidee, decorationThickness: 2),
    );
  }

  /// Un sous-titre se montre en capitales. Le texte, lui, reste comme il a été écrit.
  static InlineSpan _morceau(BuildContext context, q.Node n, int de, String t, TextStyle? s, GestureRecognizer? r) {
    final grand = n.parent?.style.containsKey(q.Attribute.header.key) ?? false ? t.toUpperCase() : t;
    return TextSpan(text: grand.length == t.length ? grand : t, style: s, recognizer: r);
  }

  /// La page où l'on écrit. [haut] laisse la place du titre, [bas] celle de la barre d'outils. [sousLigne] : la place gardée sous la ligne qu'on écrit.
  Widget vue({
    required FocusNode foyer,
    required ScrollController defile,
    required double haut,
    double bas = 24,
    double sousLigne = 28,
    PageEcriture page = const PageEcriture(),
    void Function(String adresse)? lien,
  }) => q.QuillEditor(
    controller: _c,
    focusNode: foyer,
    scrollController: defile,
    config: q.QuillEditorConfig(
      editorKey: _clef,
      expands: true,
      padding: EdgeInsets.fromLTRB(20, haut, 20, bas),
      scrollBottomInset: sousLigne,
      scrollPhysics: const ClampingScrollPhysics(),
      customStyles: _styles(page),
      textSpanBuilder: _morceau,
      embedBuilders: [_Separation(page.marque)],
      unknownEmbedBuilder: const _Inconnu(),
      onTapOutsideEnabled: false,
      // Choisir un mot en lisant : sans le foyer, Quill le surligne mais n’ouvre aucun menu.
      onSingleLongTapStart: (_, _) {
        foyer.requestFocus();
        return false;
      },
      textSelectionThemeData: ancien.TextSelectionThemeData(
        cursorColor: page.curseur,
        selectionColor: const Color(0x66BF70D7),
        selectionHandleColor: Teintes.orchidee,
      ),
      textSelectionControls: materialTextSelectionControls,
      contextMenuBuilder: (_, etat) => menuTexte(etat.contextMenuButtonItems, etat.contextMenuAnchors),
      onLaunchUrl: lien,
      linkActionPickerDelegate: (_, adresse, _) async {
        lien?.call(adresse);
        return q.LinkMenuAction.none;
      },
    ),
  );
}

class _Separation extends q.EmbedBuilder {
  const _Separation(this.couleur);

  final Color couleur;

  @override
  String get key => separation;

  @override
  Widget build(BuildContext context, q.EmbedContext _) => Semantics(
    label: 'Séparation',
    child: Center(
      child: Container(
        width: 46,
        height: 5,
        margin: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(3)),
      ),
    ),
  );
}

/// Ce que cette version ne sait pas montrer garde sa place : rien n'est effacé.
class _Inconnu extends q.EmbedBuilder {
  const _Inconnu();

  @override
  String get key => '?';

  @override
  Widget build(BuildContext context, q.EmbedContext _) => const SizedBox(height: 8);
}
