import 'package:memory_las/core/error/failure.dart';

/// Resultado de uma operação que pode falhar, sem usar exceções para fluxo
/// de controle.
sealed class Result<T> {
  const Result();

  /// Resolve o resultado nos dois caminhos possíveis.
  R fold<R>({
    required R Function(T value) onOk,
    required R Function(Failure failure) onErr,
  }) => switch (this) {
    Ok<T>(:final value) => onOk(value),
    Err<T>(:final failure) => onErr(failure),
  };

  /// Transforma o valor de sucesso, propagando a falha intacta.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok<T>(:final value) => Ok<R>(transform(value)),
    Err<T>(:final failure) => Err<R>(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
