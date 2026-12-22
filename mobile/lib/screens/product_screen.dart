import 'package:material_ui/material_ui.dart';

// Écran vide provisoire : il sera remplacé à l'étape 13.
class ProductScreen extends StatelessWidget {
  final String code;
  const ProductScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(code)),
      body: Center(child: Text('Fiche du produit $code (à faire)')),
    );
  }
}