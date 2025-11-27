/// Simple Result type for wrapping successes & failures.
/// Can be extended later with Failure hierarchy.
class Result<T> {
  final T? data;
  final Object? error;
  final StackTrace? stackTrace;

  const Result._(this.data, this.error, this.stackTrace);

  bool get isOk => error == null;
  bool get isErr => error != null;

  static Result<T> ok<T>(T data) => Result._(data, null, null);
  static Result<T> err<T>(Object error, [StackTrace? st]) =>
      Result._(null, error, st);

  R fold<R>({
    required R Function(T data) ok,
    required R Function(Object error) err,
  }) {
    if (isOk) return ok(data as T);
    return err(error!);
  }
}

extension ResultFutureExt<T> on Future<T> {
  Future<Result<T>> asResult() async {
    try {
      final v = await this;
      return Result.ok(v);
    } catch (e, st) {
      return Result.err(e, st);
    }
  }
}
