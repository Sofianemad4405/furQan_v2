import 'package:equatable/equatable.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_reminder_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';

enum AzkarInteractionStatus { initial, loading, success, failure }

class AzkarInteractionState extends Equatable {
  final AzkarInteractionStatus status;
  final List<int> favorites;
  final List<ZikrItemEntity> favoriteItems;
  final List<AzkarReminderEntity> reminders;
  final String? errorMessage;

  const AzkarInteractionState({
    this.status = AzkarInteractionStatus.initial,
    this.favorites = const [],
    this.favoriteItems = const [],
    this.reminders = const [],
    this.errorMessage,
  });

  AzkarInteractionState copyWith({
    AzkarInteractionStatus? status,
    List<int>? favorites,
    List<ZikrItemEntity>? favoriteItems,
    List<AzkarReminderEntity>? reminders,
    String? errorMessage,
  }) {
    return AzkarInteractionState(
      status: status ?? this.status,
      favorites: favorites ?? this.favorites,
      favoriteItems: favoriteItems ?? this.favoriteItems,
      reminders: reminders ?? this.reminders,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    favorites,
    favoriteItems,
    reminders,
    errorMessage,
  ];
}
