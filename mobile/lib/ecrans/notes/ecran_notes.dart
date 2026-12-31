import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../donnees/exemples.dart';
import '../../donnees/notes.dart';
import '../../donnees/oeuvres.dart';
import '../../donnees/textes.dart';
import '../../noyau/etat.dart';
import '../../noyau/style/affiche.dart' show TexteCourt;
import '../../noyau/style/couleurs.dart';
import '../../noyau/style/elements.dart';
import '../../noyau/style/icones.dart';
import '../../noyau/style/textes.dart';
import '../ecriture/ecran_ecriture.dart';
import '../inspiration/affiche.dart' show nomDe;
import '../inspiration/fil.dart';
import '../inspiration/petites.dart';
import '../inspiration/pile.dart';
import 'cartes.dart';
import 'ecrire.dart';

enum Partie {
  ecrits('Écrits', [Rayon.pourMoi, Rayon.brouillons, Rayon.publies, Rayon.livres]),
  lectures('Lectures', [Rayon.enCours, Rayon.enregistres, Rayon.favoris, Rayon.telecharges, Rayon.termines, Rayon.historique]),
  gardes('Gardés', [Rayon.tout, Rayon.textes, Rayon.aimes, Rayon.passages, Rayon.versets, Rayon.marquePages]);

  const Partie(this.nom, this.rayons);

  final String nom;
  final List<Rayon> rayons;
}

/// Une liste, et ce qu'elle dit quand elle est vide : une phrase, et l'onglet où aller.
enum Rayon {
  pourMoi('Pour moi', ['Ce qui n’est', 'que pour vous', 's’écrit ici.']),
  brouillons('Brouillons', ['Rien', 'en attente.']),
  publies('Publiés', ['Votre premier', 'texte public', 'viendra ici.']),
  livres('Livres', ['Un livre', 'commence', 'dans Plume.'], 2, 'Ouvrir Plume'),
  enCours('En cours', ['Votre premier', 'livre se', 'rangera ici.'], 0, 'Trouver un livre'),
  enregistres('Enregistrés', ['Gardez un livre', 'pour plus tard.'], 0, 'Trouver un livre'),
  favoris('Favoris', ['Pas encore', 'de livre', 'préféré.'], 0, 'Trouver un livre'),
  telecharges('Téléchargés', ['Aucun livre', 'sur ce', 'téléphone.'], 0, 'Trouver un livre'),
  termines('Terminés', ['Le premier', '« Fin »', 'sera ici.'], 0, 'Trouver un livre'),
  historique('Historique', ['Vos lectures', 'laisseront', 'leur trace.'], 0, 'Trouver un livre'),
  tout('Tout', ['Une phrase', 'vous arrête ?', 'Gardez-la.'], 1, 'Voir Inspiration'),
  textes('Textes', ['Un cœur', 'dans Inspiration,', 'et c’est ici.'], 1, 'Voir Inspiration'),
  aimes('Aimés', ['Rien d’aimé', 'pour l’instant.'], 1, 'Voir Inspiration'),
  passages('Passages', ['Aucun passage', 'gardé.']),
  versets('Versets', ['Aucun verset', 'gardé.']),
  marquePages('Marque-pages', ['Aucune page', 'marquée.']);

  const Rayon(this.nom, this.vide, [this.onglet, this.bouton]);

  final String nom;
  final List<String> vide;
  final int? onglet;
  final String? bouton;
}

/// Où l'on est dans Notes. Mon profil y envoie aussi : « 3 livres lus » ouvre la liste.
class OuNotes extends Notifier<({Partie partie, Map<Partie, Rayon> rayons})> {
  @override
  ({Partie partie, Map<Partie, Rayon> rayons}) build() => (partie: Partie.ecrits, rayons: {for (final p in Partie.values) p: p.rayons.first});

  void aller(Partie p, [Rayon? r]) => state = (partie: p, rayons: r == null ? state.rayons : {...state.rayons, p: r});
}

