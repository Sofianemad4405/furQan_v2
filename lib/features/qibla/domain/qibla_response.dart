/// Qibla direction response from Aladhan API
class QiblaResponse {
  final int code;
  final String status;
  final QiblaData data;

  QiblaResponse({required this.code, required this.status, required this.data});

  factory QiblaResponse.fromJson(Map<String, dynamic> json) {
    return QiblaResponse(
      code: json['code'] as int,
      status: json['status'] as String,
      data: QiblaData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}

class QiblaData {
  final double latitude;
  final double longitude;
  final double direction;

  QiblaData({
    required this.latitude,
    required this.longitude,
    required this.direction,
  });

  factory QiblaData.fromJson(Map<String, dynamic> json) {
    return QiblaData(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      direction: (json['direction'] as num).toDouble(),
    );
  }
}
