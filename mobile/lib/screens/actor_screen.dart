import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/app_localizations.dart';
import '../services/api.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

// Ouvre l'Espace acteur, ou la Connexion si personne n'est connecté.
void ouvrirEspaceActeur(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          Api.token == null ? const LoginScreen() : const ActorScreen(),
    ),
  );
}

// Date du jour au format AAAA-MM-JJ.
String aujourdhui() => DateTime.now().toString().substring(0, 10);

class ActorScreen extends StatefulWidget {
  const ActorScreen({super.key});

  @override
  State<ActorScreen> createState() => _ActorScreenState();
}

class _ActorScreenState extends State<ActorScreen> {
  int _onglet = 0; // 0 Créer un produit, 1 Ajouter une étape

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final estFabricant = Api.role == 'manufacturer';
    // Seul le fabricant peut créer un produit
    final onglet = estFabricant ? _onglet : 1;
    return Scaffold(
      body: HeaderPage(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderBar(
              libelle: libelleRole(t, Api.role ?? ''),
              couleurLibelle: AppColors.terracotta,
              droite: RoundIcon(
                icone: Icons.logout,
                aide: t.seDeconnecter,
                onTap: () {
                  Api.token = null;
                  Api.role = null;
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(Api.nom ?? '', style: titre(taille: 30)),
            const SizedBox(height: 4),
            Text(
              t.acteurSousTitre,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (estFabricant) ...[
                  Choix(
                    options: [t.creerProduit, t.ajouterEtape],
                    choisi: onglet,
                    onChoix: (i) => setState(() => _onglet = i),
                  ),
                  const SizedBox(height: 16),
                ],
                onglet == 0
                    ? const CreerProduitForm()
                    : const AjouterEtapeForm(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CreerProduitForm extends StatefulWidget {
  const CreerProduitForm({super.key});

  @override
  State<CreerProduitForm> createState() => _CreerProduitFormState();
}

class _CreerProduitFormState extends State<CreerProduitForm> {
  final _code = TextEditingController();
  final _nom = TextEditingController();
  final _origine = TextEditingController();
  String? _codeCree; // affiche le QR code une fois le produit créé
  bool _enCours = false;

  @override
  void dispose() {
    _code.dispose();
    _nom.dispose();
    _origine.dispose();
    super.dispose();
  }

  Future<void> _creer() async {
    final t = AppLocalizations.of(context)!;
    if (_code.text.trim().isEmpty ||
        _nom.text.trim().isEmpty ||
        _origine.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.champObligatoire)));
      return;
    }
    setState(() => _enCours = true);
    try {
      // Le serveur renvoie le code enregistré : c'est lui qui va dans le QR code
      final code = await Api.creerProduit(
        code: _code.text.trim(),
        nom: _nom.text.trim(),
        origine: _origine.text.trim(),
        date: aujourdhui(),
      );
      setState(() => _codeCree = code);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : t.erreurServeur),
        ),
      );
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Champ(libelle: t.nomProduit, controller: _nom),
        // Origine et code côte à côte, comme dans la maquette
        Row(
          children: [
            Expanded(
              child: Champ(libelle: t.origine, controller: _origine),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Champ(libelle: t.codeProduit, controller: _code),
            ),
          ],
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.terracotta,
          ),
          onPressed: _enCours ? null : _creer,
          icon: const Icon(Icons.qr_code_2),
          label: Text(t.enregistrerQr),
        ),
        if (_codeCree != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                QrImageView(data: _codeCree!, size: 96),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label('✓ ${t.ancre}', couleur: AppColors.green),
                      Text(
                        _codeCree!,
                        style: titre(taille: 26, couleur: AppColors.navy),
                      ),
                      Text(
                        t.ancreAide,
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t.produitCree,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class AjouterEtapeForm extends StatefulWidget {
  const AjouterEtapeForm({super.key});

  @override
  State<AjouterEtapeForm> createState() => _AjouterEtapeFormState();
}

class _AjouterEtapeFormState extends State<AjouterEtapeForm> {
  final _code = TextEditingController();
  final _lieu = TextEditingController();
  String _date = aujourdhui();
  bool _enCours = false;

  @override
  void dispose() {
    _code.dispose();
    _lieu.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final choix = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date),
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (choix != null) {
      setState(() => _date = choix.toString().substring(0, 10));
    }
  }

  Future<void> _ajouter() async {
    final t = AppLocalizations.of(context)!;
    if (_code.text.trim().isEmpty || _lieu.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.champObligatoire)));
      return;
    }
    setState(() => _enCours = true);
    try {
      await Api.ajouterEtape(
        code: _code.text.trim(),
        lieu: _lieu.text.trim(),
        date: _date,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.etapeAjoutee)));
      _lieu.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : t.erreurServeur),
        ),
      );
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Label(
          '${t.role} : ${libelleRole(t, Api.role ?? '')}',
          couleur: AppColors.terracotta,
        ),
        const SizedBox(height: 12),
        Champ(libelle: t.codeProduit, controller: _code),
        Champ(libelle: t.lieu, controller: _lieu),
        Label(t.date),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: _choisirDate,
          icon: const Icon(Icons.calendar_today),
          label: Text(t.dateChoisie(_date)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _enCours ? null : _ajouter,
          child: Text(t.enregistrerBlockchain),
        ),
      ],
    );
  }
}