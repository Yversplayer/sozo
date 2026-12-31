import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/exemples.dart';
import '../../donnees/notes.dart';
import '../../donnees/oeuvres.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart' show composer;
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/couverture.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../accueil/ecran_accueil.dart' show bientot;
import '../plume/carte.dart';
import 'ecran_notes.dart';
import 'ecrire.dart';

String pourcent(double part) => '${(part * 100).round()}\u00A0%';

/// Un texte court : on le touche pour le reprendre, la croix le retire, et « Annuler » le rend.
class CarteTexte extends ConsumerWidget {
  const CarteTexte(this.t, {super.key, required this.rang, required this.ouvrir, this.bord = false});

  final TexteAMoi t;
  final int rang;
  final VoidCallback ouvrir;

  /// Sur la crème, la carte a un contour ; sur le noir, elle n'en a pas besoin.
  final bool bord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prive = t.etat == EtatTexte.prive, livre = t.livre == null ? '' : ' · ${livres[t.livre]!.titre}';
    return Stack(
      children: [
        Appui(
          nom: '${t.texte.trim()}. ${prive ? 'Pour moi' : 'Brouillon'}$livre',
          quand: ouvrir,
          enfonce: .985,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 14),
            decoration: BoxDecoration(
              color: const [Teintes.tilleul, Teintes.blanc, Teintes.or, Teintes.blanc][rang % 4],
              borderRadius: BorderRadius.circular(22),
              border: bord ? Border.all(color: Teintes.encre, width: contour) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 30),
                  child: Text(
                    typo(t.texte.trim()),
                    maxLines: 7,
                    overflow: TextOverflow.ellipsis,
                    style: literata(19, poids: 550, couleur: Teintes.encre, hauteur: 1.28, espace: 0),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icone(prive ? 'cadenas' : 'crayon', taille: 15, trait: 2.1, couleur: Teintes.encre),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('${prive ? 'Pour moi' : 'Brouillon'}$livre', style: archivo(12.5, poids: 650, couleur: Teintes.encre, hauteur: 1.2)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Appui(
            nom: 'Retirer : ${t.texte.trim().split(' ').take(5).join(' ')}',
            quand: () {
              final etat = ref.read(etatProvider.notifier)..notes((n) => n.retirer(t.id));
              dire('Retiré.', annuler: () => etat.notes((n) => n.remettre(t.id, t)));
            },
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Center(child: Icone('croix', taille: 18, couleur: Teintes.encre)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Une couverture et deux lignes, sur du blanc.
class CarteBlanche extends StatelessWidget {
  const CarteBlanche({
    super.key,
    required this.nom,
    required this.quand,
    required this.dessin,
    required this.titre,
    required this.note,
    required this.bas,
    this.fin,
  });

  final String nom, titre, note;
  final VoidCallback quand;
  final DessinCouverture dessin;
  final Widget bas;
  final Widget? fin;

  @override
  Widget build(BuildContext context) => Appui(
    nom: nom,
    quand: quand,
    enfonce: .985,
    child: Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Couverture(dessin, largeur: 62),
          const SizedBox(width: 13),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 93),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titre, style: literata(19, couleur: Teintes.encre)),
                      const SizedBox(height: 4),
                      Text(note, style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.3)),
                    ],
                  ),
                  Padding(padding: const EdgeInsets.only(top: 8), child: bas),
                ],
              ),
            ),
          ),
          ?fin,
        ],
      ),
    ),
  );
}

class PastilleStatut extends StatelessWidget {
  const PastilleStatut(this.statut, {super.key});

  final Statut statut;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: statut.fond, borderRadius: BorderRadius.circular(12)),
    child: Text(statut.nom, style: archivo(11.5, poids: 700, couleur: statut == Statut.publiee ? const Color(0xFFFFFFFF) : Teintes.encre, hauteur: 1.3)),
  );
}

void _continuer() => bientot('Le lecteur');

/// Le livre qu'on lit en ce moment, en grand.
class PremiereLecture extends ConsumerWidget {
  const PremiereLecture(this.x, {super.key});

