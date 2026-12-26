import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'actor_screen.dart';
import 'product_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _filtre = 0; // 0 Tous, 1 Authentique, 2 Suspect, 3 Inconnu
  static const _statuts = ['', 'Authentic', 'Suspect', 'Unknown'];

  void _ouvrir(String code) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductScreen(code: code)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final langue = Localizations.localeOf(context).languageCode;
    final maintenant = DateTime.now();
    return HeaderPage(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('SecureChain', style: titre(taille: 26))),
              RoundIcon(
                icone: Icons.qr_code_scanner,
                aide: t.scanner,
                onTap: () => scannerEtOuvrir(context),
              ),
              const SizedBox(width: 8),
              // Petite carte avec le jour et le mois
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat(
                        'MMM',
                        langue,
                      ).format(maintenant).toUpperCase(),
                      style: mono(taille: 8, couleur: AppColors.terracotta),
                    ),
                    Text(
                      '${maintenant.day}',
                      style: titre(taille: 18, couleur: AppColors.navy),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Label(
            DateFormat('EEEE d MMMM', langue).format(maintenant),
            couleur: AppColors.terracotta,
          ),
          const SizedBox(height: 6),
          Text(t.accueilQuestion, style: titre(taille: 34)),
        ],
      ),
      children: [
        // Se reconstruit à chaque changement de la base SQLite
        ValueListenableBuilder(
          valueListenable: ScanDb.changements,
          builder: (context, _, _) => FutureBuilder<List<Scan>>(
            future: ScanDb.tous(),
            builder: (context, snapshot) {
              final tous = snapshot.data ?? [];
              final filtres = _filtre == 0
                  ? tous
                  : tous.where((s) => s.statut == _statuts[_filtre]).toList();
              final authentiques = tous
                  .where((s) => s.statut == 'Authentic')
                  .toList();
              return Column(
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.derniersScans,
                                style: titre(
                                  taille: 22,
                                  couleur: couleurTexte(context),
                                ),
                              ),
                            ),
                            Label(t.nbVerifies(tous.length)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Les filtres : Tous, Authentique, Suspect, Inconnu
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (var i = 0; i < 4; i++)
                              ChoiceChip(
                                label: Text(
                                  [
                                    t.filtreTous,
                                    t.statutAuthentique,
                                    t.statutSuspect,
                                    t.statutInconnu,
                                  ][i],
                                ),
                                selected: _filtre == i,
                                showCheckmark: false,
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                selectedColor: couleurChoisie(context),
                                labelStyle: TextStyle(
                                  color: _filtre == i
                                      ? Colors.white
                                      : couleurTexte(context),
                                  fontSize: 11,
                                ),
                                onSelected: (_) => setState(() => _filtre = i),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (filtres.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(t.aucunScan),
                          ),
                        ...filtres
                            .take(4)
                            .map(
                              (s) => ScanTile(
                                scan: s,
                                onTap: () => _ouvrir(s.code),
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (authentiques.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Row(children: [Label(t.verifiesAujourdhui)]),
                    ),
                    // Liste horizontale des produits authentiques
                    SizedBox(
                      height: 150,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: authentiques
                            .map(
                              (s) => GestureDetector(
                                onTap: () => _ouvrir(s.code),
                                child: Container(
                                  width: 110,
                                  margin: const EdgeInsets.only(right: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ProductThumb(code: s.code, taille: 104),
                                      const SizedBox(height: 6),
                                      Label(s.code),
                                      Text(
                                        s.nom,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OutlinedButton.icon(
            onPressed: () => ouvrirEspaceActeur(context),
            icon: const Icon(Icons.badge_outlined),
            label: Text(t.espaceActeur),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ),
      ],
    );
  }
}
