import 'package:furqan/features/discover/domain/entities/topic_entity.dart';

abstract class TopicRepository {
  Future<List<TopicEntity>> getAllTopics();
  Future<List<TopicEntity>> searchTopics(String query);
  Future<TopicEntity?> getTopicById(int id);
}
