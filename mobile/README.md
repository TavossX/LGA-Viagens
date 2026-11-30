# LGA Viagens — App do Passageiro

Aplicativo Flutter (Android/iOS) do cliente da LGA Viagens.

## Pré-requisitos

- Flutter SDK 3.47 ou superior (Dart 3.13+)
- API `TravelAgency.Api` em execução com PostgreSQL
- Android Studio ou Xcode para executar no simulador/dispositivo

As pastas `android/` e `ios/` já estão incluídas no projeto.

## Executar

```bash
flutter pub get
flutter run
```

## Configuração da API

Por padrão o app usa:

- Android Emulator: `http://10.0.2.2:5062`
- iOS Simulator/Desktop: `http://localhost:5062`

Para apontar para outro endereço:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.0.10:5062
```

As builds de debug/profile do Android permitem HTTP local. Em produção, use HTTPS.

## Qualidade

```bash
flutter analyze
flutter test
```

## Credenciais de desenvolvimento

- E-mail: `cliente@lga-viagens.local`
- Senha: `Cliente@123456`

O seed é executado automaticamente pela API em ambiente `Development`.
