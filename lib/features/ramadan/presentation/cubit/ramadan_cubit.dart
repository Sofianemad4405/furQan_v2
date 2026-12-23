import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ramadan/domain/ramadan_section.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_state.dart';

class RamadanCubit extends Cubit<RamadanState> {
  final Future<List<RamadanCategory>> Function() _loadAllCategories;

  RamadanCubit(this._loadAllCategories) : super(RamadanInitial());

  Future<void> loadCategories() async {
    if (isClosed) return;
    emit(RamadanLoading());
    try {
      final categories = await _loadAllCategories();
      if (isClosed) return;
      emit(RamadanLoaded(categories: categories));
    } catch (e) {
      if (isClosed) return;
      emit(RamadanError(message: e.toString()));
    }
  }
}
