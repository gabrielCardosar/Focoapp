# Logo — Foco App

Conceito: um anel quase-completo (referência direta ao anel de progresso do
Pomodoro e ao tema "foco em progresso") funcionando como a letra "o" que
fecha a palavra **foco**. Só preto e branco, sem gradientes, sem enfeite.

## Arquivos

| Arquivo | Uso |
|---|---|
| `logo_icon.svg` / `.png` | Só o símbolo (anel). Ícone dentro do app, favicon, avatar. |
| `logo_lockup.svg` / `.png` | Símbolo + palavra "foco". Cabeçalhos, splash screen, README, site. |
| `app_icon_light.svg` / `.png` | Quadrado 1024×1024, fundo branco. Fonte para gerar o ícone do app (Android/iOS). |
| `app_icon_dark.svg` / `.png` | Mesma coisa em fundo preto, para variações escuras/adaptativas. |

Os `.svg` são vetoriais (editáveis, escalam sem perder qualidade). Os `.png`
já saem em alta resolução, prontos pra usar direto.

## Como usar como ícone do app Flutter

1. Adicione o pacote no `pubspec.yaml`:
   ```yaml
   dev_dependencies:
     flutter_launcher_icons: ^0.13.1

   flutter_launcher_icons:
     android: true
     ios: true
     image_path: "assets/icon/app_icon_light.png"
     min_sdk_android: 21
     web:
       generate: true
       image_path: "assets/icon/app_icon_light.png"
     windows:
       generate: true
       image_path: "assets/icon/app_icon_light.png"
     macos:
       generate: true
       image_path: "assets/icon/app_icon_light.png"
   ```
2. Copie `app_icon_light.png` para `assets/icon/` no projeto.
3. Rode:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```
   Isso gera automaticamente todos os tamanhos exigidos por cada plataforma.

## Usando o símbolo dentro do app

No `login_screen.dart` e no `responsive_scaffold.dart` hoje existe um
`Icon(Icons.circle, ...)` como marca provisória — dá pra trocar por
`logo_icon.svg` usando o pacote `flutter_svg`:

```yaml
dependencies:
  flutter_svg: ^2.0.10
```

```dart
import 'package:flutter_svg/flutter_svg.dart';

SvgPicture.asset('assets/logo/logo_icon.svg', width: 32, height: 32)
```
