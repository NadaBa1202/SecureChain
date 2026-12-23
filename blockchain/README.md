# SecureChain: blockchain and API

SecureChain checks that a product is authentic by scanning its QR code. This part
contains the smart contract that stores each product's journey and the API that the
Flutter app calls.

```
Flutter app  --HTTP-->  server (FastAPI, port 8000)  -->  local blockchain (Hardhat, port 8545)
```

The Flutter app only talks to the server. It needs no wallet, no key and no blockchain package.

| Folder | Content |
| --- | --- |
| `Blockchain/contracts/SecureChain.sol` | The smart contract |
| `Blockchain/test/SecureChain.ts` | Its 5 tests |
| `Blockchain/ignition/modules/SecureChain.ts` | Deployment |
| `server/main.py` | The API: login, roles, anomaly detection |
| `server/blockchain.py` | Reads and writes the contract |
| `server/seed.py` | Creates the demo products and their QR codes |

Keep `Blockchain` and `server` side by side with these exact names: the server reads
the compiled contract from `../Blockchain/artifacts`.

## 1. Install (once)

You need [Node.js](https://nodejs.org) 22 or newer, [Python](https://www.python.org) 3 and Git.
This was tested on Windows with Node 26 and Python 3.14. The commands are for PowerShell and
start from the folder that contains `Blockchain` and `server`.

```powershell
cd Blockchain
npm.cmd ci
npx.cmd hardhat build
npx.cmd hardhat test
cd ..\server
python -m pip install -r requirements.txt
```

`hardhat build` is required: it creates the `artifacts` folder, which is not on GitHub.
The tests should end with `5 passing`.

## 2. Start (each time)

Use three terminals and keep the first and third open.

**Terminal 1, the blockchain:**

```powershell
cd Blockchain
npx.cmd hardhat node
```

**Terminal 2, the contract and the demo products:**

```powershell
cd Blockchain
npx.cmd hardhat ignition deploy ignition/modules/SecureChain.ts --network localhost
cd ..\server
python seed.py
```

The address shown must be `0x5FbDB2315678afecb367f032d93F642f64180aa3`, the one written in
`server/blockchain.py`.

**Terminal 3, the API:**

```powershell
cd server
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

Open <http://127.0.0.1:8000/docs> to try every route in the browser.

**The blockchain is erased when terminal 1 stops.** After restarting it, run terminal 2 again.
Products added through the app are lost, only the demo products come back.

## 3. Demo data

`seed.py` saves these QR codes in the `server` folder. A QR code contains only the product code,
as plain text.

| QR code | Expected result |
| --- | --- |
| `P001.png` | `authentique`, 4 steps |
| `P002.png` | `suspect`: the supplier is missing and a date goes backwards |
| `P999.png` | 404, unknown product |

| Username | Password | Role |
| --- | --- | --- |
| `fabricant` | `fab123` | Creates products and adds steps |
| `fournisseur` | `fou123` | Adds steps |
| `transporteur` | `tra123` | Adds steps |
| `distributeur` | `dis123` | Adds steps |

These accounts are for the demo only. They are written in `server/main.py`.

## 4. API

Send and receive JSON. Routes marked "login" need the header `Authorization: Bearer <token>`.

| Route | Access | Body | Success |
| --- | --- | --- | --- |
| `POST /login` | Everyone | `{"username", "password"}` | 200, `{"token", "role", "actor"}` |
| `GET /products/{code}` | Everyone | None | 200, product |
| `POST /products` | Login, `fabricant` only | `{"code", "name", "origin"}` | 201, product |
| `POST /products/{code}/steps` | Login | `{"place", "date"}` | 201, product |

The date is written `YYYY-MM-DD`. The server takes the manufacturer, the role and the actor from the
logged-in account, so the app does not send them.

A product looks like this:

```json
{
  "code": "P002",
  "name": "Miel de montagne",
  "manufacturer": "Fabricant A",
  "origin": "Béja",
  "steps": [
    {"role": "fabricant", "actor": "Fabricant A", "place": "Béja", "date": "2026-12-20"},
    {"role": "transporteur", "actor": "Transporteur C", "place": "Tunis", "date": "2026-12-18"}
  ],
  "status": "suspect",
  "anomalies": [
    "Une étape manque dans le parcours",
    "Une date est plus ancienne que celle de l'étape précédente"
  ]
}
```

`status` is `authentique`, `suspect` or `en attente`. A new product is `en attente` until its first
step is added. A product is suspect when a role is missing before the last
one reached, when the roles are out of order (fabricant, fournisseur, transporteur, distributeur),
or when a date is older than the previous one.

Errors have the form `{"detail": "message in French"}`:

| Code | Meaning | What the app should do |
| --- | --- | --- |
| 400 | Empty product code | Show the message |
| 401 | Wrong password, or token missing or expired | Show the login page |
| 403 | Only the manufacturer can create a product | Show the message |
| 404 | Unknown product | Show "Inconnu" |
| 409 | This code already exists | Show the message |
| 422 | A field is missing or the date is badly written (`detail` is a list here) | Check the form |
| 500 | Often: the contract is not deployed | Run terminal 2 again |
| 503 | The blockchain is not running | Start terminal 1, then terminal 2 |

Tokens are erased when the server restarts, so users must then log in again.

## 5. Flutter integration

### Packages

In the Flutter project:

```powershell
flutter pub add http mobile_scanner
```

The code below was checked with Flutter 3.50.2, `http` 1.7.0 and `mobile_scanner` 7.5.1.

### Android permission

In `android/app/src/main/AndroidManifest.xml`, add this line just above `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Flutter adds it only to debug builds, so without it an installed APK cannot reach the server.

### Server address

| The app runs on | Address |
| --- | --- |
| Chrome, same PC as the server | `http://127.0.0.1:8000` (default) |
| Android emulator | `http://10.0.2.2:8000` |
| Real Android phone | `http://<PC address>:8000` |

For a real phone:

1. Connect the phone and the PC to the same Wi-Fi. If the network blocks devices from
   seeing each other, use a phone hotspot.
2. On the PC, run `ipconfig` and note the "IPv4 Address" of the Wi-Fi card, such as `192.168.1.20`.
3. Start the server with `--host 0.0.0.0`, as above. If Windows Firewall asks, allow access.
4. In the phone's browser, open `http://192.168.1.20:8000/docs`. If the page does not open, the
   app cannot connect either: check steps 1 to 3.
5. Start the app with this address:

```powershell
flutter run --dart-define=API_URL=http://192.168.1.20:8000
```

Use the same `--dart-define` with `flutter build apk`.

### API client: `lib/securechain_api.dart`

```dart
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Address of the FastAPI server. The default is for Chrome on the same PC.
/// For a phone, see "Server address" in the README.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode; // 404 = unknown product, 401 = log in again...
  final String message; // French text sent by the server, ready to display
  @override
  String toString() => message;
}

class ProductStep {
  ProductStep.fromJson(Map<String, dynamic> json)
    : role = json['role'] as String,
      actor = json['actor'] as String,
      place = json['place'] as String,
      date = json['date'] as String;
  final String role, actor, place;
  final String date; // "2026-12-20"
}

class Product {
  Product.fromJson(Map<String, dynamic> json)
    : code = json['code'] as String,
      name = json['name'] as String,
      manufacturer = json['manufacturer'] as String,
      origin = json['origin'] as String,
      status = json['status'] as String,
      anomalies = List<String>.from(json['anomalies'] as List),
      steps = [
        for (final step in json['steps'] as List)
          ProductStep.fromJson(step as Map<String, dynamic>),
      ];
  final String code, name, manufacturer, origin;
  final String status; // "authentique", "suspect" or "en attente"
  final List<String> anomalies; // why it is suspect, empty otherwise
  final List<ProductStep> steps;
}

class SecureChainApi {
  String? _token;
  String? role; // "fabricant", "fournisseur", "transporteur", "distributeur"
  String? actor;

  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    final json = await _post('/login', {
      'username': username,
      'password': password,
    });
    _token = json['token'] as String;
    role = json['role'] as String;
    actor = json['actor'] as String;
  }

  void logout() => _token = role = actor = null;

  /// Public: no login needed. Throws ApiException 404 if the code is unknown.
  Future<Product> getProduct(String code) async {
    final response = await http
        .get(Uri.parse('$apiUrl/products/${Uri.encodeComponent(code)}'))
        .timeout(const Duration(seconds: 10));
    return Product.fromJson(_read(response));
  }

  /// Only for the role "fabricant". The manufacturer is the logged-in account.
  Future<Product> createProduct(String code, String name, String origin) async {
    return Product.fromJson(
      await _post('/products', {'code': code, 'name': name, 'origin': origin}),
    );
  }

  /// The role and the actor of the step come from the logged-in account.
  Future<Product> addStep(String code, String place, DateTime date) async {
    return Product.fromJson(
      await _post('/products/${Uri.encodeComponent(code)}/steps', {
        'place': place,
        'date': date.toIso8601String().substring(0, 10), // "2026-12-20"
      }),
    );
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> body,
  ) async {
    final response = await http
        .post(
          Uri.parse('$apiUrl$path'),
          headers: {
            'Content-Type': 'application/json',
            if (_token != null) 'Authorization': 'Bearer $_token',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return _read(response);
  }

  Map<String, dynamic> _read(http.Response response) {
    if (response.statusCode >= 500 && response.statusCode != 503) {
      throw ApiException(response.statusCode, 'Erreur du serveur');
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 400) {
      final detail = json['detail'];
      throw ApiException(
        response.statusCode,
        detail is String ? detail : 'Données invalides', // 422 sends a list
      );
    }
    return json as Map<String, dynamic>;
  }
}
```

Keep one `SecureChainApi` object for the whole app, because it holds the login token.

```dart
final api = SecureChainApi();

final product = await api.getProduct('P001'); // no login needed

await api.login('fabricant', 'fab123');
await api.createProduct('P003', 'Dattes', 'Tozeur');
await api.addStep('P003', 'Tozeur', DateTime.now());
```

Put these calls in a `try` and show `error.message` when you catch an `ApiException`.

### Scan page: `lib/scan_page.dart`

If your Flutter version does not know `material_ui`, import `package:flutter/material.dart` instead.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'securechain_api.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.api});
  final SecureChainApi api;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool busy = false; // the camera reports the same QR code many times

  Future<void> check(String code) async {
    if (busy) return;
    busy = true;
    String title, details;
    try {
      final product = await widget.api.getProduct(code);
      title = switch (product.status) {
        'authentique' => 'Authentique',
        'en attente' => 'En attente',
        _ => 'Suspect',
      };
      details = [
        '${product.name}, ${product.manufacturer} (${product.origin})',
        for (final step in product.steps)
          '${step.date} : ${step.role}, ${step.actor}, ${step.place}',
        ...product.anomalies,
      ].join('\n');
    } on ApiException catch (error) {
      title = error.statusCode == 404 ? 'Inconnu' : 'Erreur';
      details = error.message;
    } catch (_) {
      title = 'Erreur';
      details = 'Serveur injoignable';
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(title: Text(title), content: Text(details)),
    );
    busy = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner un produit')),
      body: MobileScanner(
        onDetect: (capture) {
          final code = capture.barcodes.firstOrNull?.rawValue;
          if (code != null) check(code);
        },
      ),
    );
  }
}
```

Open it with `ScanPage(api: api)`. To test, show `P001.png`, `P002.png` and `P999.png` on a screen
and scan them.

### Screens to build

| Screen | Calls | Who |
| --- | --- | --- |
| Scan and result | `getProduct` | Everyone |
| Login | `login` | Actors |
| New product | `createProduct` | Only if `api.role == 'fabricant'` |
| New step | `addStep` | Every logged-in actor |

The API does not make QR codes for products created in the app. To show one, use a package such as
[`qr_flutter`](https://pub.dev/packages/qr_flutter) with the product code as its data.

## 6. Problems

| Problem | Solution |
| --- | --- |
| `FileNotFoundError ... SecureChain.json` | Run `npx.cmd hardhat build` in `Blockchain` |
| "Blockchain indisponible" (503) | Start terminal 1, then run terminal 2 |
| Error 500, or a network error in Chrome only | The contract is not deployed: run terminal 2 |
| The deployed address is not `0x5FbD...0aa3` | Stop terminal 1, start it again, then run terminal 2. Do not use `--reset` |
| `P001` has 2 steps instead of 4 | `blockchain.py` was run before `seed.py`. Restart terminal 1, then run terminal 2 |
| Works in Chrome but not on the phone | See "Server address" |
| PowerShell refuses to run `npm` or `npx` | Write `npm.cmd` and `npx.cmd` |

## 7. Limits

- The blockchain is local and temporary. It is not a public network.
- Only the server's account can write to the contract. The roles are checked by the server.
