import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ramadan_admonition/data/datasources/admonition_local_data_source.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_state.dart';

class AdmonitionCubit extends Cubit<AdmonitionState> {
  final AdmonitionLocalDataSource _dataSource;

  AdmonitionCubit(this._dataSource) : super(AdmonitionInitial());

  /// Load all admonitions and set current day
  Future<void> loadAdmonitions({int initialDay = 1}) async {
    emit(AdmonitionLoading());
    try {
      final admonitions = await _dataSource.loadAllAdmonitions();
      final clampedDay = initialDay.clamp(1, 30);
      emit(AdmonitionLoaded(admonitions: admonitions, currentDay: clampedDay));
    } catch (e) {
      emit(AdmonitionError(message: e.toString()));
    }
  }

  /// Navigate to a specific day
  void goToDay(int day) {
    final currentState = state;
    if (currentState is AdmonitionLoaded) {
      final clampedDay = day.clamp(1, 30);
      emit(
        AdmonitionLoaded(
          admonitions: currentState.admonitions,
          currentDay: clampedDay,
        ),
      );
    }
  }

  /// Go to next day
  void nextDay() {
    final currentState = state;
    if (currentState is AdmonitionLoaded) {
      if (currentState.currentDay < 30) {
        emit(
          AdmonitionLoaded(
            admonitions: currentState.admonitions,
            currentDay: currentState.currentDay + 1,
          ),
        );
      }
    }
  }

  /// Go to previous day
  void previousDay() {
    final currentState = state;
    if (currentState is AdmonitionLoaded) {
      if (currentState.currentDay > 1) {
        emit(
          AdmonitionLoaded(
            admonitions: currentState.admonitions,
            currentDay: currentState.currentDay - 1,
          ),
        );
      }
    }
  }
}
