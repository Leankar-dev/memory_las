import 'package:flutter_test/flutter_test.dart';
import 'package:memory_las/core/error/failure.dart';
import 'package:memory_las/core/result/result.dart';
import 'package:memory_las/features/memory_game/data/datasources/emoji_local_data_source.dart';
import 'package:memory_las/features/memory_game/data/repositories/emoji_repository_impl.dart';

class _FakeDataSource implements EmojiLocalDataSource {
  _FakeDataSource({this.error});

  final Exception? error;

  @override
  Future<List<String>> fetchEmojis() async {
    if (error != null) throw error!;
    return ['A', 'B'];
  }
}

void main() {
  test('retorna Ok com os emojis da fonte', () async {
    final result = await EmojiRepositoryImpl(_FakeDataSource()).getEmojis();

    expect((result as Ok<List<String>>).value, ['A', 'B']);
  });

  test('converte exceção em StorageFailure', () async {
    final repo = EmojiRepositoryImpl(_FakeDataSource(error: Exception('io')));

    final result = await repo.getEmojis();

    expect((result as Err<List<String>>).failure, isA<StorageFailure>());
  });

  test('fonte local fornece 12 emojis únicos (24 cartas no jogo)', () async {
    final emojis = await const EmojiLocalDataSourceImpl().fetchEmojis();

    expect(emojis, hasLength(12));
    expect(emojis.toSet(), hasLength(12));
  });
}
