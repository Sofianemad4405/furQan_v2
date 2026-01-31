import 'package:furqan/features/discover/data/data_sources/discover_local_data_source.dart';
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';
import 'package:furqan/features/discover/domain/repositories/topic_repository.dart';

class TopicRepositoryImpl implements TopicRepository {
  final DiscoverLocalDataSource _localDataSource;

  TopicRepositoryImpl(this._localDataSource);

  @override
  Future<List<TopicEntity>> getAllTopics() {
    return _localDataSource.getAllTopics();
  }

  @override
  Future<List<TopicEntity>> searchTopics(String query) {
    return _localDataSource.searchTopics(query);
  }

  @override
  Future<TopicEntity?> getTopicById(int id) {
    return _localDataSource.getTopicById(id);
  }
}
