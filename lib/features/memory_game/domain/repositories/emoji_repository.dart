import 'package:memory_las/core/result/result.dart';

/// Contrato (porta) que o domain exige. A implementação vive em `data/`.
abstract interface class EmojiRepository {
  /// Emojis **únicos** que formarão os pares.
  Future<Result<List<String>>> getEmojis();
}