final ouNotesProvider = NotifierProvider<OuNotes, ({Partie partie, Map<Partie, Rayon> rayons})>(OuNotes.new);

/// Ce qu'il y a dans une liste : des textes à soi, des livres, des textes d'Inspiration, des passages.
List<Object> contenu(Rayon r, Etat e) {
  final n = e.notes;
  List<TexteCourt> choisis(String liste) => [
    for (final p in [pensee, temoin, ...publications])
      if (e.liste(liste).contains(p.id) && visible(p, e)) p,
  ];
  List<Lecture> favoris() => [for (final id in e.favoris.toList().reversed.where(livres.containsKey)) (livre: id, part: 0, ou: '', quand: '')];
  return switch (r) {
    Rayon.pourMoi => n.ecrits(EtatTexte.prive),
    Rayon.brouillons => n.ecrits(EtatTexte.brouillon),
    // Rien ne se publie avant que SŌZŌ soit en ligne, et rien ne se télécharge.
    Rayon.publies || Rayon.telecharges => const [],
    Rayon.livres => e.oeuvres.visibles,
    Rayon.enCours => n.enCours,
    Rayon.enregistres => [for (final id in n.enregistres) (livre: id, part: 0.0, ou: '', quand: '')],
    Rayon.favoris => favoris(),
    Rayon.termines => n.termines,
    Rayon.historique => n.historique,
    Rayon.tout => [...n.gardes(), ...choisis('gardes')],
    Rayon.textes => choisis('gardes'),
    Rayon.aimes => choisis('aimes'),
    Rayon.passages => n.gardes<Passage>(),
    Rayon.versets => n.gardes<Verset>(),
    Rayon.marquePages => n.gardes<MarquePage>(),
  };
}

/// Une liste montre des exemples, ou en a montré.
bool _aDesExemples(Rayon r) => !const {Rayon.publies, Rayon.livres, Rayon.favoris, Rayon.telecharges, Rayon.textes, Rayon.aimes, Rayon.brouillons}.contains(r);

const _craie = Teintes.papier, _pastille = Color(0xFF2D2622);

/// Notes : tout ce qui est à soi, en trois mots. Une liste à la fois.
class EcranNotes extends ConsumerWidget {
  const EcranNotes({super.key, required this.defile, required this.aller});

  final ScrollController defile;
  final void Function(int onglet) aller;

  void _montrer(WidgetRef ref, Partie p, [Rayon? r]) {
    ref.read(ouNotesProvider.notifier).aller(p, r);
    // Le haut reste où il est ; la liste repart de son début.
    if (defile.hasClients && defile.offset > hauteurTitre) defile.jumpTo(hauteurTitre);
  }

