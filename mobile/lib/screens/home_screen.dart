import 'package:material_ui/material_ui.dart';

import 'actor_screen.dart';
import 'scan_screen.dart';

// Écran vide provisoire : il sera remplacé à l'étape 11.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Accueil (à faire)'),
          ElevatedButton(
            onPressed: () => scannerEtOuvrir(context),
            child: const Text('Scanner'),
          ),
          TextButton(
            onPressed: () => ouvrirEspaceActeur(context),
            child: const Text('Espace acteur'),
          ),
        ],
      ),
    );
  }
}