import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/api.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'actor_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Les 4 comptes créés à l'avance, un par rôle
  static const _comptes = [
    'fabricant@securechain.tn',
    'fournisseur@securechain.tn',
    'transporteur@securechain.tn',
    'distributeur@securechain.tn',
  ];
  final _email = TextEditingController(text: _comptes[0]);
  final _motDePasse = TextEditingController();
  int _role = 0;
  bool _cache = true;
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    final t = AppLocalizations.of(context)!;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await Api.login(_email.text.trim(), _motDePasse.text);
      if (!mounted) return;
      // Remplace l'écran Connexion par l'Espace acteur
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ActorScreen()),
      );
    } on ApiException catch (e) {
      setState(() => _erreur = e.message);
    } catch (e) {
      setState(() => _erreur = t.erreurServeur);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: HeaderPage(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderBar(libelle: t.accesChaine),
            const SizedBox(height: 14),
            Text(t.connexionTitre, style: titre(taille: 30)),
            const SizedBox(height: 4),
            Text(
              t.connexionSousTitre,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Label(t.roleActeur),
                const SizedBox(height: 8),
                // Choisir un rôle remplit l'identifiant du compte
                Choix(
                  options: [
                    t.roleFabricant,
                    t.roleFournisseur,
                    t.roleTransporteur,
                    t.roleDistributeur,
                  ],
                  choisi: _role,
                  onChoix: (i) => setState(() {
                    _role = i;
                    _email.text = _comptes[i];
                  }),
                ),
                const SizedBox(height: 16),
                Champ(
                  libelle: t.email,
                  controller: _email,
                  icone: Icons.alternate_email,
                ),
                Champ(
                  libelle: t.motDePasse,
                  controller: _motDePasse,
                  icone: Icons.lock_outline,
                  cache: _cache,
                  // L'œil affiche ou cache le mot de passe
                  suffixe: IconButton(
                    icon: Icon(
                      _cache ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _cache = !_cache),
                  ),
                ),
                if (_erreur != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _erreur!,
                      style: const TextStyle(color: AppColors.red),
                    ),
                  ),
                ElevatedButton(
                  onPressed: _enCours ? null : _connecter,
                  child: _enCours
                      ? const CircularProgressIndicator()
                      : Text(t.seConnecterRegistre),
                ),
                const SizedBox(height: 14),
                Text(
                  t.consommateurs,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}