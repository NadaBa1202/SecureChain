import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'actor_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final codeLangue = Localizations.localeOf(context).languageCode;
    return HeaderPage(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.navReglages, style: titre(taille: 30))),
              Label(t.version, couleur: Colors.white54),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            t.reglagesSousTitre,
            style: titre(taille: 20, couleur: Colors.white70),
          ),
        ],
      ),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(t.langue),
              const SizedBox(height: 10),
              Choix(
                options: const ['Français', 'English'],
                choisi: codeLangue == 'fr' ? 0 : 1,
                onChoix: (i) => changerLangue(i == 0 ? 'fr' : 'en'),
              ),
            ],
          ),
        ),
        // Clair ou sombre, retenu comme la langue (SharedPreferences)
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(t.apparence),
              const SizedBox(height: 10),
              Choix(
                options: [t.modeClair, t.modeSombre],
                choisi: estSombre(context) ? 1 : 0,
                onChoix: (i) => changerMode(i == 1),
              ),
            ],
          ),
        ),
        SectionCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Label(t.portail),
                    const SizedBox(height: 4),
                    Text(
                      t.connexionTitre,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      t.connexionAide,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                ),
                onPressed: () => ouvrirEspaceActeur(context),
                child: Text(t.seConnecter),
              ),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(t.stockage),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text(t.scansHorsLigne)),
                  // Nombre de lignes dans la table SQLite
                  FutureBuilder<List<Scan>>(
                    future: ScanDb.tous(),
                    builder: (context, s) =>
                        Label(t.nbEnregistres(s.data?.length ?? 0)),
                  ),
                ],
              ),
              Divider(color: couleurLigne(context), height: 24),
              Row(
                children: [
                  Expanded(child: Text(t.reseau)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.green.withValues(alpha: 0.12),
                      border: Border.all(color: AppColors.green),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Label(
                      Api.mock ? t.reseauDemo : t.reseauLocal,
                      couleur: AppColors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}