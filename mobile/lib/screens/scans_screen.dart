import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'product_screen.dart';

class ScansScreen extends StatelessWidget {
  const ScansScreen({super.key});

  // Boîte de dialogue pour modifier la note (UPDATE dans SQLite).
  Future<void> _modifierNote(BuildContext context, Scan scan) async {
    final t = AppLocalizations.of(context)!;
    final champ = TextEditingController(text: scan.note);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.modifierNote),
        content: TextField(controller: champ, autofocus: true, maxLines: 3),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.annuler),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, champ.text),
            child: Text(t.enregistrer),
          ),
        ],
      ),
    );
    if (note != null) await ScanDb.modifierNote(scan.id!, note);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: ScanDb.changements,
      builder: (context, _, _) => FutureBuilder<List<Scan>>(
        future: ScanDb.tous(), // SELECT
        builder: (context, snapshot) {
          final scans = snapshot.data ?? [];
          return HeaderPage(
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(t.navMesScans, style: titre(taille: 30)),
                    ),
                    Label(t.horsLigne, couleur: AppColors.terracotta),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  t.mesScansSousTitre,
                  style: titre(taille: 20, couleur: Colors.white70),
                ),
              ],
            ),
            children: [
              if (scans.isEmpty) SectionCard(child: Text(t.aucunScan)),
              ...scans.map(
                (s) => SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScanTile(
                        scan: s,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductScreen(code: s.code),
                          ),
                        ),
                      ),
                      Divider(color: couleurLigne(context)),
                      Text(
                        s.note.isEmpty
                            ? '${t.note} : —'
                            : '${t.note} : ${s.note}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 13,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _modifierNote(context, s),
                            child: Text(
                              t.modifierNote,
                              style: const TextStyle(
                                color: AppColors.terracotta,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ScanDb.supprimer(s.id!),
                            child: Text(
                              t.supprimer,
                              style: const TextStyle(color: AppColors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}