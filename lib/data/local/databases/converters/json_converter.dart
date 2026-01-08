import 'dart:convert';
import 'package:drift/drift.dart';

class JsonMapConverter extends TypeConverter<Map<String, List<int>>, String> {
  const JsonMapConverter();

  @override
  Map<String, List<int>> fromSql(String fromDb) {
    if (fromDb.isEmpty || fromDb == '{}') return {};
    final Map<String, dynamic> decoded = json.decode(fromDb);
    return decoded.map((k, v) => MapEntry(k, List<int>.from(v as List)));
  }

  @override
  String toSql(Map<String, List<int>> value) {
    return json.encode(value);
  }
}

class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) {
    if (fromDb.isEmpty || fromDb == '[]') return [];
    return List<int>.from(json.decode(fromDb) as List);
  }

  @override
  String toSql(List<int> value) {
    return json.encode(value);
  }
}

class JsonConverter extends TypeConverter<Map<String, dynamic>, String> {
  const JsonConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) {
    if (fromDb.isEmpty || fromDb == '{}') return {};
    return json.decode(fromDb) as Map<String, dynamic>;
  }

  @override
  String toSql(Map<String, dynamic> value) {
    return json.encode(value);
  }
}
