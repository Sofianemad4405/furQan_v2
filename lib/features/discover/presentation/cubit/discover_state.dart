import 'package:equatable/equatable.dart';
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';

abstract class DiscoverState extends Equatable {
  const DiscoverState();

  @override
  List<Object?> get props => [];
}

class DiscoverInitial extends DiscoverState {}

class DiscoverLoading extends DiscoverState {}

class DiscoverTopicsLoaded extends DiscoverState {
  final List<TopicEntity> topics;
  const DiscoverTopicsLoaded(this.topics);

  @override
  List<Object?> get props => [topics];
}

class DiscoverError extends DiscoverState {
  final String message;
  const DiscoverError(this.message);

  @override
  List<Object?> get props => [message];
}
