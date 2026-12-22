import 'package:material_ui/material_ui.dart';

import 'product_screen.dart';

// Ouvre l'écran Scan, attend le code, puis ouvre la fiche du produit.
Future<void> scannerEtOuvrir(BuildContext context) async {
  final code = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ScanScreen()),
  );
  if (code == null || !context.mounted) return;
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ProductScreen(code: code)),
  );
}

// Écran vide provisoire : il sera remplacé à l'étape 12.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan (à faire)')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context, 'P1'),
          child: const Text('Faire comme si on avait lu P1'),
        ),
      ),
    );
  }
}