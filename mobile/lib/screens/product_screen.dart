import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/db.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'ask_screen.dart';
import 'report_screen.dart';

class ProductScreen extends StatefulWidget {
  final String code; // reçu de l'écran précédent, comme un extra d'Intent
  const ProductScreen({super.key, required this.code});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  late Future<Produit> _produit;

  @override
  void initState() {
    super.initState();
    _produit = _charger();
  }

  // Demande la fiche au serveur et garde le scan dans SQLite.
  Future<Produit> _charger() async {
    try {
      final p = await Api.getProduit(widget.code);
      await ScanDb.enregistrer(p.code, p.nom, p.statut);
      return p;
    } on ProduitInconnu {
      await ScanDb.enregistrer(widget.code, '', 'Unknown');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: FutureBuilder<Produit>(
        future: _produit,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _message(t, const CircularProgressIndicator(), '');
          }
          if (snapshot.error is ProduitInconnu) {
            return _message(
              t,
              const StatusBadge(statut: 'Unknown'),
              t.inconnuTexte,
            );
          }
          if (snapshot.hasError) {
            return _message(
              t,
              const Icon(Icons.cloud_off, size: 48, color: AppColors.grey),
              t.erreurServeur,
              bouton: ElevatedButton(
                onPressed: () => setState(() => _produit = _charger()),
                child: Text(t.reessayer),
              ),
            );
          }
          return _fiche(context, t, snapshot.data!);
        },
      ),
    );
  }

  // Chargement, produit inconnu ou erreur : bandeau + une carte.
  Widget _message(
    AppLocalizations t,
    Widget haut,
    String texte, {
    Widget? bouton,
  }) {
    return HeaderPage(
      header: HeaderBar(libelle: 'Code · ${widget.code}'),
      children: [
        SectionCard(
          child: Column(
            children: [
              const SizedBox(height: 16),
              haut,
              const SizedBox(height: 16),
              Text(texte, textAlign: TextAlign.center),
              if (bouton != null) ...[const SizedBox(height: 16), bouton],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fiche(BuildContext context, AppLocalizations t, Produit p) {
    return HeaderPage(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderBar(
            libelle: 'Code · ${p.code}',
            // Intent implicite : partager un résumé du produit
            droite: RoundIcon(
              icone: Icons.share_outlined,
              onTap: () => SharePlus.instance.share(
                ShareParams(
                  text:
                      'SecureChain · ${p.nom} (${p.code}) : ${libelleStatut(t, p.statut)}',
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              ProductThumb(code: p.code, taille: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(statut: p.statut, incline: true),
                    const SizedBox(height: 8),
                    Text(p.nom, style: titre(taille: 28)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.parcours,
                      style: titre(taille: 22, couleur: couleurTexte(context)),
                    ),
                  ),
                  Label(
                    '● ${t.nbAnomalies(p.anomalies.length)}',
                    couleur: p.anomalies.isEmpty
                        ? AppColors.green
                        : AppColors.red,
                  ),
                ],
              ),
              Text(
                '${t.origine} : ${p.origine}',
                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
              const SizedBox(height: 10),
              // Les anomalies, en rouge, seulement s'il y en a
              if (p.anomalies.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: 0.08),
                    border: Border.all(color: AppColors.red),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(t.anomaliesTitre, couleur: AppColors.red),
                      ...p.anomalies.map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('• ${libelleAnomalie(t, a)}'),
                        ),
                      ),
                    ],
                  ),
                ),
              // Les étapes, dans une carte blanche, séparées par un trait
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: couleurBloc(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < p.etapes.length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, color: couleurLigne(context)),
                      StepTile(etape: p.etapes[i], numero: i + 1),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (p.telephone.isNotEmpty || p.site.isNotEmpty)
          SectionCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(t.contact),
                      const SizedBox(height: 4),
                      Text(
                        '${p.fabricant} · ${p.telephone}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                if (p.site.isNotEmpty)
                  IconButton(
                    tooltip: t.siteWeb,
                    // Intent implicite : ouvre le navigateur
                    onPressed: () => launchUrl(
                      Uri.parse(p.site),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: Icon(Icons.public, color: couleurTexte(context)),
                  ),
                if (p.telephone.isNotEmpty)
                  IconButton(
                    tooltip: t.appeler,
                    // Intent implicite : ouvre le composeur de numéro
                    onPressed: () =>
                        launchUrl(Uri(scheme: 'tel', path: p.telephone)),
                    icon: Icon(Icons.call, color: couleurTexte(context)),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AskScreen(produit: p)),
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(t.poserQuestion),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReportScreen(produit: p)),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(t.rapport),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
