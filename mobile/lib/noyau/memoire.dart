import 'dart:convert';

import 'package:flutter/services.dart';

/// La petite mémoire du téléphone, et rien d'autre : le nom, l'adresse, l'introduction déjà vue, les favoris.
/// Jamais un mot de passe.
class Memoire {
  const Memoire();

  static const _canal = MethodChannel('sozo/telephone');

  Future<Map<String, dynamic>> lire() async {
    try {
      final t = await _canal.invokeMethod<String>('lire');
      return t == null ? {} : jsonDecode(t) as Map<String, dynamic>;
    } on MissingPluginException {
      return {};
    } on FormatException {
      return {};
    }
  }

  Future<void> garder(Map<String, dynamic> m) async {
    try {
      await _canal.invokeMethod<void>('garder', {'texte': jsonEncode(m)});
    } on MissingPluginException {
      // Pas encore écrit pour l'iPhone : là, rien n'est gardé après la fermeture.
    }
  }

  /// Ouvre l'application de courrier de la personne, sans rien envoyer.
  Future<bool> ecrireA(String adresse) async {
    try {
      return await _canal.invokeMethod<bool>('courrier', {'adresse': adresse}) ?? false;
    } on MissingPluginException {
      return false;
    }
  }
}
