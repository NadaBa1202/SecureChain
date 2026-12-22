import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/report.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ReportScreen extends StatefulWidget {
  final Produit produit;
  const ReportScreen({super.key, required this.produit});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Future<(String, File)>? _rapport;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lancé une seule fois, quand la langue est connue.
    _rapport ??= _generer();
  }

  // Demande le texte au serveur, puis crée le PDF sur le téléphone.
  Future<(String, File)> _generer() async {
    final t = AppLocalizations.of(context)!;
    final langue = Localizations.localeOf(context).languageCode;
    final texte = await Api.texteRapport(widget.produit.code, langue);
    final fichier = await creerPdf(widget.produit, texte, t);
    return (texte, fichier);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: FutureBuilder<(String, File)>(
        future: _rapport,
        builder: (context, snapshot) {
          final entete = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderBar(libelle: widget.produit.code),
              const SizedBox(height: 14),
              Text(t.rapportTitre, style: titre(taille: 30)),
            ],
          );
          if (snapshot.connectionState != ConnectionState.done) {
            return HeaderPage(
              header: entete,
              children: const [
                SectionCard(child: Center(child: CircularProgressIndicator())),
              ],
            );
          }
          if (snapshot.hasError) {
            return HeaderPage(
              header: entete,
              children: [
                SectionCard(
                  child: Column(
                    children: [
                      Text(t.erreurServeur, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => setState(() => _rapport = _generer()),
                        child: Text(t.reessayer),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          final (texte, fichier) = snapshot.data!;
          return HeaderPage(
            header: entete,
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.produit.nom,
                      style: titre(taille: 24, couleur: couleurTexte(context)),
                    ),
                    const SizedBox(height: 8),
                    StatusBadge(statut: widget.produit.statut, incline: true),
                    const SizedBox(height: 12),
                    Text(texte),
                  ],
                ),
              ),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.rapportPret),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      // Intent implicite : ACTION_SEND avec le fichier PDF
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(
                          files: [XFile(fichier.path)],
                          text: '${t.rapportTitre} : ${widget.produit.nom}',
                        ),
                      ),
                      icon: const Icon(Icons.share),
                      label: Text(t.partager),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}