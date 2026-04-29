import 'package:equatable/equatable.dart';
import '../../models/collection.dart';

enum CollectionStatus { initial, loading, success, failure }

class CollectionState extends Equatable {
  final CollectionStatus status;
  final List<Collection> collections;
  final String? errorMessage;
  final SourceType? filterType;

  const CollectionState({
    this.status = CollectionStatus.initial,
    this.collections = const [],
    this.errorMessage,
    this.filterType,
  });

  CollectionState copyWith({
    CollectionStatus? status,
    List<Collection>? collections,
    String? errorMessage,
    SourceType? filterType,
    bool clearFilter = false,
  }) {
    return CollectionState(
      status: status ?? this.status,
      collections: collections ?? this.collections,
      errorMessage: errorMessage ?? this.errorMessage,
      filterType: clearFilter ? null : (filterType ?? this.filterType),
    );
  }

  @override
  List<Object?> get props => [status, collections, errorMessage, filterType];
}
