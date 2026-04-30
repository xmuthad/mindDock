import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/blocs/statistics/statistics_event.dart';
import 'package:mind_dock/blocs/statistics/statistics_state.dart';
import 'package:mind_dock/models/collection_stats.dart';

void main() {
  group('StatisticsState', () {
    test('initial factory should create empty stats', () {
      final state = StatisticsState.initial();

      expect(state.status, StatisticsStatus.initial);
      expect(state.stats.totalCollections, 0);
      expect(state.stats.totalFavorites, 0);
      expect(state.stats.bySourceType, isEmpty);
      expect(state.stats.byContentType, isEmpty);
      expect(state.errorMessage, isNull);
    });

    test('copyWith should create new state with updated fields', () {
      final original = StatisticsState.initial();
      final stats = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {'web': 100},
        byContentType: {'text': 100},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );

      final copied = original.copyWith(
        status: StatisticsStatus.success,
        stats: stats,
        errorMessage: 'error',
      );

      expect(copied.status, StatisticsStatus.success);
      expect(copied.stats.totalCollections, 100);
      expect(copied.errorMessage, 'error');
      expect(original.status, StatisticsStatus.initial);
    });

    test('props should contain all fields', () {
      final state = StatisticsState(
        status: StatisticsStatus.success,
        stats: CollectionStats(
          totalCollections: 100,
          totalFavorites: 25,
          bySourceType: {},
          byContentType: {},
          thisWeek: 10,
          thisMonth: 30,
          today: 3,
        ),
        errorMessage: 'error',
      );

      expect(state.props.length, 3);
    });

    test('equality should work correctly', () {
      final stats1 = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );
      final stats2 = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );

      final state1 = StatisticsState(
        status: StatisticsStatus.success,
        stats: stats1,
      );
      final state2 = StatisticsState(
        status: StatisticsStatus.success,
        stats: stats2,
      );
      final state3 = StatisticsState(
        status: StatisticsStatus.failure,
        stats: stats1,
      );

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });
  });

  group('StatisticsEvent', () {
    test('LoadStatistics should have empty props', () {
      final event = LoadStatistics();
      final event2 = LoadStatistics();

      expect(event.props, isEmpty);
      expect(event, equals(event2));
    });
  });

  group('CollectionStats', () {
    test('empty factory should create zero stats', () {
      final stats = CollectionStats.empty();

      expect(stats.totalCollections, 0);
      expect(stats.totalFavorites, 0);
      expect(stats.bySourceType, isEmpty);
      expect(stats.byContentType, isEmpty);
      expect(stats.thisWeek, 0);
      expect(stats.thisMonth, 0);
      expect(stats.today, 0);
    });

    test('should create with all fields', () {
      final stats = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {'web': 60, 'bilibili': 40},
        byContentType: {'text': 80, 'screenshot': 20},
        thisWeek: 15,
        thisMonth: 40,
        today: 5,
      );

      expect(stats.totalCollections, 100);
      expect(stats.totalFavorites, 25);
      expect(stats.bySourceType.length, 2);
      expect(stats.byContentType.length, 2);
      expect(stats.thisWeek, 15);
      expect(stats.thisMonth, 40);
      expect(stats.today, 5);
    });

    test('equality should work', () {
      final stats1 = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );
      final stats2 = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );

      expect(stats1, equals(stats2));
    });

    test('inequality should work', () {
      final stats1 = CollectionStats(
        totalCollections: 100,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );
      final stats2 = CollectionStats(
        totalCollections: 200,
        totalFavorites: 25,
        bySourceType: {},
        byContentType: {},
        thisWeek: 10,
        thisMonth: 30,
        today: 3,
      );

      expect(stats1, isNot(equals(stats2)));
    });
  });

  group('StatisticsStatus', () {
    test('should have correct values', () {
      expect(StatisticsStatus.values.length, 4);
      expect(StatisticsStatus.initial.name, 'initial');
      expect(StatisticsStatus.loading.name, 'loading');
      expect(StatisticsStatus.success.name, 'success');
      expect(StatisticsStatus.failure.name, 'failure');
    });
  });
}
