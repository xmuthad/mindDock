import 'package:equatable/equatable.dart';
import '../../models/collection_stats.dart';

enum StatisticsStatus { initial, loading, success, failure }

class StatisticsState extends Equatable {
  final StatisticsStatus status;
  final CollectionStats stats;
  final String? errorMessage;

  const StatisticsState({
    this.status = StatisticsStatus.initial,
    required this.stats,
    this.errorMessage,
  });

  factory StatisticsState.initial() {
    return StatisticsState(stats: CollectionStats.empty());
  }

  StatisticsState copyWith({
    StatisticsStatus? status,
    CollectionStats? stats,
    String? errorMessage,
  }) {
    return StatisticsState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, stats, errorMessage];
}