  final Lecture x;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final livre = livres[x.livre]!;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(24)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Appui(nom: 'Options de ${livre.titre}', quand: () => ouvrirLivre(context, x.livre, Rayon.enCours), child: Couverture(livre.dessin, largeur: 114)),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 171),
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Equilibre(livre.titre, literata(23, couleur: Teintes.encre, hauteur: 1.1)),
                      const SizedBox(height: 5),
                      Text(livre.auteur, style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.3)),
                      const SizedBox(height: 10),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          Text(pourcent(x.part), style: archivo(12.5, poids: 700, couleur: Teintes.encre)),
                          Text(x.ou, style: archivo(12.5, couleur: Teintes.gris)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Trait(x.part),
                      const SizedBox(height: 12),
                      GrandBouton('Continuer', hauteur: 44, taille: 18, quand: _continuer),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LectureSuivante extends StatelessWidget {
  const LectureSuivante(this.x, {super.key});

  final Lecture x;

  @override
  Widget build(BuildContext context) {
    final livre = livres[x.livre]!;
    return CarteBlanche(
      nom: '${livre.titre}, de ${livre.auteur}, ${pourcent(x.part)}',
      quand: () => ouvrirLivre(context, x.livre, Rayon.enCours),
      dessin: livre.dessin,
      titre: livre.titre,
      note: livre.auteur,
      bas: Row(
        children: [
          Expanded(child: Trait(x.part)),
          const SizedBox(width: 10),
          Text(pourcent(x.part), style: archivo(12.5, poids: 700, couleur: Teintes.encre, hauteur: 1.2)),
          const SizedBox(width: 8),
        ],
      ),
      fin: Padding(
        padding: const EdgeInsets.only(right: 3),
        child: Rond('fleche', nom: 'Continuer ${livre.titre}', trait: 2.2, fond: Teintes.lilas, quand: _continuer),
      ),
    );
  }
}

/// Trois couvertures par ligne. Le trait dit où l'on en est, et le mot dessous, quand on l'a ouvert.
class GrilleLivres extends StatelessWidget {
  const GrilleLivres(this.l, {super.key, required this.largeur, required this.enCours, required this.d});

  final List<Lecture> l;
  final double largeur;
  final Map<String, double> enCours;
  final Rayon d;

  @override
  Widget build(BuildContext context) {
    const entre = 12.0;
    final un = ((largeur - 2 * entre) / 3).floorToDouble();
    return Wrap(
      spacing: entre,
      runSpacing: entre,
      children: [
        for (final x in l)
          SizedBox(
            width: un,
            child: Appui(
              nom: '${livres[x.livre]!.titre}, de ${livres[x.livre]!.auteur}${enCours[x.livre] == null ? '' : ', ${pourcent(enCours[x.livre]!)}'}',
              quand: () => ouvrirLivre(context, x.livre, d),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Couverture(livres[x.livre]!.dessin, largeur: un),
                      if (enCours[x.livre] case final part?)
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Container(
                            decoration: BoxDecoration(color: Teintes.blanc, borderRadius: BorderRadius.circular(4)),
                            child: Trait(part),
                          ),
                        ),
                    ],
                  ),
                  if (x.quand.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(x.quand, style: archivo(13, couleur: Teintes.grisBarre, hauteur: 1.3)),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Ce qu'on peut faire d'un livre, depuis la liste où il est.
Future<void> ouvrirLivre(BuildContext context, String id, Rayon d) => ouvrirBas(
  context,
  tete: Row(
    children: [
      Couverture(livres[id]!.dessin, largeur: 64),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(livres[id]!.titre, style: literata(23, couleur: Teintes.encre)),
            ),
            const SizedBox(height: 5),
            Text(livres[id]!.auteur, style: archivo(13.5, couleur: Teintes.gris, hauteur: 1.3)),
          ],
        ),
      ),
    ],
  ),
  enfant: Consumer(
    builder: (context, ref, _) {
      final e = ref.watch(etatProvider), etat = ref.read(etatProvider.notifier), aime = e.favoris.contains(id);
      final lu = e.notes.enCours.any((x) => x.livre == id);
      void puis(VoidCallback f) {
        Navigator.of(context).pop();
        f();
      }

      final cle = switch (d) {
        Rayon.enCours => 'encours:$id',
        Rayon.enregistres => 'enregistres:$id',
        Rayon.termines => 'termines:$id',
        _ => null,
      };
      return Lignes([
        LigneAction('fleche', lu ? 'Continuer' : 'Lire', premiere: true, quand: () => puis(_continuer)),
        LigneAction('livre', 'La page du livre', quand: () => puis(() => bientot('La page du livre'))),
        LigneAction(
          'coeur',
          aime ? 'Retirer des favoris' : 'Mettre en favori',
          quand: () {
            puis(() {
              etat.favori(id);
              dire(aime ? 'Retiré des favoris.' : 'Dans vos favoris.', annuler: () => etat.favori(id));
            });
          },
        ),
        if (cle != null)
          LigneAction(
            'croix',
            d == Rayon.enCours ? 'Retirer d’En cours' : 'Retirer de ${d.nom}',
            note: d == Rayon.enCours ? 'Votre place reste gardée' : null,
            quand: () => puis(() {
              etat.notes((n) => n.retirer(cle));
              dire('Retiré.', annuler: () => etat.notes((n) => n.remettre(cle)));
            }),
          ),
      ]);
    },
  ),
);

/// Un passage, un verset ou une page marquée.
class CarteGardee extends ConsumerWidget {
  const CarteGardee(this.g, {super.key, required this.numero});

  final Garde g;
  final int numero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void retirer() {
      final etat = ref.read(etatProvider.notifier)..notes((n) => n.retirer(g.id));
      dire('Retiré.', annuler: () => etat.notes((n) => n.remettre(g.id)));
    }

    final large = MediaQuery.sizeOf(context).width - 2 * marge;
    final (titre, carte) = switch (g) {
      Passage(:final livre, :final texte, :final photo) => (
        livres[livre]!.titre,
        _passage(context, texte, photo, retirer, () => ouvrirEcrire(context, phrase: texte, livre: livre)),
      ),
      final Verset v => (
        v.source,
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          decoration: BoxDecoration(color: numero.isEven ? Teintes.tilleul : Teintes.lilas, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitreGeant(composer(v.texte, large - 32, 200, 37).$1, taille: composer(v.texte, large - 32, 200, 37).$2, couleur: Teintes.encre, entete: false),
              _Actes(Teintes.encre, retirer, faire: () => ouvrirEcrire(context, phrase: '« ${v.texte} » ${v.source}')),
            ],
          ),
        ),
      ),
      MarquePage(:final livre, :final page) => (
        livres[livre]!.titre,
        Container(
          padding: const EdgeInsets.fromLTRB(9, 9, 16, 2),
          decoration: BoxDecoration(color: const Color(0xFF2D2622), borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              Appui(
                nom: '${livres[livre]!.titre}, page $page',
                quand: _continuer,
                child: Row(
                  children: [
                    Couverture(livres[livre]!.dessin, largeur: 58),
                    const SizedBox(width: 14),
                    Expanded(child: TitreGeant(['Page $page'], taille: 31, couleur: Teintes.papier, entete: false)),
                  ],
                ),
              ),
              _Actes(Teintes.papier, retirer),
            ],
          ),
        ),
      ),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [TeteGardee(titre, numero), carte]);
  }

  Widget _passage(BuildContext context, String texte, Cadre? photo, VoidCallback retirer, VoidCallback faire) {
    final corps = Container(
      padding: photo == null ? const EdgeInsets.fromLTRB(16, 17, 16, 4) : const EdgeInsets.fromLTRB(17, 16, 17, 2),
      decoration: BoxDecoration(color: photo == null ? Teintes.violet : Teintes.encre, borderRadius: BorderRadius.circular(photo == null ? 20 : 14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(typo(texte), style: literata(photo == null ? 21 : 17.5, poids: 500, couleur: Teintes.blanc, hauteur: 1.3, espace: 0)),
          _Actes(Teintes.blanc, retirer, faire: faire),
        ],
      ),
    );
    if (photo == null) return corps;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(child: Photo.de(photo)),
          Padding(padding: const EdgeInsets.fromLTRB(9, 104, 9, 9), child: corps),
        ],
      ),
    );
  }
}

/// « En faire un texte », et « Retirer ».
class _Actes extends StatelessWidget {
  const _Actes(this.couleur, this.retirer, {this.faire});

  final Color couleur;
  final VoidCallback retirer;
  final VoidCallback? faire;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 12),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: couleur.withValues(alpha: .38))),
    ),
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Wrap(
        alignment: faire == null ? WrapAlignment.end : WrapAlignment.spaceBetween,
        children: [
          if (faire case final f?)
            Appui(
              nom: 'En faire un texte',
              quand: f,
              child: SizedBox(
                height: 46,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('En faire un texte', style: archivo(14, poids: 700, couleur: couleur, hauteur: 1.2)),
                    const SizedBox(width: 7),
                    Icone('fleche2', taille: 18, trait: 2.2, couleur: couleur),
                  ],
                ),
              ),
            ),
          Appui(
            nom: 'Retirer',
            quand: retirer,
            child: SizedBox(
              height: 46,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('Retirer', style: archivo(14, poids: 550, couleur: couleur, hauteur: 1.2))],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
