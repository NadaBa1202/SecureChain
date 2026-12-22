import 'package:material_ui/material_ui.dart';

// Ouvre l'Espace acteur. La vraie version arrive à l'étape 15.
void ouvrirEspaceActeur(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ActorScreen()),
  );
}

// Écran vide provisoire : il sera remplacé à l'étape 15.
class ActorScreen extends StatelessWidget {
  const ActorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace acteur (à faire)')),
    );
  }
}