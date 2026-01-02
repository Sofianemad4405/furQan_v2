import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/tafsir_models.dart';
import '../../domain/repositories/tafsir_repository.dart';
import 'tafsir_state.dart';

class TafsirCubit extends Cubit<TafsirState> {
  final TafsirRepository repository;

  TafsirCubit({required this.repository}) : super(TafsirInitial());

  Future<void> loadCollections() async {
    emit(TafsirLoading());
    try {
      final collections = await repository.getTafsirCollections();
      emit(TafsirCollectionsLoaded(collections));
    } catch (e) {
      emit(TafsirError(e.toString()));
    }
  }

  Future<void> selectCollection(TafsirCollection collection) async {
    emit(TafsirLoading());
    try {
      final groupedSurahs = await repository.getGroupedSurahs(collection);
      emit(TafsirSurahsLoaded(collection, groupedSurahs));
    } catch (e) {
      emit(TafsirError(e.toString()));
    }
  }

  void backToCollections() {
    loadCollections();
  }
}
