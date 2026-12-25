// hereglegchid haruulah aldaa (message n shuud UI-d garna)
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}
