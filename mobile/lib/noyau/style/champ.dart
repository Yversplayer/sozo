import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'couleurs.dart';
import 'elements.dart' show menuChamp;
import 'textes.dart';

/// Un champ à remplir : son nom au-dessus, et le contour violet quand on y écrit. Tout le cadre se touche.
class ChampCadre extends StatefulWidget {
  const ChampCadre({
    super.key,
    required this.dit,
    required this.texte,
    required this.signes,
    this.long = false,
    this.nom = false,
    this.adresse = false,
    this.ouvert = false,
    this.fini,
  });

  final String dit;
  final TextEditingController texte;
  final int signes;
  final bool long;

  /// Un nom de personne : une majuscule à chaque mot. Une adresse : le clavier qui va avec.
  final bool nom, adresse;

  /// Prêt à écrire dès qu'il paraît.
  final bool ouvert;

  /// « Terminé » sur le clavier, pour un champ d'une ligne.
  final VoidCallback? fini;

  @override
  State<ChampCadre> createState() => _ChampCadreState();
}

class _ChampCadreState extends State<ChampCadre> {
  final _foyer = FocusNode();

  @override
  void dispose() {
    _foyer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _foyer.requestFocus,
    child: ListenableBuilder(
      listenable: _foyer,
      builder: (context, champ) => Container(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
        decoration: BoxDecoration(
          color: Teintes.blanc,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _foyer.hasFocus ? Teintes.violet : Teintes.encre, width: contour),
          boxShadow: [if (_foyer.hasFocus) const BoxShadow(color: Teintes.violet, spreadRadius: 1.5)],
        ),
        child: champ,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(widget.dit, style: archivo(12.5, poids: 650, couleur: Teintes.gris, hauteur: 1.2)),
          ),
          const SizedBox(height: 3),
          Semantics(
            label: widget.dit,
            child: TextField(
              contextMenuBuilder: menuChamp,
              controller: widget.texte,
              focusNode: _foyer,
              autofocus: widget.ouvert,
              minLines: widget.long ? 3 : 1,
              maxLines: widget.long ? 5 : 1,
              keyboardType: widget.adresse ? TextInputType.emailAddress : null,
              autocorrect: !widget.adresse,
              textCapitalization: widget.adresse
                  ? TextCapitalization.none
                  : widget.nom
                  ? TextCapitalization.words
                  : TextCapitalization.sentences,
              textInputAction: widget.long ? TextInputAction.newline : TextInputAction.done,
              inputFormatters: [LengthLimitingTextInputFormatter(widget.signes)],
              cursorColor: Teintes.violet,
              style: archivo(17, poids: 600, couleur: Teintes.encre, hauteur: 1.35),
              decoration: const InputDecoration.collapsed(hintText: ''),
              onSubmitted: widget.long ? null : (_) => widget.fini?.call(),
            ),
          ),
        ],
      ),
    ),
  );
}
