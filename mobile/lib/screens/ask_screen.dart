import 'package:material_ui/material_ui.dart';

import '../models.dart';

// Écran vide provisoire : il sera remplacé à l'étape 16.
class AskScreen extends StatelessWidget {
  final Produit produit;
  const AskScreen({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Questions (à faire)')),
      body: Center(child: Text(produit.nom)),
    );
  }
}