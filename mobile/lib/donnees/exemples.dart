import '../noyau/style/couleurs.dart';
import '../noyau/style/couverture.dart';

/// Des livres d'exemple, inventés pour la maquette. Ils laisseront la place à ceux du serveur.
class Livre {
  const Livre(this.titre, this.auteur, this.dessin);

  final String titre, auteur;
  final DessinCouverture dessin;
}

const livres = <String, Livre>{
  'mer': Livre('Ce que garde la mer', 'Nadia Kasongo', DessinCouverture(['Ce que', 'garde', 'la mer'], 26, 'couv-mer', y: 100)),
  'banc': Livre(
    'Le dernier banc',
    'Samuel Ilunga',
    DessinCouverture(['Le dernier', 'banc'], 21.5, 'foi-bancs-rouges', x: 30, y: 60, fond: Teintes.lilas, haut: .36),
  ),
  'moissons': Livre('Moissons', 'Ruth Mbuyi', DessinCouverture(['Moissons'], 22.5, 'foi-champ-dore', x: 14, voile: .18, clair: true)),
  'figuier': Livre(
    'Sous le figuier',
    'Esther Lukusa',
    DessinCouverture(['Sous le', 'figuier'], 26, 'foi-fleurs-claires', y: 100, fond: Teintes.lilas, imprimee: true),
  ),
  'pere': Livre(
    'Lettres à mon père',
    'Joël Tshibangu',
    DessinCouverture(['Lettres', 'à mon', 'père'], 25, 'couv-capuche', x: 20, y: 100, fond: Teintes.tilleul, imprimee: true, hauteurPhoto: .68),
  ),
  'aube': Livre('Avant l’aube', 'Naomi Kalala', DessinCouverture(['Avant', 'l’aube'], 28, 'hero-crepuscule', x: 22, voile: .30, clair: true)),
  'matins': Livre('Treize matins', 'Ruth Mbuyi', DessinCouverture(['Treize', 'matins'], 27, 'tasse-fenetre', y: 60, fond: Teintes.or, haut: .42)),
  'veilleuse': Livre('La veilleuse', 'Grâce Nsimba', DessinCouverture(['La', 'veilleuse'], 22.5, 'foi-bougie-nuit', y: 60, voile: .30, clair: true)),
  'large': Livre('Vers le large', 'David Mukendi', DessinCouverture(['Vers', 'le large'], 25, 'foi-soleil-mer', y: 60, voile: .30, clair: true)),
  'jardin': Livre('Au bord du silence', 'Élie Kabongo', DessinCouverture(['Au bord', 'du silence'], 20.5, 'foi-croix-lac', voile: .30, clair: true)),
};

const recommandes = ['jardin', 'veilleuse', 'banc', 'large'];
const nouveautes = ['mer', 'moissons', 'pere', 'figuier'];
const populaires = ['aube', 'mer', 'matins', 'figuier'];

/// Les auteurs montrés sur l'accueil. Leur nom et leur portrait sont dans textes.dart.
const auteurs = ['nadia', 'ruth', 'samuel', 'esther', 'joel', 'elie'];

const penseeDuJour = (lignes: ['Ta parole', 'est une lampe', 'à mes pieds'], source: 'Psaume 119.105');
