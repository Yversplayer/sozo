import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/textes.dart';

/// Les conditions et la confidentialité, avec les mots du site (outils/preparer.mjs les recopie).
void ouvrirLoi(BuildContext context, String cle) {
  final lue = rootBundle.loadString('assets/textes/lois.json').then((t) => (jsonDecode(t) as Map<String, dynamic>)[cle] as Map<String, dynamic>);
  ouvrirPanneau(
    context,
    titre: cle == 'cgu' ? 'Conditions' : 'Confidentialité',
    taille: 40,
    contenu: (defile) => FutureBuilder(
      future: lue,
      builder: (context, s) {
        final loi = s.data;
        if (loi == null) return const SizedBox.shrink();
        return ListView(
          controller: defile,
          padding: EdgeInsets.only(bottom: 32 + MediaQuery.viewPaddingOf(context).bottom),
          children: [
            for (final (cle, taille) in const [('date', 13.0), ('avis', 14.0)])
              if ((loi[cle] as String?)?.isNotEmpty ?? false)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(typo(loi[cle] as String), style: archivo(taille, couleur: Teintes.gris)),
                ),
            for (final b in loi['blocs'] as List) _Bloc(b[0] as String, b[1] as List),
          ],
        );
      },
    ),
  );
}

class _Bloc extends StatelessWidget {
  const _Bloc(this.sorte, this.morceaux);

  final String sorte;
  final List<dynamic> morceaux;

  @override
  Widget build(BuildContext context) {
    final titre = sorte.startsWith('h');
    final base = titre ? literata(sorte == 'h2' ? 21 : 18, couleur: Teintes.encre, hauteur: 1.24) : archivo(15.5, couleur: Teintes.encre, hauteur: 1.55);
    final texte = Text.rich(
      TextSpan(
        children: [
          for (final m in morceaux)
            TextSpan(
              text: typo(m[0] as String),
              style: m[1] == 'b' ? archivo(15.5, poids: 700, couleur: Teintes.encre, hauteur: 1.55) : null,
            ),
        ],
      ),
      style: base,
    );
    return Padding(
      padding: EdgeInsets.only(top: titre ? 18 : 0, bottom: 8),
      child: Semantics(
        header: titre,
        child: sorte == 'li'
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('·  ', style: base),
                  Expanded(child: texte),
                ],
              )
            : texte,
      ),
    );
  }
}
