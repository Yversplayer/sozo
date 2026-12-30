import 'dart:math';

/// Les règles du site, dites avec ses mots (docs/ENTREE.md, partie 9). Une réponse vide veut dire : c'est bon.
String? erreurNom(String n) => n.trim().length < 2
    ? 'Deux lettres au moins'
    : n.trim().length > 60
    ? '60 signes au plus'
    : null;

String? erreurEmail(String e) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(e.trim()) ? null : 'Cette adresse ne semble pas valide';

String? erreurMotDePasse(String m) => m.isEmpty
    ? 'Choisissez un mot de passe'
    : m.length < 8
    ? '8 signes au moins'
    : null;

String? erreurSecond(String m, String n) => n.isEmpty
    ? 'Écrivez-le une seconde fois'
    : m == n
    ? null
    : 'Les deux ne sont pas pareils';

/// La ligne qui se remplit pendant qu'on écrit, de 0 à 1.
double force(String v) {
  if (v.isEmpty) return 0;
  final n = [
    v.length >= 8,
    v.length >= 12,
    v.length >= 18,
    v.length >= 18,
    RegExp('[A-Z]').hasMatch(v) && RegExp('[a-z]').hasMatch(v),
    RegExp(r'\d').hasMatch(v),
    RegExp(r'[^\w\s]').hasMatch(v),
  ].where((x) => x).length;
  return (n * .2).clamp(.08, 1);
}

/// Des mots simples, sans accent. Avant de relier l'application au serveur, la liste doit passer à 2 000 mots au moins.
const _mots =
    'lampe olive sable rive aube pluie pain sel vent nuit plume encre page filet arbre mer lune miel laine coton terre lac ruche figue datte corde voile port toit seuil riz bois fleur porte puits jour orge lin cire ligne livre barge canne perle ombre '
    'abri acacia agneau aigle ancre anis argile atelier avoine bague balcon bambou banane banc barque bassin baume berge bijou bol bonnet bougie bourgeon branche brise brume cabane cacao cadran cahier caillou calme canal carnet carotte carte cascade ceinture cerise chaise champ chant chapeau charrue chemin cigale citron cloche colline colombe conte coquille corail corbeille couleur cour crayon cruche cuivre '
    'dentelle dessin digue dune eau ecaille ecorce etang etoile famille farine fenetre ferme feu feuille ficelle flamme fleuve fontaine foret four fraise fruit galet gamme gerbe givre glace gorge goutte graine grange grenier grotte herbe heron horizon horloge huile image jardin jarre jasmin jupe lagune lanterne laurier lavande lettre lilas maison mangue manteau marche marbre marin matin menthe mesure meule montagne moulin mousse muguet musique '
    'nappe natte navire neige nid noix nuage oasis ocre oiseau orange oreiller osier outil palmier panier papaye papier parfum patio paume pierre pin pirogue plage plaine planche plateau pollen pomme pont potier poutre prairie prune quai racine rame rayon recolte refuge riviere robe roche rosee roseau route ruban ruisseau safran saison sapin savane savon semence sentier silence soie soleil source sucre tabouret tambour tapis tasse tilleul tissu toile tomate torrent tresor trefle tuile vague vallee vanille verger verre village vitre';

final motsSimples = _mots.split(' ').toSet().toList(growable: false);

String proposerMotDePasse([Random? r]) {
  final hasard = r ?? Random.secure(), l = <String>{};
  while (l.length < 4) {
    l.add(motsSimples[hasard.nextInt(motsSimples.length)]);
  }
  return l.join('-');
}
