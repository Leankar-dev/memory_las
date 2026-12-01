# memory_las

Jogo da memória em Flutter: encontre todos os pares de emojis com o menor número de movimentos.

- 24 cartas (12 pares), grade de 4 colunas, embaralhadas a cada partida.
- Contador de movimentos, botão de reiniciar e tela de vitória.
- Português e inglês (segue o idioma do dispositivo).
- Android, iOS e Windows.

## Executar

```powershell
flutter pub get
flutter run
```

## Qualidade

```powershell
flutter analyze
flutter test
```

O CI (`.github/workflows/ci.yml`) roda os mesmos comandos a cada push/PR.

## Arquitetura

Clean Architecture + MVVM, organizada por features (`app/`, `core/`, `features/`, `shared/`).
Detalhes, regras de dependência e decisões em [docs/arquitetura.md](docs/arquitetura.md);
o plano da refatoração está em [docs/melhorias/estrutura](docs/melhorias/estrutura).
