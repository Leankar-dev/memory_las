/// Fonte de dados dos emojis. Isolar o acesso permite trocar a origem
/// (asset JSON, API, banco) sem impacto nas demais camadas.
abstract interface class EmojiLocalDataSource {
  Future<List<String>> fetchEmojis();
}

final class EmojiLocalDataSourceImpl implements EmojiLocalDataSource {
  const EmojiLocalDataSourceImpl();

  static const _emojis = [
    '😀', '😃', '😄', '😁', '😆', '😅',
    '😂', '🤣', '😍', '🤩', '🥳', '😎',
  ];

  @override
  Future<List<String>> fetchEmojis() async => _emojis;
}
