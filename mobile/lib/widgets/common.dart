import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../theme.dart';

// Tampon Authentique / Suspect / Inconnu, légèrement incliné comme un cachet.
class StatusBadge extends StatelessWidget {
  final String statut;
  final bool incline;
  const StatusBadge({super.key, required this.statut, this.incline = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    // Le serveur envoie Authentic, Suspect ; Unknown vient de l'application
    final (couleur, symbole) = switch (statut) {
      'Authentic' => (AppColors.green, '✓'),
      'Suspect' => (AppColors.red, '!'),
      _ => (AppColors.grey, '?'),
    };
    final texte = '$symbole ${libelleStatut(t, statut)}';
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        border: Border.all(color: couleur, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(texte.toUpperCase(), style: mono(couleur: couleur)),
    );
    // Transform.rotate tourne le widget (en radians) : -0.06 ≈ -3,5°
    return incline ? Transform.rotate(angle: -0.06, child: badge) : badge;
  }
}

// Petit libellé en majuscules, comme « CODE DU PRODUIT ».
class Label extends StatelessWidget {
  final String texte;
  final Color couleur;
  const Label(this.texte, {super.key, this.couleur = AppColors.grey});

  @override
  Widget build(BuildContext context) {
    return Text(texte.toUpperCase(), style: mono(couleur: couleur));
  }
}

// Bouton rond sombre des bandeaux (retour, partager, déconnexion…).
class RoundIcon extends StatelessWidget {
  final IconData icone;
  final VoidCallback onTap;
  final String? aide;
  const RoundIcon({
    super.key,
    required this.icone,
    required this.onTap,
    this.aide,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: aide,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.navyDark,
        fixedSize: const Size(44, 44),
      ),
      icon: Icon(icone, color: Colors.white, size: 20),
    );
  }
}

// Vignette du produit : sa photo si l'application la connaît
// (assets/produits/<code>.png), sinon l'icône de colis.
class ProductThumb extends StatelessWidget {
  final String code;
  final double taille;
  const ProductThumb({super.key, this.code = '', this.taille = 48});

  @override
  Widget build(BuildContext context) {
    final icone = Icon(
      Icons.inventory_2_outlined,
      color: AppColors.navy,
      size: taille * 0.5,
    );
    return Container(
      width: taille,
      height: taille,
      // Coupe la photo aux coins arrondis
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(10),
      ),
      child: code.isEmpty
          ? icone
          : Image.asset(
              'assets/produits/$code.png',
              fit: BoxFit.cover,
              // Pas de photo pour ce code (P3, P999…) : on garde l'icône
              errorBuilder: (context, erreur, pile) => icone,
            ),
    );
  }
}

// Carte crème aux coins arrondis, utilisée sur tous les écrans.
class SectionCard extends StatelessWidget {
  final Widget child;
  const SectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: couleurCarte(context), // crème, ou foncé en mode sombre
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Page type de la maquette : un bandeau bleu nuit, puis des cartes
// qui remontent sur le bandeau.
class HeaderPage extends StatelessWidget {
  final Widget header;
  final List<Widget> children;
  const HeaderPage({super.key, required this.header, required this.children});

  @override
  Widget build(BuildContext context) {
    final haut = MediaQuery.of(context).padding.top;
    // Icônes claires dans la barre d'état, au-dessus du bleu nuit
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: AppColors.navy,
            padding: EdgeInsets.fromLTRB(16, haut + 8, 16, 56),
            child: header,
          ),
          // Transform.translate décale les cartes de 36 pixels vers le haut
          Transform.translate(
            offset: const Offset(0, -36),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// Ligne du haut d'un bandeau : bouton rond, libellé centré, bouton rond.
class HeaderBar extends StatelessWidget {
  final String libelle;
  final Widget? droite;
  final Color couleurLibelle;
  const HeaderBar({
    super.key,
    required this.libelle,
    this.droite,
    this.couleurLibelle = Colors.white54,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIcon(icone: Icons.arrow_back, onTap: () => Navigator.pop(context)),
        Expanded(
          child: Text(
            libelle.toUpperCase(),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: mono(couleur: couleurLibelle),
          ),
        ),
        droite ?? const SizedBox(width: 48),
      ],
    );
  }
}

// Le serveur envoie des valeurs en anglais (manufacturer, Authentic…).
// Ces trois fonctions les affichent dans la langue choisie.
String libelleRole(AppLocalizations t, String role) {
  return switch (role) {
    'manufacturer' => t.roleFabricant,
    'supplier' => t.roleFournisseur,
    'transporter' => t.roleTransporteur,
    'distributor' => t.roleDistributeur,
    _ => role,
  };
}

String libelleStatut(AppLocalizations t, String statut) {
  return switch (statut) {
    'Authentic' => t.statutAuthentique,
    'Suspect' => t.statutSuspect,
    _ => t.statutInconnu,
  };
}

// Les 3 messages d'anomalie du serveur (anomaly_rules.py de Nada).
String libelleAnomalie(AppLocalizations t, String anomalie) {
  return switch (anomalie) {
    'A step is missing' => t.anomalieManquante,
    'Steps are in the wrong order' => t.anomalieOrdre,
    'A step is dated before the previous one' => t.anomalieDate,
    _ => anomalie,
  };
}

// "2026-12-12" devient "12 DÉC." (ou "12 DEC" en anglais).
String dateCourte(BuildContext context, String date) {
  final langue = Localizations.localeOf(context).languageCode;
  final d = DateTime.tryParse(date);
  if (d == null) return date;
  return DateFormat('d MMM', langue).format(d).toUpperCase();
}

// Une étape du registre : point, « 1. FABRICANT », acteur, lieu, date.
class StepTile extends StatelessWidget {
  final Etape etape;
  final int numero;
  const StepTile({super.key, required this.etape, required this.numero});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.circle, size: 12, color: AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(
                  '$numero. ${libelleRole(t, etape.role)}',
                  couleur: AppColors.terracotta,
                ),
                const SizedBox(height: 2),
                Text(
                  etape.acteur,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  etape.lieu,
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(dateCourte(context, etape.date), style: mono()),
        ],
      ),
    );
  }
}

