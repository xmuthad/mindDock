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
  }

  Future<void> _onLoadCollections(
    LoadCollections event,
    Emitter<CollectionState> emit,
  ) async {
    emit(state.copyWith(status: CollectionStatus.loading));
    try {
      final collections = await repository.getAllCollections();
      emit(state.copyWith(
        status: CollectionStatus.success,
        collections: collections,
        clearFilter: true,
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
        filterType: event.sourceType,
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
      if (state.filterType == null) {
        add(LoadCollections());
      } else {
        add(LoadBySourceType(state.filterType!));
      }
    } catch (e) {
      emit(state.copyWith(
        status: CollectionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
