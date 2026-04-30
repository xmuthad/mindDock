import 'package:equatable/equatable.dart';
import '../../models/collection.dart';
import '../../models/sort_type.dart';
import '../../models/tag.dart';

abstract class CollectionEvent extends Equatable {
  const CollectionEvent();

  @override
  List<Object?> get props => [];
}

class LoadCollections extends CollectionEvent {}

class LoadFavorites extends CollectionEvent {}

class LoadBySourceType extends CollectionEvent {
  final SourceType sourceType;

  const LoadBySourceType(this.sourceType);

  @override
  List<Object?> get props => [sourceType];
}

class AddCollection extends CollectionEvent {
  final Collection collection;

  const AddCollection(this.collection);

  @override
  List<Object?> get props => [collection];
}

class UpdateCollection extends CollectionEvent {
  final Collection collection;

  const UpdateCollection(this.collection);

  @override
  List<Object?> get props => [collection];
}

class DeleteCollection extends CollectionEvent {
  final int id;

  const DeleteCollection(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleFavorite extends CollectionEvent {
  final int id;
  final bool isFavorite;

  const ToggleFavorite({required this.id, required this.isFavorite});

  @override
  List<Object?> get props => [id, isFavorite];
}

class SearchCollections extends CollectionEvent {
  final String query;

  const SearchCollections(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearch extends CollectionEvent {}

class ChangeSortType extends CollectionEvent {
  final SortType sortType;

  const ChangeSortType(this.sortType);

  @override
  List<Object?> get props => [sortType];
}

class LoadTags extends CollectionEvent {}

class CreateTag extends CollectionEvent {
  final Tag tag;

  const CreateTag(this.tag);

  @override
  List<Object?> get props => [tag];
}

class DeleteTag extends CollectionEvent {
  final int id;

  const DeleteTag(this.id);

  @override
  List<Object?> get props => [id];
}

class LoadCollectionsByTag extends CollectionEvent {
  final int tagId;

  const LoadCollectionsByTag(this.tagId);

  @override
  List<Object?> get props => [tagId];
}

class AddTagToCollection extends CollectionEvent {
  final int collectionId;
  final int tagId;

  const AddTagToCollection({required this.collectionId, required this.tagId});

  @override
  List<Object?> get props => [collectionId, tagId];
}

class RemoveTagFromCollection extends CollectionEvent {
  final int collectionId;
  final int tagId;

  const RemoveTagFromCollection({required this.collectionId, required this.tagId});

  @override
  List<Object?> get props => [collectionId, tagId];
}

class LoadTagsForCollection extends CollectionEvent {
  final int collectionId;

  const LoadTagsForCollection(this.collectionId);

  @override
  List<Object?> get props => [collectionId];
}
