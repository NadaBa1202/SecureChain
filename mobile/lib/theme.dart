import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

// Les couleurs de la maquette Figma.
class AppColors {
  static const navy = Color(0xFF1A2633); // bandeaux du haut
  static const cream = Color(0xFFF3EDE0); // cartes
  static const page = Color(0xFFE4DED2); // fond des écrans
  static const terracotta = Color(0xFFB85636); // bouton principal
  static const green = Color(0xFF497D64); // Authentique
  static const red = Color(0xFFB3403A); // Suspect
  static const grey = Color(0xFF6E6A63); // Inconnu, textes secondaires
  static const navyDark = Color(0xFF101923); // boutons ronds du bandeau
  static const tile = Color(0xFFD9CBB2); // vignettes des produits
  static const line = Color(0xFFDCD3C3); // séparateurs
}

// Le thème appliqué à toute l'application.
ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.terracotta,
      surface: AppColors.cream,
    ),
    scaffoldBackgroundColor: AppColors.page,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

// Les grands titres à empattements de la maquette.
TextStyle titre({double taille = 30, Color couleur = Colors.white}) {
  return GoogleFonts.cormorantGaramond(
    fontSize: taille,
    fontWeight: FontWeight.w600,
    color: couleur,
    height: 1.1,
  );
}

// Les petits libellés en majuscules de la maquette (police à chasse fixe).
TextStyle mono({double taille = 11, Color couleur = AppColors.grey}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: taille,
    fontWeight: FontWeight.w600,
    color: couleur,
    letterSpacing: 1.2,
  );
}