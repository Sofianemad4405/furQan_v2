import 'package:equatable/equatable.dart';

class AzkarReminderEntity extends Equatable {
  final int id;
  final int zekrId;
  final String time;
  final bool isEnabled;
  final String title;
  final String body;

  const AzkarReminderEntity({
    required this.id,
    required this.zekrId,
    required this.time,
    required this.isEnabled,
    required this.title,
    required this.body,
  });

  @override
  List<Object?> get props => [id, zekrId, time, isEnabled, title, body];
}
