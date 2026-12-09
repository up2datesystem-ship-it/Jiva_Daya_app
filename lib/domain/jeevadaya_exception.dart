class JeevadayaException implements Exception {
  JeevadayaException(this.message);

  final String message;

  @override
  String toString() => message;
}
