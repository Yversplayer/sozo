import 'package:flutter/widgets.dart';

import '../../donnees/ecriture.dart';
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/textes.dart';

/// La page où l'on écrit : claire ou de nuit, sa taille et ses caractères.
@immutable
class PageEcriture {
  const PageEcriture({this.nuit = false, this.nette = false, this.points = 18.5});

  PageEcriture.de(Ecriture e) : this(nuit: e.nuit, nette: e.nette, points: e.taille.points);

  final bool nuit, nette;
  final double points;

  Color get fond => nuit ? Teintes.encre : Teintes.page;
  Color get encre => nuit ? const Color(0xFFEDE5DA) : Teintes.encre;
  Color get gris => nuit ? const Color(0xFFA89C8F) : Teintes.gris;
  Color get bord => nuit ? const Color(0x42EDE5DA) : Teintes.encre;

  /// Les boutons, et le panneau qui prend la place du clavier.
  Color get bouton => nuit ? const Color(0xFF231D1A) : Teintes.blanc;
  Color get panneau => nuit ? const Color(0xFF0D0B0A) : Teintes.papier;

  Color get curseur => nuit ? Teintes.or : Teintes.violet;

  /// Le trait d'une citation, la séparation, un avertissement : le violet de la marque ne se lit pas la nuit.
  Color get marque => nuit ? Teintes.orchidee : Teintes.violet;

  TextStyle get corps =>
      nette ? archivo(points - .5, poids: 450, couleur: encre, hauteur: 1.62) : literata(points, poids: 430, couleur: encre, hauteur: 1.62, espace: 0);

  @override
  bool operator ==(Object other) => other is PageEcriture && other.nuit == nuit && other.nette == nette && other.points == points;

  @override
  int get hashCode => Object.hash(nuit, nette, points);
}
