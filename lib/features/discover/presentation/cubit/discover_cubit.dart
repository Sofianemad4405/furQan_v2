import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/discover/domain/repositories/topic_repository.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_state.dart';

class DiscoverCubit extends Cubit<DiscoverState> {
  final TopicRepository _repository;

  DiscoverCubit(this._repository) : super(DiscoverInitial());

  Future<void> loadTopics() async {
    emit(DiscoverLoading());
    try {
      final topics = await _repository.getAllTopics();
      emit(DiscoverTopicsLoaded(topics));
    } catch (e) {
      emit(DiscoverError(e.toString()));
    }
  }

  Future<void> searchTopics(String query) async {
    emit(DiscoverLoading());
    try {
      final topics = await _repository.searchTopics(query);
      emit(DiscoverTopicsLoaded(topics));
    } catch (e) {
      emit(DiscoverError(e.toString()));
    }
  }
}
