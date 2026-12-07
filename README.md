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

Run with the proxy URL:

```bash
flutter run --dart-define=OPTSAM_PROXY_URL=http://10.0.2.2:8787
```

`http://10.0.2.2:8787` is the default and points at the host machine from the
Android emulator. For a real device or production, pass the deployed HTTPS URL
of the proxy.
