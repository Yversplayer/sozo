import 'package:material_ui/material_ui.dart';

import '../../noyau/style/champ.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';
import 'collage.dart';
import 'moteur.dart';

/// Pose un lien sur les mots choisis, le corrige, ou l'enlève.
Future<void> ouvrirLien(BuildContext context, MoteurTexte m) => ouvrirBas(context, titre: (const ['Un lien'], 46), enfant: _Lien(m));

class _Lien extends StatefulWidget {
  const _Lien(this.moteur);

  final MoteurTexte moteur;

  @override
  State<_Lien> createState() => _LienState();
}

class _LienState extends State<_Lien> {
  late final _choisi = widget.moteur.choisi, _avant = widget.moteur.lien;
  late final _adresse = TextEditingController(text: _avant ?? ''), _mots = TextEditingController(text: widget.moteur.motsChoisis.replaceAll('\n', ' '));
  String? _erreur;

  @override
  void dispose() {
    _adresse.dispose();
    _mots.dispose();
    super.dispose();
  }

  void _poser() {
    final a = adresse(_adresse.text);
    if (a == null) return setState(() => _erreur = 'Une adresse comme exemple.org');
    widget.moteur.lier(a, mots: _mots.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChampCadre(dit: 'L’adresse, comme exemple.org', texte: _adresse, signes: 500, adresse: true, ouvert: true, fini: _poser),
        if (_erreur case final e?)
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Semantics(
              liveRegion: true,
              child: Text(e, style: archivo(13, poids: 650, couleur: Teintes.violet)),
            ),
          ),
        if (!_choisi) ...[const SizedBox(height: 10), ChampCadre(dit: 'Les mots à toucher', texte: _mots, signes: 200, fini: _poser)],
        const SizedBox(height: 16),
        GrandBouton(_avant == null ? 'Poser le lien' : 'Changer le lien', hauteur: 56, quand: _poser),
        if (_avant != null) ...[
          const SizedBox(height: 9),
          BoutonSimple(
            'Enlever le lien',
            hauteur: 50,
            quand: () {
              widget.moteur.lier('');
              Navigator.of(context).pop();
            },
          ),
        ],
      ],
    );
  }
}
