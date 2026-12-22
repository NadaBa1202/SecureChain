import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../widgets/common.dart';

// La police par défaut du PDF ne connaît pas certains signes : on les remplace.
String pdf(String texte) {
  return texte
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('…', '...')
      .replaceAll('œ', 'oe')
      .replaceAll(RegExp(r'[^\u0000-\u00FF]'), '');
}

// Crée le PDF du rapport et l'enregistre dans les fichiers de l'application.
Future<File> creerPdf(Produit p, String texte, AppLocalizations t) async {
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        pw.Text(
          'SecureChain',
          style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(pdf(t.rapportTitre), style: const pw.TextStyle(fontSize: 16)),
        pw.SizedBox(height: 16),
        pw.Text(
          pdf('${p.nom} (${p.code})'),
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(pdf('${t.origine} : ${p.origine}')),
        pw.Text(pdf('${t.fabricant} : ${p.fabricant}')),
        pw.Text(pdf('${t.statut} : ${libelleStatut(t, p.statut)}')),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headers: [t.role, t.acteur, t.lieu, t.date].map(pdf).toList(),
          data: p.etapes
              .map(
                (e) => [
                  libelleRole(t, e.role),
                  e.acteur,
                  e.lieu,
                  e.date,
                ].map(pdf).toList(),
              )
              .toList(),
        ),
        if (p.anomalies.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          pw.Text(
            pdf(t.anomaliesTitre),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          ...p.anomalies.map(
            (a) => pw.Bullet(text: pdf(libelleAnomalie(t, a))),
          ),
        ],
        pw.SizedBox(height: 16),
        pw.Text(pdf(texte)),
      ],
    ),
  );
  final dossier = await getApplicationDocumentsDirectory();
  final fichier = File('${dossier.path}/rapport_${p.code}.pdf');
  await fichier.writeAsBytes(await doc.save());
  return fichier;
}