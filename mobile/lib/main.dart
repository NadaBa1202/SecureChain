import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/scans_screen.dart';
import 'screens/settings_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

// La langue choisie. Quand elle change, toute l'application se redessine.
final langue = ValueNotifier<Locale>(const Locale('fr'));

// Le mode choisi : false = clair, true = sombre.
final modeSombre = ValueNotifier<bool>(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Relit la langue enregistrée (SharedPreferences, chapitre 5)
  final prefs = await SharedPreferences.getInstance();
  langue.value = Locale(prefs.getString('langue') ?? 'fr');
  modeSombre.value = prefs.getBool('sombre') ?? false;
  runApp(const SecureChainApp());
}

Future<void> changerLangue(String code) async {
  langue.value = Locale(code);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('langue', code);
}

Future<void> changerMode(bool sombre) async {
  modeSombre.value = sombre;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('sombre', sombre);
}

class SecureChainApp extends StatelessWidget {
  const SecureChainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute la langue ET le mode : un changement de l'un redessine tout
    return ListenableBuilder(
      listenable: Listenable.merge([langue, modeSombre]),
      builder: (context, _) => MaterialApp(
        title: 'SecureChain',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        darkTheme: buildTheme(sombre: true),
        themeMode: modeSombre.value ? ThemeMode.dark : ThemeMode.light,
        locale: langue.value,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MainShell(),
      ),
    );
  }
}

// L'écran principal avec la barre de navigation du bas.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _onglet = 0; // 0 Accueil, 2 Mes scans, 3 Réglages

  @override
  Widget build(BuildContext context) {
    final pages = {
      0: const HomeScreen(),
      2: const ScansScreen(),
      3: const SettingsScreen(),
    };
    return Scaffold(
      body: pages[_onglet],
      bottomNavigationBar: BarreDuBas(
        actif: _onglet,
        onTap: (i) {
          if (i == 1) {
            scannerEtOuvrir(context); // Scan s'ouvre par-dessus
          } else {
            setState(() => _onglet = i);
          }
        },
      ),
    );
  }
}