import 'package:flutter/widgets.dart';
import '../services/resume_journey_service.dart';

/// Reader routes save progress. Only surfaces displaying it subscribe to changes.
class ResumeJourneyScope extends InheritedNotifier<ResumeJourneyService> {
  const ResumeJourneyScope({
    super.key,
    required ResumeJourneyService service,
    required super.child,
  }) : super(notifier: service);

  static ResumeJourneyService read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ResumeJourneyScope>()!.notifier!;

  static ResumeJourneyService watch(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ResumeJourneyScope>()!
      .notifier!;
}
