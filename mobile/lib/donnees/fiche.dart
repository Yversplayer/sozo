import 'package:flutter/widgets.dart' show Color;

import '../noyau/style/couleurs.dart';
import '../noyau/style/couverture.dart';

const genres = ['Récit', 'Poésie', 'Conte', 'Témoignage', 'Recueil'];
const categories = ['Foi', 'Prière', 'Méditation', 'Louange', 'Spiritualité'];
const langues = ['Français', 'Lingala', 'Swahili', 'Kikongo', 'Tshiluba', 'Anglais'];

/// Les photos choisies par l'équipe, libres de droits, et ce qu'on y voit.
const photosEquipe = <(Cadre, String)>[
  (Cadre('foi-soleil-mer', y: 60), 'Soleil sur la mer'),
  (Cadre('foi-champ-dore', x: 14), 'Champ doré'),
  (Cadre('couv-silhouette', x: 18), 'Enfant qui lit'),
  (Cadre('foi-bougie-nuit', y: 60), 'Bougie dans la nuit'),
  (Cadre('lectrice-foret', y: 78), 'Lecture en forêt'),
  (Cadre('trail-fenetre', y: 74), 'Fenêtre ouverte'),
  (Cadre('foi-aube-bras', y: 60), 'Bras levés à l’aube'),
  (Cadre('couv-marais', x: 92), 'Barque sur l’eau'),
];

/// Les neuf couleurs d'une couverture, chacune avec son soleil.
enum Ton {
  lilas('Lilas', Teintes.lilas),
  violet('Violet', Teintes.violet, soleil: Teintes.orchidee, clair: true),
  prune('Prune', Teintes.prune, soleil: Teintes.orchidee, clair: true),
  noir('Noir', Teintes.encre, clair: true),
  brun('Brun', Teintes.brun, soleil: Teintes.or, clair: true),
  or('Or', Teintes.or),
  tilleul('Tilleul', Teintes.tilleul),
  sable('Sable', Teintes.sable),
  papier('Crème', Teintes.papier);

  const Ton(this.nom, this.couleur, {this.soleil = Teintes.violet, this.clair = false});

  final String nom;
  final Color couleur, soleil;
  final bool clair;
}

/// Ce que l'auteur a choisi derrière le titre : une couleur, une photo de l'équipe, ou la sienne.
class Fond {
  const Fond.ton(Ton this.ton) : photo = null, mienne = null;
  const Fond.photo(String this.photo) : ton = null, mienne = null;
  const Fond.mienne(String this.mienne) : ton = null, photo = null;

  static Fond? lu(Object? m) => switch (m) {
    {'ton': final String t} when Ton.values.asNameMap().containsKey(t) => Fond.ton(Ton.values.byName(t)),
    {'photo': final String p} when photosEquipe.any((x) => x.$1.nom == p) => Fond.photo(p),
    {'mienne': final String n} when RegExp(r'^\w+\.jpg$').hasMatch(n) => Fond.mienne(n),
    _ => null,
  };

  final Ton? ton;

  /// Le nom d'une photo de l'équipe.
  final String? photo;

  /// Le nom du fichier, dans le dossier des couvertures du téléphone.
  final String? mienne;

  Map<String, dynamic> get aGarder => {'ton': ?ton?.name, 'photo': ?photo, 'mienne': ?mienne};

  DessinCouverture dessin(String titre) {
    if (ton case final t?) return composerCouverture(titre, fond: t.couleur, soleil: t.soleil, clair: t.clair);
    if (mienne case final n?) return composerCouverture(titre, fichier: n);
    return composerCouverture(titre, photo: photosEquipe.firstWhere((x) => x.$1.nom == photo).$1);
  }
}

/// Ce qu'on règle d'une œuvre. Rien n'est obligatoire.
class Fiche {
  const Fiche({
    this.titre = '',
    this.genre = 'Récit',
    this.sousTitre = '',
    this.description = '',
    this.categorie = '',
    this.langue = 'Français',
    this.plume = '',
    this.fond,
  });

  /// Relit ce qui était gardé. Une valeur inconnue reprend celle du départ.
  factory Fiche.lue(Map<String, dynamic> m) {
    String texte(String k, int max) => switch (m[k]) {
      final String t => t.length > max ? t.substring(0, max) : t,
      _ => '',
    };
    String choix(String k, List<String> l, String sinon) => l.contains(m[k]) ? m[k] as String : sinon;
    return Fiche(
      titre: texte('titre', 200),
      genre: choix('genre', genres, 'Récit'),
      sousTitre: texte('sousTitre', 80),
      description: texte('description', 240),
      categorie: choix('categorie', categories, ''),
      langue: choix('langue', langues, 'Français'),
      plume: texte('plume', 40),
      fond: Fond.lu(m['fond']),
    );
  }

  /// [plume] vide : le nom du compte. [fond] vide : le tilleul d'une œuvre neuve, ou le dessin d'origine.
  final String titre, genre, sousTitre, description, categorie, langue, plume;
  final Fond? fond;

  Fiche avec({String? titre, String? genre, String? sousTitre, String? description, String? categorie, String? langue, String? plume, Fond? fond}) => Fiche(
    titre: titre ?? this.titre,
    genre: genre ?? this.genre,
    sousTitre: sousTitre ?? this.sousTitre,
    description: description ?? this.description,
    categorie: categorie ?? this.categorie,
    langue: langue ?? this.langue,
    plume: plume ?? this.plume,
    fond: fond ?? this.fond,
  );

  Map<String, dynamic> get aGarder => {
    'titre': titre,
    'genre': genre,
    'sousTitre': sousTitre,
    'description': description,
    'categorie': categorie,
    'langue': langue,
    'plume': plume,
    'fond': fond?.aGarder,
  };

  String get titreDit => titre.isEmpty ? 'Sans titre' : titre;

  /// « (copie) » aide à s'y retrouver dans la liste. Il n'a rien à faire sur une couverture.
  String get _titreCouverture => titreDit.replaceAll(RegExp(r'( \(copie\))+$'), '');

  /// La couverture. Une œuvre qui avait la sienne la garde tant qu'on ne change ni le titre ni la photo.
  DessinCouverture dessin([String? titreOrigine, DessinCouverture? origine]) {
    final t = _titreCouverture;
    if (fond case final f?) return f.dessin(t);
    if (origine == null) return const Fond.ton(Ton.tilleul).dessin(t);
    if (t == titreOrigine) return origine;
    return composerCouverture(
      t,
      photo: Cadre(origine.photo!, x: origine.x, y: origine.y),
    );
  }
}

/// Un texte tapé, sans espaces en trop.
String propre(String t) => t.replaceAll(RegExp('[ \t]+'), ' ').trim();
