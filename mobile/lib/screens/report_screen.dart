import 'package:material_ui/material_ui.dart';

import '../models.dart';

// Écran vide provisoire : il sera remplacé à l'étape 18.
class ReportScreen extends StatelessWidget {
  final Produit produit;
  const ReportScreen({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rapport (à faire)')),
      body: Center(child: Text(produit.nom)),
    );
  }
}