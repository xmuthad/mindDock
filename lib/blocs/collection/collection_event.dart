import 'package:equatable/equatable.dart';
import '../../models/collection.dart';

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
