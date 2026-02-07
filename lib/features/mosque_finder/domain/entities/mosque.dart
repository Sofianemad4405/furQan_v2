class Mosque {
  final String name;
  final double lat;
  final double lon;
  final double distance; // in meters

  Mosque({
    required this.name,
    required this.lat,
    required this.lon,
    required this.distance,
  });

  @override
  String toString() => 'Mosque(name: $name, distance: $distance)';
}
