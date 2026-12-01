/// Contrato de um caso de uso: **uma** ação de negócio.
///
/// `Output` pode ser síncrono (`GameBoard`) ou assíncrono
/// (`Future<Result<GameBoard>>`), conforme a natureza da operação.
abstract interface class UseCase<Output, Params> {
  Output call(Params params);
}

/// Parâmetro para casos de uso que não recebem nada.
final class NoParams {
  const NoParams();
}
