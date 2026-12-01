/// Erro de negócio/infra representado como **valor** (não como exceção).
/// `sealed` permite `switch` exaustivo na camada de apresentação.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// Falha ao ler dados de uma fonte local (assets, banco, preferências).
final class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Não foi possível carregar os dados.']);
}

/// Qualquer erro não previsto. Use com parcimônia: prefira falhas específicas.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Ocorreu um erro inesperado.']);
}
