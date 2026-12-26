import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'product_screen.dart';

// Ouvre l'écran Scan, attend le code, puis ouvre la fiche du produit.
Future<void> scannerEtOuvrir(BuildContext context) async {
  final code = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ScanScreen()),
  );
  if (code == null || !context.mounted) return;
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ProductScreen(code: code)),
  );
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final MobileScannerController _camera;
  final _saisie = TextEditingController();
  bool _termine = false;

  @override
  void initState() {
    super.initState();
    // Entrée dans l'écran : on prépare la caméra (onCreate / onResume)
    _camera = MobileScannerController();
  }

  @override
  void dispose() {
    // Sortie de l'écran : on libère la caméra (onPause / onDestroy)
    _camera.dispose();
    _saisie.dispose();
    super.dispose();
  }

  // Renvoie le code à l'écran précédent, comme setResult + finish()
  void _renvoyer(String code) {
    if (_termine || code.trim().isEmpty) return;
    _termine = true;
    Navigator.pop(context, code.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        // CustomScrollView : le haut défile, et la feuille crème
        // remplit toujours le bas de l'écran (SliverFillRemaining)
        body: CustomScrollView(
          slivers: [
            SliverList.list(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top + 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      RoundIcon(
                        icone: Icons.arrow_back,
                        onTap: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          t.scanTitre,
                          textAlign: TextAlign.center,
                          style: titre(taille: 22),
                        ),
                      ),
                      // Lampe de poche du téléphone
                      RoundIcon(
                        icone: Icons.flashlight_on_outlined,
                        onTap: () => _camera.toggleTorch(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Center(
                  child: SizedBox(
                    width: 250,
                    height: 250,
                    child: CustomPaint(
                      foregroundPainter: CadrePointille(AppColors.terracotta),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(color: const Color(0xFF0B121A)),
                              MobileScanner(
                                controller: _camera,
                                onDetect: (capture) {
                                  final code =
                                      capture.barcodes.firstOrNull?.rawValue;
                                  if (code != null) _renvoyer(code);
                                },
                                errorBuilder: (context, error) => Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      t.cameraErreur,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                // Repère au centre du cadre, dessiné seulement
                                // quand la caméra filme (jamais sur le message d'erreur)
                                overlayBuilder: (context, contraintes) =>
                                    IgnorePointer(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.qr_code_2,
                                            size: 48,
                                            color: AppColors.terracotta,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            t.cadreQr,
                                            style: mono(
                                              taille: 9,
                                              couleur: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(40, 20, 40, 32),
                  child: Text(
                    t.scanAide,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            ),
            // Feuille crème du bas, avec son bord ondulé
            SliverFillRemaining(
              hasScrollBody: false,
              child: ClipPath(
                clipper: VagueHaut(),
                child: Container(
                  color: AppColors.cream,
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.saisieManuelle,
                              style: titre(taille: 24, couleur: AppColors.navy),
                            ),
                          ),
                          Label(t.sansCamera, couleur: AppColors.terracotta),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Label(t.codeProduit),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _saisie,
                        decoration: const InputDecoration(hintText: 'P1'),
                        onSubmitted: _renvoyer,
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => _renvoyer(_saisie.text),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(t.verifier),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}