import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/database_service.dart';
import 'statistics_event.dart';
import 'statistics_state.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  final DatabaseService _databaseService;

  StatisticsBloc({DatabaseService? databaseService})
      : _databaseService = databaseService ?? DatabaseService(),
        super(StatisticsState.initial()) {
    on<LoadStatistics>(_onLoadStatistics);
  }

  Future<void> _onLoadStatistics(
    LoadStatistics event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(state.copyWith(status: StatisticsStatus.loading));
    try {
      final stats = await _databaseService.getCollectionStats();
      emit(state.copyWith(
        status: StatisticsStatus.success,
        stats: stats,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StatisticsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
