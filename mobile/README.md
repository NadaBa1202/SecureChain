# SecureChain: Flutter app

The Android app of SecureChain, made with Flutter 3.50 (Dart 3.14), in French and English.

## Features

- Scan a QR code or a barcode with the camera, or type the code
- Product page: Authentic, Suspect or Unknown, the journey, the anomalies, the manufacturer's contact (call, website)
- Questions to the AI about the product, PDF report and sharing
- My scans: history kept on the phone (SQLite), with a note for each product
- Actor space: the manufacturer creates a product and gets its QR code, every actor adds a step
- Settings: French or English, light or dark mode (SharedPreferences)

## Connect to the API

In `lib/services/api.dart`:

```dart
static const bool mock = false; // true: demo data without the server (codes P1 and P2)
static const String baseUrl = 'http://192.168.100.8:8000'; // the computer's IP (ipconfig)
```

The phone and the computer must be on the same Wi-Fi, and Windows must allow Python
through the firewall. If the computer changes network, its IP changes: update `baseUrl`
and install the app again. On the emulator, `http://10.0.2.2:8000` also works.

## Run on the phone

Turn on the developer options and USB or wireless debugging on the phone, then:

```powershell
cd mobile
flutter pub get
flutter run
```

## Build and install the APK

```powershell
flutter build apk --release
flutter install
```

The APK is `build/app/outputs/flutter-apk/app-release.apk`. It can also be copied to the
phone and opened there.

## Code

| Path | Content |
| --- | --- |
| `lib/main.dart` | Start of the app, language and theme, bottom bar |
| `lib/screens/` | The 9 screens: home, scan, product, AI questions, report, my scans, settings, login, actor space |
| `lib/services/` | `api.dart` (server), `db.dart` (SQLite), `report.dart` (PDF) |
| `lib/widgets/common.dart` | Shared widgets: status stamp, cards, product thumbnail |
| `lib/l10n/` | Texts in French and English (`.arb` files) |
| `assets/produits/` | Product photos, one per code (`P001.png`...). A code without a photo shows a box icon |
| `android/app/src/main/res/` | App icon (SecureChain logo) |
