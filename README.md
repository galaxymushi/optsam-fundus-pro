# optsam_fundus_pro

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## API proxy

This app does not contain the Optsam API key. It sends images to the Optsam
proxy (`../optsam-proxy`), which adds the key on the server.

The deployed proxy is the default, so this just works:

```bash
flutter run
```

For local development (proxy running on your machine, Android emulator):

```bash
flutter run --dart-define=OPTSAM_PROXY_URL=http://10.0.2.2:8787
```
