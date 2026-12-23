import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ramadan_admonition/domain/ramadan_admonition_model.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_state.dart';

class AdmonitionCubit extends Cubit<AdmonitionState> {
  final Future<List<RamadanAdmonition>> Function() _loadAllAdmonitions;

  AdmonitionCubit(this._loadAllAdmonitions) : super(AdmonitionInitial());

  /// Load all admonitions and set current day
  Future<void> loadAdmonitions({int initialDay = 1}) async {
    if (isClosed) return;
    emit(AdmonitionLoading());
    try {
      final admonitions = await _loadAllAdmonitions();
      if (isClosed) return;
      final clampedDay = initialDay.clamp(1, 30);
      emit(AdmonitionLoaded(admonitions: admonitions, currentDay: clampedDay));
    } catch (e) {
      if (isClosed) return;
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
