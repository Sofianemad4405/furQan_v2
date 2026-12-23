import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/ramadan/domain/ramadan_section.dart';
import 'package:furqan/features/islamic_content/presentation/cubit/islamic_content_state.dart';

class IslamicContentCubit extends Cubit<IslamicContentState> {
  final Future<List<RamadanCategory>> Function() _loadAllCategories;

  IslamicContentCubit(this._loadAllCategories) : super(IslamicContentInitial());

  Future<void> loadCategories() async {
    emit(IslamicContentLoading());
    try {
      final categories = await _loadAllCategories();
      emit(IslamicContentLoaded(categories: categories));
    } catch (e) {
      emit(IslamicContentError(message: e.toString()));
    }
  }
}
