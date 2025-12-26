class HomeFailure implements Exception {
  final String message;

  HomeFailure(this.message);

  @override
  String toString() => message;
}
