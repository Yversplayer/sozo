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

  /// Donne un texte, et une image s'il y en a une, à WhatsApp ou à la fenêtre de partage du téléphone.
  Future<bool> partager(String texte, {Uint8List? image, bool whatsapp = false}) async {
    try {
      return await _canal.invokeMethod<bool>('partager', {'texte': texte, 'image': image, 'whatsapp': whatsapp}) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Pose une image dans les photos du téléphone.
  Future<bool> garderImage(Uint8List image) async {
    try {
      return await _canal.invokeMethod<bool>('photo', {'image': image}) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Où sont les photos choisies pour une couverture.
  Future<String> dossierCouvertures() async {
    try {
      return await _canal.invokeMethod<String>('dossier') ?? '';
    } on MissingPluginException {
      return '';
    }
  }

  /// Ouvre le choix de photos du téléphone, sans demander l'accès à toutes. Rend le nom de la photo posée, ou rien si on a renoncé.
  /// Celles qui ne sont pas dans [garder] ne servent plus : elles partent. Une image illisible lève une [PlatformException].
  Future<String?> choisirPhoto({required List<String> garder}) async {
    try {
      return await _canal.invokeMethod<String>('choisirPhoto', {'garder': garder});
    } on MissingPluginException {
      throw PlatformException(code: 'photo');
    }
  }

  /// Retire du téléphone les photos copiées par l'application. Les originaux ne bougent pas.
  Future<void> effacerPhotos() async {
    try {
      await _canal.invokeMethod<void>('effacerPhotos');
    } on MissingPluginException {
      // Rien n'est copié là où ce n'est pas encore écrit.
    }
  }

  /// Le texte d'un chapitre, tel qu'il a été gardé. Rien s'il n'y en a pas ; une [PlatformException] s'il ne se lit plus.
  Future<String?> lireTexte(String oeuvre, String chapitre) async {
    try {
      return await _canal.invokeMethod<String>('lireTexte', {'oeuvre': oeuvre, 'chapitre': chapitre});
    } on MissingPluginException {
      return null;
    }
  }

  /// Écrit le texte d'un chapitre, d'un seul coup : une coupure laisse l'ancien ou le nouveau, jamais une moitié.
  /// Une [PlatformException] si le téléphone n'a pas pu l'écrire.
  Future<void> garderTexte(String oeuvre, String chapitre, String texte) async {
    try {
      await _canal.invokeMethod<void>('garderTexte', {'oeuvre': oeuvre, 'chapitre': chapitre, 'texte': texte});
    } on MissingPluginException {
      throw PlatformException(code: 'texte');
    }
  }

  /// Retire du téléphone tous les textes écrits.
  Future<void> effacerTextes() async {
    try {
      await _canal.invokeMethod<void>('effacerTextes');
    } on MissingPluginException {
      // Rien n'est écrit là où ce n'est pas encore fait.
    }
  }

  /// Laisse la personne choisir où ranger un fichier. Faux si elle renonce ; une [PlatformException] s'il ne s'écrit pas.
  Future<bool> garderFichier(String nom, String texte) async {
    try {
      return await _canal.invokeMethod<bool>('garderFichier', {'nom': nom, 'texte': texte}) ?? false;
    } on MissingPluginException {
      throw PlatformException(code: 'fichier');
    }
  }

  /// Ouvre une adresse du web ou de courrier, dans l'application que la personne a choisie pour ça.
  Future<bool> ouvrirAdresse(String adresse) async {
    try {
      return await _canal.invokeMethod<bool>('ouvrirAdresse', {'adresse': adresse}) ?? false;
    } on MissingPluginException {
      return false;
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
