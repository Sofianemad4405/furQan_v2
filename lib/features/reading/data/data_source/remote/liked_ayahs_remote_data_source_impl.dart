// import 'package:furqan/features/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';
// // import 'package:supabase_flutter/supabase_flutter.dart';

// class LikedAyahsRemoteDataSourceImpl implements LikedAyahsRemoteDataSource {
//   // final SupabaseClient supabase;

//   LikedAyahsRemoteDataSourceImpl(this.supabase);

//   @override
//   Future<Map<String, List<int>>> getLikedAyahs() async {
//     final user = supabase.auth.currentUser;
//     if (user == null) return {};

//     final response = await supabase
//         .from('user_progress')
//         .select('liked_ayahs')
//         .eq('user_id', user.id)
//         .maybeSingle();

//     if (response == null) return {};

//     return _normalizeMap(response['liked_ayahs']);
//   }

//   @override
//   Future<Map<String, List<int>>> toggleAyahLike({
//     required String surahIndex,
//     required int verseNumber,
//   }) async {
//     final user = supabase.auth.currentUser;
//     if (user == null) return {};

//     final response = await supabase
//         .from('user_progress')
//         .select('liked_ayahs')
//         .eq('user_id', user.id)
//         .maybeSingle();

//     final Map<String, List<int>> likedMap = _normalizeMap(
//       response?['liked_ayahs'],
//     );

//     final ayahs = likedMap[surahIndex] ?? [];

//     if (ayahs.contains(verseNumber)) {
//       ayahs.remove(verseNumber);
//     } else {
//       ayahs.add(verseNumber);
//     }

//     likedMap[surahIndex] = ayahs;

//     await supabase.from('user_progress').upsert({
//       'user_id': user.id,
//       'liked_ayahs': likedMap,
//     }, onConflict: 'user_id');

//     return likedMap;
//   }

//   Map<String, List<int>> _normalizeMap(dynamic raw) {
//     if (raw == null) return {};

//     final Map<String, dynamic> map = Map<String, dynamic>.from(raw);

//     return map.map((key, value) => MapEntry(key, List<int>.from(value ?? [])));
//   }
// }
