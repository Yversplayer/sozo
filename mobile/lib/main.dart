import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application.dart';
import 'noyau/etat.dart';
import 'noyau/memoire.dart';
import 'noyau/style/couverture.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final police in ['Archivo', 'Literata']) {
      yield LicenseEntryWithLineBreaks([police], await rootBundle.loadString('assets/polices/$police-OFL.txt'));
    }
  });
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  const memoire = Memoire();
  final depart = Etat.lu(await memoire.lire());
  dossierCouvertures = await memoire.dossierCouvertures();
  runApp(ProviderScope(overrides: [departProvider.overrideWithValue(depart), memoireProvider.overrideWithValue(memoire)], child: const ApplicationSozo()));
}
