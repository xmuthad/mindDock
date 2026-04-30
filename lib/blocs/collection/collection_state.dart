import 'package:equatable/equatable.dart';
import '../../models/collection.dart';
import '../../models/sort_type.dart';
import '../../models/tag.dart';

enum CollectionStatus { initial, loading, success, failure }

enum FilterType { none, sourceType, tag }

class CollectionState extends Equatable {
  final CollectionStatus status;
  final List<Collection> collections;
  final String? errorMessage;
  final FilterType filterType;
  final SourceType? sourceType;
  final int? tagId;
  final String? searchQuery;
  final bool isSearching;
  final SortType sortType;
  final List<Tag> tags;
  final List<Tag> collectionTags;

  const CollectionState({
    this.status = CollectionStatus.initial,
    this.collections = const [],
    this.errorMessage,
    this.filterType = FilterType.none,
    this.sourceType,
    this.tagId,
    this.searchQuery,
    this.isSearching = false,
    this.sortType = SortType.dateDesc,
    this.tags = const [],
    this.collectionTags = const [],
  });

  CollectionState copyWith({
    CollectionStatus? status,
    List<Collection>? collections,
    String? errorMessage,
    FilterType? filterType,
    SourceType? sourceType,
    bool clearSourceType = false,
    int? tagId,
    bool clearTagId = false,
    String? searchQuery,
    bool clearSearch = false,
    bool? isSearching,
    SortType? sortType,
    List<Tag>? tags,
    List<Tag>? collectionTags,
  }) {
    return CollectionState(
      status: status ?? this.status,
      collections: collections ?? this.collections,
      errorMessage: errorMessage ?? this.errorMessage,
      filterType: filterType ?? this.filterType,
      sourceType: clearSourceType ? null : (sourceType ?? this.sourceType),
      tagId: clearTagId ? null : (tagId ?? this.tagId),
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      isSearching: isSearching ?? this.isSearching,
      sortType: sortType ?? this.sortType,
      tags: tags ?? this.tags,
      collectionTags: collectionTags ?? this.collectionTags,
    );
  }

  @override
  List<Object?> get props => [status, collections, errorMessage, filterType, sourceType, tagId, searchQuery, isSearching, sortType, tags, collectionTags];
}
