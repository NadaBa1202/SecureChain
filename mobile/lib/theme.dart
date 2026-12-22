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

  // Mode sombre : les mêmes teintes, en plus foncé
  static const pageSombre = Color(0xFF121A23); // fond des écrans
  static const carteSombre = Color(0xFF1F2B37); // cartes
  static const blocSombre = Color(0xFF2A3846); // blocs et champs
  static const ardoise = Color(0xFF3A4D60); // boutons
  static const ligneSombre = Color(0xFF34434F); // séparateurs
}

// Le thème appliqué à toute l'application : clair, ou sombre si sombre = true.
ThemeData buildTheme({bool sombre = false}) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      brightness: sombre ? Brightness.dark : Brightness.light,
      primary: sombre ? AppColors.cream : AppColors.navy,
      onPrimary: sombre ? AppColors.navy : Colors.white,
      secondary: AppColors.terracotta,
      surface: sombre ? AppColors.carteSombre : AppColors.cream,
    ),
    scaffoldBackgroundColor: sombre ? AppColors.pageSombre : AppColors.page,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: sombre ? AppColors.ardoise : AppColors.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: sombre ? AppColors.blocSombre : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

// Les couleurs qui changent avec le mode. Theme.of(context) donne le thème actuel.
bool estSombre(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

// Fond des cartes : crème le jour, ardoise foncé la nuit.
Color couleurCarte(BuildContext context) {
  return estSombre(context) ? AppColors.carteSombre : AppColors.cream;
}

// Fond des blocs posés sur une carte : blanc le jour.
Color couleurBloc(BuildContext context) {
  return estSombre(context) ? AppColors.blocSombre : Colors.white;
}

// Texte principal sur une carte : bleu nuit le jour, crème la nuit.
Color couleurTexte(BuildContext context) {
  return estSombre(context) ? AppColors.cream : AppColors.navy;
}

// Traits de séparation : beige clair le jour, ardoise la nuit.
Color couleurLigne(BuildContext context) {
  return estSombre(context) ? AppColors.ligneSombre : AppColors.line;
}

// Élément choisi (bloc, filtre) : bleu nuit le jour, terracotta la nuit.
Color couleurChoisie(BuildContext context) {
  return estSombre(context) ? AppColors.terracotta : AppColors.navy;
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