// Une ligne de scan : vignette, date et code, nom, tampon incliné.
class ScanTile extends StatelessWidget {
  final Scan scan;
  final VoidCallback onTap;
  const ScanTile({super.key, required this.scan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ProductThumb(code: scan.code),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Label('${dateCourte(context, scan.date)} · ${scan.code}'),
                  const SizedBox(height: 2),
                  Text(
                    scan.nom.isEmpty ? scan.code : scan.nom,
                    style: titre(taille: 19, couleur: couleurTexte(context)),
                  ),
                ],
              ),
            ),
            StatusBadge(statut: scan.statut, incline: true),
          ],
        ),
      ),
    );
  }
}

// Choix en blocs : le bloc choisi est bleu nuit, les autres crème.
class Choix extends StatelessWidget {
  final List<String> options;
  final int choisi;
  final ValueChanged<int> onChoix;
  final int parLigne;
  const Choix({
    super.key,
    required this.options,
    required this.choisi,
    required this.onChoix,
    this.parLigne = 2,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: parLigne,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 3.2,
      children: [
        for (var i = 0; i < options.length; i++)
          InkWell(
            onTap: () => onChoix(i),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == choisi
                    ? couleurChoisie(context)
                    : couleurBloc(context),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: i == choisi
                      ? couleurChoisie(context)
                      : couleurLigne(context),
                ),
              ),
              child: Text(
                options[i],
                style: TextStyle(
                  color: i == choisi ? Colors.white : couleurTexte(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Champ de formulaire avec son petit libellé au-dessus.
class Champ extends StatelessWidget {
  final String libelle;
  final TextEditingController controller;
  final IconData? icone;
  final bool cache;
  final Widget? suffixe;
  const Champ({
    super.key,
    required this.libelle,
    required this.controller,
    this.icone,
    this.cache = false,
    this.suffixe,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Label(libelle),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: cache,
            decoration: InputDecoration(
              prefixIcon: icone == null ? null : Icon(icone),
              suffixIcon: suffixe,
            ),
          ),
        ],
      ),
    );
  }
}

// Bord ondulé du haut (barre du bas, feuille de saisie manuelle).
class VagueHaut extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const r = 9.0; // rayon de chaque vague
    final chemin = Path()..moveTo(0, r);
    for (double x = 0; x < size.width; x += 2 * r) {
      chemin.arcToPoint(Offset(x + 2 * r, r), radius: const Radius.circular(r));
    }
    chemin
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return chemin;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Cadre en pointillés du scanner.
class CadrePointille extends CustomPainter {
  final Color couleur;
  CadrePointille(this.couleur);

  @override
  void paint(Canvas canvas, Size size) {
    final pinceau = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final contour = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)),
      );
    // On dessine des traits de 10 px séparés de 7 px le long du contour
    for (final morceau in contour.computeMetrics()) {
      for (double d = 0; d < morceau.length; d += 17) {
        canvas.drawPath(morceau.extractPath(d, d + 10), pinceau);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CadrePointille oldDelegate) => false;
}

// Barre de navigation du bas, crème, avec son bord ondulé.
class BarreDuBas extends StatelessWidget {
  final int actif;
  final ValueChanged<int> onTap;
  const BarreDuBas({super.key, required this.actif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final items = [
      (Icons.home_outlined, t.navAccueil),
      (Icons.qr_code_scanner, t.navScan),
      (Icons.photo_library_outlined, t.navMesScans),
      (Icons.settings_outlined, t.navReglages),
    ];
    return ClipPath(
      clipper: VagueHaut(),
      child: Container(
        color: couleurCarte(context),
        padding: EdgeInsets.only(
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 8,
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[i].$1,
                          color: i == actif
                              ? AppColors.terracotta
                              : AppColors.grey,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$2.toUpperCase(),
                          style: mono(
                            taille: 10,
                            couleur: i == actif
                                ? AppColors.terracotta
                                : AppColors.grey,
                          ),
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
