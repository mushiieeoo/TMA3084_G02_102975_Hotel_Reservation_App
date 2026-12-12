/// One contract for every AI service. The screen depends on this only:
/// the app gets FirebaseAiService, the tests get a fake.
abstract class AiService {
  Future<String> ask(String prompt);
}

class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Wait and try again.');
}

/// Retries [task] when it hits a rate limit, doubling the wait each time.
Future<T> withBackoff<T>(
  Future<T> Function() task, {
  int retries = 3,
  Duration firstDelay = const Duration(seconds: 1),
}) async {
  var delay = firstDelay;
  for (var attempt = 0; ; attempt++) {
    try {
      return await task();
    } on RateLimitException {
      if (attempt >= retries) rethrow;
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}
