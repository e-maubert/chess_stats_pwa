import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/services/move_quality_view_preference_service.dart';
import 'package:chess_stats_pwa/viewmodels/move_quality_view_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Vue simple de la qualité des coups', () {
    test('gaffes à part, imprécisions et erreurs ensemble, le reste en bons coups', () {
      expect(
        {for (final quality in MoveQuality.values) quality: quality.group},
        {
          MoveQuality.theory: MoveQualityGroup.good,
          MoveQuality.genius: MoveQualityGroup.good,
          MoveQuality.great: MoveQualityGroup.good,
          MoveQuality.onlyMove: MoveQualityGroup.good,
          MoveQuality.perfect: MoveQualityGroup.good,
          MoveQuality.veryGood: MoveQualityGroup.good,
          MoveQuality.decent: MoveQualityGroup.good,
          MoveQuality.imprecise: MoveQualityGroup.bad,
          MoveQuality.mistake: MoveQualityGroup.bad,
          MoveQuality.miss: MoveQualityGroup.bad,
          MoveQuality.blunder: MoveQualityGroup.blunder,
        },
      );
    });

    test('comptes par groupe', () {
      const counts = MoveQualityCounts({
        MoveQuality.theory: 4,
        MoveQuality.perfect: 10,
        MoveQuality.decent: 3,
        MoveQuality.imprecise: 2,
        MoveQuality.miss: 1,
        MoveQuality.blunder: 2,
      });
      expect(counts.ofGroup(MoveQualityGroup.good), 17);
      expect(counts.ofGroup(MoveQualityGroup.bad), 3);
      expect(counts.ofGroup(MoveQualityGroup.blunder), 2);
      expect(MoveQualityCounts.empty.ofGroup(MoveQualityGroup.blunder), 0);
    });
  });

  group('MoveQualityViewViewModel', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('vue simple par défaut, choix mémorisé', () async {
      final first = MoveQualityViewViewModel();
      await Future<void>.delayed(Duration.zero);
      expect(first.view, MoveQualityView.simple);

      first.select(MoveQualityView.detailed);
      expect(first.view, MoveQualityView.detailed);
      await Future<void>.delayed(Duration.zero);

      final next = MoveQualityViewViewModel();
      expect(next.view, MoveQualityView.simple);
      await Future<void>.delayed(Duration.zero);
      expect(next.view, MoveQualityView.detailed);
      expect(await MoveQualityViewPreferenceService().load(), MoveQualityView.detailed);
    });

    test('un choix fait pendant la lecture l\'emporte', () async {
      SharedPreferences.setMockInitialValues({'move_quality_view': 'detailed'});
      final viewModel = MoveQualityViewViewModel()..select(MoveQualityView.simple);
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.view, MoveQualityView.simple);
    });
  });
}
