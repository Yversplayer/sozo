import 'package:flutter/widgets.dart';

/// Les seules couleurs de l'application (docs/STYLE.md, partie 2).
abstract final class Teintes {
  static const papier = Color(0xFFF3EEE5);
  static const blanc = Color(0xFFFCFAF5);
  static const page = Color(0xFFFBF8F1);
  static const sable = Color(0xFFE3D9CA);
  static const encre = Color(0xFF181010);
  static const brun = Color(0xFF271211);
  static const gris = Color(0xFF665C54);
  static const grisTitre = Color(0xFF857A70);
  static const grisBarre = Color(0xFFCFC5B8);
  static const violet = Color(0xFF900F95);
  // Les quatre violets de la plume.
  static const violetVif = Color(0xFFA514AC);
  static const violetMoyen = Color(0xFFA32BAE);
  static const violetProfond = Color(0xFF7A0B7F);
  static const violetNoir = Color(0xFF4E0852);
  static const orchidee = Color(0xFFBF70D7);
  static const prune = Color(0xFF390B3E);
  static const lilas = Color(0xFFCDB5EA);
  static const tilleul = Color(0xFFD5E37F);
  static const or = Color(0xFFEBB93F);
  static const orClair = Color(0xFFF8E2A2);
  static const orFonce = Color(0xFF8F6510);
}

/// L'entrée a ses propres couleurs : la nuit, le violet et la vague bleue.
abstract final class TeintesEntree {
  static const noir = Color(0xFF000000);
  static const nuit = Color(0xFF05070E);
  static const encreNuit = Color(0xFF0B1226);
  static const boutonNuit = Color(0xFFF1F5FF);
  static const violetFonce = Color(0xFF7A0B7F);
  static const encreVague = Color(0xFF12306F);
  static const erreur = Color(0xFFFFC2CF);
  static const erreurTexte = Color(0xFFFFE3E9);
}

/// Les courbes de mouvement (docs/STYLE.md, partie 8).
abstract final class Courbes {
  static const douce = Cubic(.2, .7, .2, 1);
  static const lumiere = Cubic(.34, 1.32, .5, 1);
  static const croix = Cubic(.5, 0, .3, 1);
  static const pli = Cubic(.55, 0, .15, 1);
}

/// L'épaisseur d'un contour : il veut dire « ça se touche ».
const contour = 1.5;
const marge = 16.0;