  static const hauteurTitre = 178.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sur = MediaQuery.viewPaddingOf(context),
        k = min(1.15, MediaQuery.sizeOf(context).width / 360),
        etat = ref.watch(etatProvider),
        ou = ref.watch(ouNotesProvider),
        partie = ou.partie,
        rayon = ou.rayons[partie]!,
        liste = contenu(rayon, etat);
    return ColoredBox(
      color: Teintes.encre,
      child: Padding(
        padding: EdgeInsets.only(top: max(36, sur.top)),
        child: CustomScrollView(
          controller: defile,
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _Titre(k)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _Haut(
                k: k,
                partie: partie,
                rayon: rayon,
                nombres: [for (final r in partie.rayons) contenu(r, etat).length],
                partir: (p) => _montrer(ref, p),
                choisir: (r) => _montrer(ref, partie, r),
                calme: sobre(context),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(marge, 8, marge, 122 + sur.bottom),
              sliver: SliverToBoxAdapter(
                child: _Arrive(
                  key: ValueKey(rayon),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (partie == Partie.ecrits && rayon != Rayon.livres)
                        _Ecrire(
                          quand: () async {
                            if (await ouvrirEcrire(context) == true) _montrer(ref, Partie.ecrits, Rayon.pourMoi);
                          },
                        ),
                      if (liste.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TitreGeant(rayon.vide, taille: 47 * k, couleur: Teintes.tilleul),
                              ),
                              if (rayon.bouton case final b?) ...[const SizedBox(height: 22), GrandBouton(b, hauteur: 56, quand: () => aller(rayon.onglet!))],
                            ],
                          ),
                        )
                      else
                        _Liste(rayon, liste),
                      if (etat.notes.exemples && _aDesExemples(rayon)) _Exemples(() => _retirerExemples(ref)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _retirerExemples(WidgetRef ref) {
    final etat = ref.read(etatProvider.notifier)..notes((n) => n.avec(exemples: false));
    dire('Les exemples sont retirés.', annuler: () => etat.notes((n) => n.avec(exemples: true)));
  }
}

/// (NOTES), étiré en hauteur, comme sur la maquette.
class _Titre extends StatelessWidget {
  const _Titre(this.k);

  final double k;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    header: true,
    label: '(Notes)',
    excludeSemantics: true,
    child: SizedBox(
      height: EcranNotes.hauteurTitre,
      child: OverflowBox(
        maxHeight: double.infinity,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Transform.scale(
            scaleY: 1.52,
            alignment: Alignment.topCenter,
            child: Text(
              '(NOTES)',
              softWrap: false,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: geant(98 * k, couleur: _craie).copyWith(letterSpacing: -.02 * 98 * k),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Les trois mots, et les listes du mot choisi. Ils restent en haut quand on descend.
class _Haut extends SliverPersistentHeaderDelegate {
  const _Haut({
    required this.k,
    required this.partie,
    required this.rayon,
    required this.nombres,
    required this.partir,
    required this.choisir,
    required this.calme,
  });

  final double k;
  final Partie partie;
  final Rayon rayon;
  final List<int> nombres;
  final ValueChanged<Partie> partir;
  final ValueChanged<Rayon> choisir;
  final bool calme;

  @override
  double get maxExtent => 8 + 48 + 8 + 44 + 12;
  @override
  double get minExtent => maxExtent;

  @override
  bool shouldRebuild(_Haut o) => o.partie != partie || o.rayon != rayon || o.k != k || o.calme != calme || '${o.nombres}' != '$nombres';

  @override
  Widget build(BuildContext context, double cache, bool dessus) => ColoredBox(
    color: Teintes.encre,
    child: Column(
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: marge),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final p in Partie.values)
                  Appui(
                    nom: p.nom,
                    choisi: p == partie,
                    quand: () => partir(p),
                    child: SizedBox(
                      height: 48,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            p.nom.toUpperCase(),
                            textScaler: TextScaler.noScaling,
                            style: geant(31 * k, couleur: p == partie ? _craie : const Color(0xFF93887C)),
                          ),
                          const SizedBox(height: 5),
                          AnimatedContainer(
                            duration: Duration(milliseconds: calme ? 0 : 280),
                            curve: Courbes.douce,
                            height: 5,
                            width: p == partie ? largeurGeant(p.nom) * .31 * k : 0,
                            decoration: BoxDecoration(color: Teintes.orchidee, borderRadius: BorderRadius.circular(3)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: _Rayons(key: ValueKey(partie), rayons: partie.rayons, nombres: nombres, choisi: rayon, choisir: choisir),
        ),
      ],
    ),
  );
}

class _Rayons extends StatefulWidget {
  const _Rayons({super.key, required this.rayons, required this.nombres, required this.choisi, required this.choisir});

  final List<Rayon> rayons;
  final List<int> nombres;
  final Rayon choisi;
  final ValueChanged<Rayon> choisir;

  @override
  State<_Rayons> createState() => _RayonsState();
}

class _RayonsState extends State<_Rayons> {
  final _cles = <Rayon, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _amener(Duration.zero);
  }

  @override
  void didUpdateWidget(_Rayons o) {
    super.didUpdateWidget(o);
    if (o.choisi != widget.choisi) _amener(Duration(milliseconds: sobre(context) ? 0 : 260));
  }

  /// La liste choisie se voit en entier, même si on l'a ouverte depuis Mon profil.
  void _amener(Duration d) => WidgetsBinding.instance.addPostFrameCallback((_) {
    final c = _cles[widget.choisi]?.currentContext;
    if (!mounted || c == null) return;
    final o = c.findRenderObject()!, defile = Scrollable.of(c).position;
    defile.ensureVisible(o, alignment: .5, duration: d, curve: Courbes.douce);
  });

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: marge),
      child: Row(
        children: [
          for (final (i, r) in widget.rayons.indexed)
            Padding(
              key: _cles.putIfAbsent(r, GlobalKey.new),
              padding: EdgeInsets.only(left: i == 0 ? 0 : 7),
              child: _un(r, widget.nombres[i]),
            ),
        ],
      ),
    ),
  );

  Widget _un(Rayon r, int n) {
    final ici = r == widget.choisi, couleur = ici ? Teintes.encre : _craie;
    return Appui(
      nom: '${r.nom}, $n',
      choisi: ici,
      quand: () => widget.choisir(r),
      child: AnimatedContainer(
        duration: Duration(milliseconds: sobre(context) ? 0 : 200),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: ici ? _craie : Teintes.encre,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ici ? _craie : _craie.withValues(alpha: .42), width: contour),
        ),
        child: Row(
          children: [
            Text(r.nom, style: archivo(14, poids: 650, couleur: couleur, hauteur: 1.2)),
            const SizedBox(width: 7),
            Text('$n', style: archivo(14, poids: 850, couleur: couleur, hauteur: 1.2)),
          ],
        ),
      ),
    );
  }
}

/// Une liste qui change arrive en montant un peu.
class _Arrive extends StatelessWidget {
  const _Arrive({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => sobre(context)
      ? child
      : TweenAnimationBuilder(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 240),
          curve: Courbes.douce,
          child: child,
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
          ),
        );
}

class _Ecrire extends StatelessWidget {
  const _Ecrire({required this.quand});

  final VoidCallback quand;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Appui(
      nom: 'Écrire',
      quand: quand,
      enfonce: .98,
      child: Container(
        height: 64,
        padding: const EdgeInsets.fromLTRB(16, 0, 17, 0),
        decoration: BoxDecoration(color: Teintes.violet, borderRadius: BorderRadius.circular(20)),
        child: const Row(
          children: [
            Expanded(child: TitreGeant(['Écrire'], taille: 37, couleur: Teintes.blanc, entete: false)),
            Icone('fleche', taille: 32, trait: 2.3, couleur: Teintes.blanc),
          ],
        ),
      ),
    ),
  );
}

class _Exemples extends StatelessWidget {
  const _Exemples(this.retirer);

