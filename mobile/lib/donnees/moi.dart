/// Ce que la personne dit d'elle, et ses réglages. Ses sujets et les personnes suivies sont dans les listes d'Etat.
class Moi {
  const Moi({this.bio = '', this.photo, this.prive = false, this.calme = false, this.page = PageLecture.papier, this.taille = TailleLecture.normale});

  factory Moi.lu(Object? o) {
    if (o is! Map<String, dynamic>) return const Moi();
    return Moi(
      bio: o['bio'] is String ? o['bio'] as String : '',
      photo: o['photo'] is String ? o['photo'] as String : null,
      prive: o['prive'] == true,
      calme: o['calme'] == true,
      page: PageLecture.values.asNameMap()[o['page']] ?? PageLecture.papier,
      taille: TailleLecture.values.asNameMap()[o['taille']] ?? TailleLecture.normale,
    );
  }

  /// Quelques mots, 140 signes au plus.
  final String bio;

  /// Le nom de sa photo, dans le dossier de l'application.
  final String? photo;
  final bool prive, calme;
  final PageLecture page;
  final TailleLecture taille;

  Moi avec({String? bio, String? Function()? photo, bool? prive, bool? calme, PageLecture? page, TailleLecture? taille}) => Moi(
    bio: bio ?? this.bio,
    photo: photo == null ? this.photo : photo(),
    prive: prive ?? this.prive,
    calme: calme ?? this.calme,
    page: page ?? this.page,
    taille: taille ?? this.taille,
  );

  Map<String, dynamic> get aGarder => {'bio': bio, 'photo': photo, 'prive': prive, 'calme': calme, 'page': page.name, 'taille': taille.name};
}

enum PageLecture {
  papier('Papier'),
  blanc('Blanc'),
  brun('Brun'),
  noir('Noir');

  const PageLecture(this.nom);

  final String nom;
}

enum TailleLecture {
  petite('Petite', 16.5),
  normale('Normale', 18.5),
  grande('Grande', 21.5);

  const TailleLecture(this.nom, this.points);

  final String nom;
  final double points;
}
