import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ramadan/data/datasources/ramadan_local_data_source.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_state.dart';

class RamadanCubit extends Cubit<RamadanState> {
  final RamadanLocalDataSource _dataSource;

  RamadanCubit(this._dataSource) : super(RamadanInitial());

  Future<void> loadCategories() async {
    emit(RamadanLoading());
    try {
      final categories = await _dataSource.loadAllCategories();
      emit(RamadanLoaded(categories: categories));
    } catch (e) {
      emit(RamadanError(message: e.toString()));
    }
  }
}
