// import 'package:furqan/core/di/get_it_service.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// class RealTimeSubscription {
//   RealTimeSubscription._();

//   static final supabase = sl<SupabaseClient>();

//   static RealtimeChannel subscribeToUserProgress({
//     required String userId,
//     required void Function(Map<String, dynamic> newData) onUpdate,
//   }) {
//     final channel = supabase
//         .channel('user_progress:$userId')
//         .onPostgresChanges(
//           event: PostgresChangeEvent.update,
//           schema: 'public',
//           table: 'user_progress',
//           filter: PostgresChangeFilter(
//             type: PostgresChangeFilterType.eq,
//             column: 'user_id',
//             value: userId,
//           ),
//           callback: (payload) {
//             final data = payload.newRecord;
//             onUpdate(data);
//           },
//         )
//         .subscribe();

//     return channel;
//   }
// }
