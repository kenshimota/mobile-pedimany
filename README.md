# mobile-pedimany

Aplicación móvil en Flutter para la gestión de citas de manicura de Pedimany.

## Requisitos

- Flutter 3.38.6 / Dart 3.10.7 o compatible.
- Android SDK o Xcode según la plataforma destino.

## Comandos

```sh
flutter pub get
flutter run
flutter test
flutter analyze
dart format lib test
```

## API

Consume la API del repositorio [api-pedimany](https://github.com/kenshimota/api-pedimany).

La URL base se configura con `--dart-define` al compilar o ejecutar; la app
valida que exista y que use HTTPS (solo permite HTTP en `localhost` para
desarrollo local):

```sh
flutter run --dart-define=API_BASE_URL=https://tu-api.example.com
```

El cliente consume los recursos bajo `/api/v1`. No se versionan URLs, tokens ni
credenciales reales.

## Flujo de trabajo

Las convenciones de código, dominio y el flujo de issues y PRs están documentados en [AGENTS.md](AGENTS.md).
