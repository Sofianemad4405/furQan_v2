import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/islamic_content/data/datasources/islamic_content_data_source.dart';
import 'package:furqan/features/islamic_content/presentation/cubit/islamic_content_state.dart';

class IslamicContentCubit extends Cubit<IslamicContentState> {
  final IslamicContentDataSource _dataSource;

  IslamicContentCubit(this._dataSource) : super(IslamicContentInitial());

  Future<void> loadCategories() async {
    emit(IslamicContentLoading());
    try {
      final categories = await _dataSource.loadAllCategories();
      emit(IslamicContentLoaded(categories: categories));
    } catch (e) {
      emit(IslamicContentError(message: e.toString()));
    }
  }
}
