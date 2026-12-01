# Memory Las

Jogo da memória em Flutter: encontre todos os pares de emojis com o menor número de movimentos.

## Funcionalidades

- 24 cartas (12 pares de emojis) em grade de 4 colunas, embaralhadas a cada partida.
- Contador de movimentos, botão de reiniciar e tela de vitória.
- Par incorreto fica visível por 1 segundo e é desvirado automaticamente; toques nesse intervalo são ignorados.
- Localização em português e inglês, seguindo o idioma do dispositivo.
- Plataformas: Android, iOS e Windows.

## Requisitos

- Flutter (canal stable) com Dart 3.14 ou superior.
- Toolchain da plataforma de destino (Android Studio/SDK, Xcode ou Visual Studio com workload C++ para desktop).

## Como executar

```bash
flutter pub get   # instala dependências e gera o código de localização
flutter run      # executa no dispositivo ou emulador selecionado
```

Para escolher a plataforma explicitamente: `flutter run -d windows`, `flutter run -d android` ou `flutter run -d ios`.

## Qualidade

```bash
flutter analyze   # análise estática (flutter_lints + regras adicionais)
flutter test      # testes unitários, de widget, de fluxo e de arquitetura
```

Os mesmos comandos são executados automaticamente a cada push na `main` e em cada pull request.

## Arquitetura

O projeto adota **Clean Architecture + MVVM**, organizado por features.

```text
lib/
├── app/        # composição do app: MaterialApp, rotas, tema e injeção de dependências
├── core/       # blocos genéricos: Result, Failure e contrato de UseCase
├── features/
│   └── memory_game/
│       ├── domain/        # entidades, regras do jogo, contratos de repositório e casos de uso
│       ├── data/          # fonte de dados de emojis e implementação do repositório
│       ├── presentation/  # páginas, widgets e ViewModel (estado + eventos)
│       └── di/            # registro das dependências da feature
└── shared/     # design system, widgets reutilizáveis e localização
```

### Regras de dependência

As dependências apontam sempre para dentro, e a conformidade é verificada por um teste automatizado que falha o build em caso de violação:

| Camada | Pode depender de | Não pode depender de |
| --- | --- | --- |
| `domain` | Dart puro e `core` | Flutter, `data`, `presentation`, `get_it` |
| `data` | `domain` | Flutter, `presentation` |
| `presentation` | `domain`, `shared` | `data`, `get_it` |
| `core` | — | `app`, `features`, `shared` |
| `shared` | `core` | `app`, `features` |
| `features` | `core`, `shared` | `app` |

### Decisões de projeto

- **Regras no domínio:** o agregado imutável `GameBoard` concentra as transições do jogo (virar carta, detectar par, desvirar par incorreto, verificar vitória). Ações inválidas retornam a mesma instância, permitindo ao chamador detectar que nada mudou.
- **ViewModel desacoplado da UI:** `MemoryGameViewModel` (baseado em `ChangeNotifier`) expõe estados selados (carregando, jogando, falha) e um stream de eventos de uma única emissão (vitória). Não conhece `BuildContext` nem widgets.
- **Tempos injetáveis:** os atrasos de par incorreto e de vitória são parâmetros do ViewModel, o que mantém os testes rápidos e determinísticos.
- **Cargas concorrentes seguras:** reiniciar durante uma carga em andamento descarta a resposta antiga.
- **Injeção de dependências:** `get_it`, configurado uma única vez na raiz de composição antes de `runApp`.
- **Imutabilidade e igualdade por valor:** entidades e estados usam `equatable`.

## Testes

A suíte em `test/` espelha a estrutura de `lib/` e cobre:

- **Domínio:** regras do `GameBoard` e caso de uso de início de partida.
- **Dados:** implementação do repositório de emojis.
- **Apresentação:** ViewModel, página do jogo e tela de vitória.
- **Fluxo:** partida completa até a vitória.
- **Arquitetura:** validação das regras de dependência entre camadas.

## Localização

As strings ficam em arquivos ARB e o código Dart é gerado automaticamente por `flutter pub get`. Para adicionar ou alterar textos, edite os ARB de cada idioma e execute `flutter pub get` (ou `flutter gen-l10n`) novamente. O português é o idioma-modelo.

## Ícones

Os ícones de Android, iOS e Windows são gerados com `flutter_launcher_icons` a partir dos assets em `assets/icon/`:

```bash
dart run flutter_launcher_icons
```

## Tecnologias

| Pacote | Uso |
| --- | --- |
| `material_ui` | Componentes de interface |
| `get_it` | Injeção de dependências |
| `equatable` | Igualdade por valor |
| `intl` e `flutter_localizations` | Internacionalização |
| `flutter_lints` | Análise estática |
| `flutter_launcher_icons` | Geração de ícones |
