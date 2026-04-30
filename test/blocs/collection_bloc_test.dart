import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/blocs/collection/collection_bloc.dart';
import 'package:mind_dock/blocs/collection/collection_event.dart';
import 'package:mind_dock/blocs/collection/collection_state.dart';
import 'package:mind_dock/models/collection.dart';
import 'package:mind_dock/models/sort_type.dart';
import 'package:mind_dock/models/tag.dart';
import 'package:mind_dock/repositories/collection_repository.dart';
import 'package:mind_dock/services/database_service.dart';
import 'package:mocktail/mocktail.dart';

class MockCollectionRepository extends Mock implements CollectionRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(SortType.dateDesc);
    registerFallbackValue(SourceType.web);
  });

  group('CollectionBloc', () {
    late CollectionBloc collectionBloc;
    late MockCollectionRepository mockRepository;

    final testCollections = [
      Collection(
        id: 1,
        sourceType: SourceType.web,
        title: 'Test 1',
        content: 'Content 1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Collection(
        id: 2,
        sourceType: SourceType.bilibili,
        title: 'Test 2',
        content: 'Content 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final testTags = [
      const Tag(id: 1, name: 'Work', colorValue: 0xFFFF0000),
      const Tag(id: 2, name: 'Personal', colorValue: 0xFF00FF00),
    ];

    setUp(() {
      mockRepository = MockCollectionRepository();
      collectionBloc = CollectionBloc(repository: mockRepository);
    });

    tearDown(() {
      collectionBloc.close();
    });

    test('initial state should be CollectionState.initial()', () {
      expect(collectionBloc.state.status, CollectionStatus.initial);
      expect(collectionBloc.state.collections, isEmpty);
      expect(collectionBloc.state.tags, isEmpty);
    });

    blocTest<CollectionBloc, CollectionState>(
      'emits [loading, success] when LoadCollections is added',
      build: () {
        when(() => mockRepository.getAllCollections(sortType: any(named: 'sortType')))
            .thenAnswer((_) async => testCollections);
        when(() => mockRepository.getAllTags())
            .thenAnswer((_) async => testTags);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(LoadCollections()),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.success)
            .having((s) => s.collections.length, 'collections length', 2)
            .having((s) => s.tags.length, 'tags length', 2),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits [loading, failure] when LoadCollections throws',
      build: () {
        when(() => mockRepository.getAllCollections(sortType: any(named: 'sortType')))
            .thenThrow(Exception('Database error'));
        when(() => mockRepository.getAllTags())
            .thenAnswer((_) async => testTags);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(LoadCollections()),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', isNotNull),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits [loading, success] when LoadFavorites is added',
      build: () {
        when(() => mockRepository.getFavoriteCollections())
            .thenAnswer((_) async => [testCollections.first]);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(LoadFavorites()),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.success)
            .having((s) => s.collections.length, 'collections length', 1)
            .having((s) => s.filterType, 'filterType', FilterType.none),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits updated sortType when ChangeSortType is added',
      build: () {
        when(() => mockRepository.getAllCollections(sortType: any(named: 'sortType')))
            .thenAnswer((_) async => testCollections);
        when(() => mockRepository.getAllTags())
            .thenAnswer((_) async => testTags);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(const ChangeSortType(SortType.titleAsc)),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.sortType, 'sortType', SortType.titleAsc),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.success),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits [loading, success] when LoadBySourceType is added',
      build: () {
        when(() => mockRepository.getCollectionsBySourceType(any()))
            .thenAnswer((_) async => [testCollections.first]);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(const LoadBySourceType(SourceType.web)),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.success)
            .having((s) => s.filterType, 'filterType', FilterType.sourceType)
            .having((s) => s.sourceType, 'sourceType', SourceType.web),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits [loading, success] when LoadCollectionsByTag is added',
      build: () {
        when(() => mockRepository.getCollectionsByTag(any()))
            .thenAnswer((_) async => [testCollections.first]);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(const LoadCollectionsByTag(1)),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.loading),
        isA<CollectionState>()
            .having((s) => s.status, 'status', CollectionStatus.success)
            .having((s) => s.filterType, 'filterType', FilterType.tag)
            .having((s) => s.tagId, 'tagId', 1),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits tags when LoadTags is added',
      build: () {
        when(() => mockRepository.getAllTags())
            .thenAnswer((_) async => testTags);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(LoadTags()),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.tags.length, 'tags length', 2),
      ],
    );

    blocTest<CollectionBloc, CollectionState>(
      'emits updated collectionTags when LoadTagsForCollection is added',
      build: () {
        when(() => mockRepository.getTagsForCollection(any()))
            .thenAnswer((_) async => [testTags.first]);
        return collectionBloc;
      },
      act: (bloc) => bloc.add(const LoadTagsForCollection(1)),
      expect: () => [
        isA<CollectionState>()
            .having((s) => s.collectionTags.length, 'collectionTags length', 1)
            .having((s) => s.collectionTags.first.name, 'tag name', 'Work'),
      ],
    );
  });

  group('CollectionEvent', () {
    test('LoadCollections should have correct props', () {
      final event1 = LoadCollections();
      final event2 = LoadCollections();
      expect(event1.props, equals(event2.props));
    });

    test('LoadFavorites should have correct props', () {
      final event1 = LoadFavorites();
      final event2 = LoadFavorites();
      expect(event1.props, equals(event2.props));
    });

    test('ChangeSortType should have correct props', () {
      final event1 = ChangeSortType(SortType.dateDesc);
      final event2 = ChangeSortType(SortType.dateDesc);
      expect(event1.props, equals(event2.props));
      expect(event1.sortType, SortType.dateDesc);
    });

    test('ToggleFavorite should have correct props', () {
      final event1 = ToggleFavorite(id: 1, isFavorite: true);
      final event2 = ToggleFavorite(id: 1, isFavorite: true);
      expect(event1.props, equals(event2.props));
      expect(event1.id, 1);
      expect(event1.isFavorite, true);
    });

    test('CreateTag should have correct props', () {
      final tag = Tag(id: 1, name: 'Test', colorValue: 0xFFFF0000);
      final event1 = CreateTag(tag);
      final event2 = CreateTag(tag);
      expect(event1.props, equals(event2.props));
    });

    test('DeleteTag should have correct props', () {
      final event1 = DeleteTag(1);
      final event2 = DeleteTag(1);
      expect(event1.props, equals(event2.props));
      expect(event1.id, 1);
    });

    test('AddTagToCollection should have correct props', () {
      final event1 = AddTagToCollection(collectionId: 1, tagId: 2);
      final event2 = AddTagToCollection(collectionId: 1, tagId: 2);
      expect(event1.props, equals(event2.props));
    });
  });

  group('CollectionState', () {
    test('initial state should have correct default values', () {
      const state = CollectionState();

      expect(state.status, CollectionStatus.initial);
      expect(state.collections, isEmpty);
      expect(state.errorMessage, isNull);
      expect(state.filterType, FilterType.none);
      expect(state.sourceType, isNull);
      expect(state.tagId, isNull);
      expect(state.searchQuery, isNull);
      expect(state.isSearching, false);
      expect(state.sortType, SortType.dateDesc);
      expect(state.tags, isEmpty);
      expect(state.collectionTags, isEmpty);
    });

    test('copyWith should create new state with updated fields', () {
      const original = CollectionState();
      final copied = original.copyWith(
        status: CollectionStatus.success,
        collections: [],
        tags: [const Tag(id: 1, name: 'Test', colorValue: 0xFFFF0000)],
      );

      expect(copied.status, CollectionStatus.success);
      expect(copied.collections, isEmpty);
      expect(copied.tags.length, 1);
      expect(original.status, CollectionStatus.initial);
    });

    test('copyWith with clearSourceType should set sourceType to null', () {
      final original = CollectionState(
        sourceType: SourceType.web,
        filterType: FilterType.sourceType,
      );
      final copied = original.copyWith(clearSourceType: true);

      expect(copied.sourceType, isNull);
      expect(copied.filterType, FilterType.sourceType);
    });

    test('copyWith with clearTagId should set tagId to null', () {
      final original = CollectionState(
        tagId: 1,
        filterType: FilterType.tag,
      );
      final copied = original.copyWith(clearTagId: true);

      expect(copied.tagId, isNull);
      expect(copied.filterType, FilterType.tag);
    });

    test('props should contain all fields', () {
      final state = CollectionState(
        status: CollectionStatus.success,
        collections: [],
        errorMessage: 'error',
        filterType: FilterType.sourceType,
        sourceType: SourceType.web,
        tagId: 1,
        searchQuery: 'query',
        isSearching: true,
        sortType: SortType.titleAsc,
        tags: [],
        collectionTags: [],
      );

      expect(state.props.length, 11);
    });
  });
}
