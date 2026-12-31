import 'package:flutter_test/flutter_test.dart';
import 'package:sozo/donnees/textes.dart';
import 'package:sozo/ecrans/inspiration/affiche.dart';

import 'outils.dart';

/// Une affiche se calcule pendant qu'on lit la précédente : elle doit être prête très vite.
void main() {
  setUpAll(polices);
  test('chaque affiche se calcule vite', () {
    for (final m in const [Mesures(360, 820, bas: 47, dh: 4), Mesures(320, 568), Mesures(430, 932)]) {
      for (final p in [pensee, temoin, ...publications]) {
        final h = Stopwatch()..start();
        Plan.de(p, m);
        if (h.elapsedMilliseconds > 20) printOnFailure('${m.l} ${p.id} ${h.elapsedMilliseconds} ms');
        expect(h.elapsedMilliseconds, lessThan(400), reason: p.id);
      }
    }
  });
}