  final VoidCallback retirer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Des exemples, pour l’essai.', style: archivo(13, couleur: Teintes.grisBarre, hauteur: 1.35)),
        Lien('Les retirer', nom: 'Retirer les exemples', retrait: 0, alignement: Alignment.centerLeft, couleur: _craie, quand: retirer),
      ],
    ),
  );
}

/// La même chose ne se montre pas partout pareil : une carte, une couverture, une affiche.
class _Liste extends ConsumerWidget {
  const _Liste(this.rayon, this.l);

  final Rayon rayon;
  final List<Object> l;

  Widget _colonne(List<Widget> enfants, {double entre = 9}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, e) in enfants.indexed) ...[if (i > 0) SizedBox(height: entre), e],
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final large = MediaQuery.sizeOf(context).width - 2 * marge;
    switch (rayon) {
      case Rayon.pourMoi || Rayon.brouillons:
        return _colonne([
          for (final (i, t) in l.cast<TexteAMoi>().indexed)
            CarteTexte(
              t,
              key: ValueKey(t.id),
              rang: l.length - 1 - i,
              ouvrir: () => ouvrirEcrire(context, texte: t),
            ),
        ]);
      case Rayon.publies || Rayon.telecharges:
        return const SizedBox.shrink();
      case Rayon.livres:
        return _colonne([
          for (final o in l.cast<Oeuvre>())
            CarteBlanche(
              nom: '${o.titre}, ${o.genre}, ${motsDe(o.mots)}, ${o.statut.nom}',
              quand: () => ouvrirEcriture(context, o.id),
              dessin: o.dessin,
              titre: o.titre,
              note: '${o.genre} · ${motsDe(o.mots)}',
              bas: PastilleStatut(o.statut),
            ),
        ]);
      case Rayon.enCours:
        return _colonne([for (final (i, x) in l.cast<Lecture>().indexed) i == 0 ? PremiereLecture(x) : LectureSuivante(x)]);
      case Rayon.enregistres || Rayon.favoris || Rayon.termines || Rayon.historique:
        final lectures = l.cast<Lecture>(), enCours = {for (final x in ref.watch(etatProvider).notes.enCours) x.livre: x.part};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rayon == Rayon.enregistres) const _Tri(),
            GrilleLivres(lectures, largeur: large, enCours: rayon == Rayon.termines ? const {} : enCours, d: rayon),
          ],
        );
      case Rayon.textes || Rayon.aimes:
        return _affiches(context, l.cast<TexteCourt>(), large);
      case Rayon.tout || Rayon.passages || Rayon.versets || Rayon.marquePages:
        final ids = [for (final p in l.whereType<TexteCourt>()) p.id];
        return _colonne([
          for (final (i, x) in l.indexed)
            if (x is Garde)
              CarteGardee(x, key: ValueKey(x.id), numero: i + 1)
            else if (x is TexteCourt)
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [TeteGardee(nomDe(x), i + 1), _affiche(context, x, ids, large, large * .72)]),
        ], entre: 24);
    }
  }

  Widget _affiche(BuildContext context, TexteCourt p, List<String> ids, double l, double h) => Appui(
    nom: '${p.genre}. ${p.corps}',
    enfonce: .98,
    quand: () => ouvrirSuite(context, ids, p.id),
    child: PetiteAffiche(p, largeur: l, hauteur: h),
  );

  Widget _affiches(BuildContext context, List<TexteCourt> l, double large) {
    final ids = [for (final p in l) p.id];
    if (l.length == 1) {
      return Align(alignment: Alignment.centerLeft, child: _affiche(context, l.first, ids, large, large * 1.22));
    }
    final un = (large - 8) / 2;
    return Wrap(spacing: 8, runSpacing: 8, children: [for (final p in l) _affiche(context, p, ids, un, un * 1.325)]);
  }
}

