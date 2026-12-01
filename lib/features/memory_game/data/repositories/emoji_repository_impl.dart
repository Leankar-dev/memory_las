import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/features/memory_game/data/datasources/emoji_local_data_source.dart';
import 'package:memory_las/features/memory_game/domain/repositories/emoji_repository.dart';

final class EmojiRepositoryImpl implements EmojiRepository {
  const EmojiRepositoryImpl(this._dataSource);

  final EmojiLocalDataSource _dataSource;

  @override
  Future<Result<List<String>>> getEmojis() async {
    try {
      return Ok(await _dataSource.fetchEmojis());
    } on Exception {
      // A camada de data **traduz** exceções técnicas em Failure de domínio.
      return const Err(StorageFailure());
    }
  }
}
