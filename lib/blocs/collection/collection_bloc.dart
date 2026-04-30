import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/collection_repository.dart';
import 'collection_event.dart';
import 'collection_state.dart';

class CollectionBloc extends Bloc<CollectionEvent, CollectionState> {
  final CollectionRepository repository;

  CollectionBloc({required this.repository}) : super(const CollectionState()) {
    on<LoadCollections>(_onLoadCollections);
    on<LoadFavorites>(_onLoadFavorites);
    on<LoadBySourceType>(_onLoadBySourceType);
    on<AddCollection>(_onAddCollection);
    on<UpdateCollection>(_onUpdateCollection);
    on<DeleteCollection>(_onDeleteCollection);
    on<ToggleFavorite>(_onToggleFavorite);
    on<SearchCollections>(_onSearchCollections);
    on<ClearSearch>(_onClearSearch);
    on<ChangeSortType>(_onChangeSortType);
    on<LoadTags>(_onLoadTags);
    on<CreateTag>(_onCreateTag);
    on<DeleteTag>(_onDeleteTag);
    on<LoadCollectionsByTag>(_onLoadCollectionsByTag);
    on<AddTagToCollection>(_onAddTagToCollection);
    on<RemoveTagFromCollection>(_onRemoveTagFromCollection);
    on<LoadTagsForCollection>(_onLoadTagsForCollection);
  }

  Future<void> _onLoadCollections(
    LoadCollections event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(status: CollectionStatus.loading));
    try {
      final collections = await repository.getAllCollections(sortType: state.sortType);
      final tags = await repository.getAllTags();
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        filterType: FilterType.none,
        tags: tags,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(status: CollectionStatus.loading));
    try {
      final collections = await repository.getFavoriteCollections();
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        filterType: FilterType.none,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadBySourceType(
    LoadBySourceType event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(status: CollectionStatus.loading));
    try {
      final collections = await repository.getCollectionsBySourceType(event.sourceType);
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        filterType: FilterType.sourceType,
        sourceType: event.sourceType,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onAddCollection(
    AddCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.addCollection(event.collection);
      add(LoadCollections());
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateCollection(
    UpdateCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.updateCollection(event.collection);
      add(LoadCollections());
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteCollection(
    DeleteCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.deleteCollection(event.id);
      emit(state.copyWith(collectionTags: []));
      add(LoadCollections());
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.toggleFavorite(event.id, event.isFavorite);
      switch (state.filterType) {
        case FilterType.none:
          add(LoadCollections());
          break;
        case FilterType.sourceType:
          if (state.sourceType != null) {
            add(LoadBySourceType(state.sourceType!));
          }
          break;
        case FilterType.tag:
          if (state.tagId != null) {
            add(LoadCollectionsByTag(state.tagId!));
          }
          break;
      }
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSearchCollections(
    SearchCollections event,
    Emitter<CollectionState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(state.copyWith(clearSearch: true, isSearching: false));
      return;
    }

    emit(state.copyWith(isSearching: true, searchQuery: event.query));
    try {
      final collections = await repository.searchCollections(event.query, sortType: state.sortType);
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        isSearching: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
        isSearching: false,
      ));
    }
  }

  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(clearSearch: true, isSearching: false));
    add(LoadCollections());
  }

  Future<void> _onChangeSortType(
    ChangeSortType event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(sortType: event.sortType));
    add(LoadCollections());
  }

  Future<void> _onLoadTags(
    LoadTags event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final tags = await repository.getAllTags();
      emit(state.copyWith(tags: tags));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCreateTag(
    CreateTag event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.createTag(event.tag);
      add(LoadTags());
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteTag(
    DeleteTag event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.deleteTag(event.id);
      add(LoadTags());
      add(LoadCollections());
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadCollectionsByTag(
    LoadCollectionsByTag event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(status: CollectionStatus.loading));
    try {
      final collections = await repository.getCollectionsByTag(event.tagId);
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        filterType: FilterType.tag,
        tagId: event.tagId,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onAddTagToCollection(
    AddTagToCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.addTagToCollection(event.collectionId, event.tagId);
      add(LoadTagsForCollection(event.collectionId));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRemoveTagFromCollection(
    RemoveTagFromCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await repository.removeTagFromCollection(event.collectionId, event.tagId);
      add(LoadTagsForCollection(event.collectionId));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadTagsForCollection(
    LoadTagsForCollection event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final tags = await repository.getTagsForCollection(event.collectionId);
      emit(state.copyWith(collectionTags: tags));
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