class _Tri extends ConsumerWidget {
  const _Tri();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tri = ref.watch(etatProvider.select((e) => e.notes.tri));
    return Align(
      alignment: Alignment.centerRight,
      child: Transform.translate(
        offset: const Offset(0, -8),
        child: Appui(
          nom: 'Rangement : ${tri.nom}',
          quand: () => ref.read(etatProvider.notifier).notes((n) => n.avec(tri: tri.suivant)),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tri.nom, style: archivo(14, poids: 650, couleur: _craie, hauteur: 1.2)),
                const SizedBox(width: 6),
                const RotatedBox(quarterTurns: 1, child: Icone('chevron', taille: 15, trait: 2.4, couleur: _craie)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Le nom de ce qu'on a gardé, et son numéro.
class TeteGardee extends StatelessWidget {
  const TeteGardee(this.titre, this.numero, {super.key});

  final String titre;
  final int numero;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Expanded(
          child: Text(titre, style: archivo(17, poids: 700, couleur: _craie, hauteur: 1.25)),
        ),
        const SizedBox(width: 12),
        ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(color: _pastille, borderRadius: BorderRadius.circular(7)),
            child: Text(
              '$numero'.padLeft(3, '0'),
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
              style: etiquette(couleur: _craie),
            ),
          ),
        ),
      ],
    ),
  );
}
