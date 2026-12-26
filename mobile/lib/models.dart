// Les noms des clés JSON (role, actor, place…) sont ceux du serveur de Nada.

// Une étape du parcours, lue dans la blockchain par le serveur.
class Etape {
  final String role; // manufacturer, supplier, transporter ou distributor
  final String acteur;
  final String lieu;
  final String date; // format AAAA-MM-JJ

  Etape({
    required this.role,
    required this.acteur,
    required this.lieu,
    required this.date,
  });

  factory Etape.fromJson(Map<String, dynamic> json) {
    return Etape(
      role: json['role'],
      acteur: json['actor'],
      lieu: json['place'],
      date: json['date'],
    );
  }
}

// La fiche complète renvoyée par GET /products/{code}.
class Produit {
  final String code;
  final String nom;
  final String fabricant;
  final String origine;
  final String statut; // Authentic ou Suspect
  final List<String> anomalies;
  final List<Etape> etapes;
  final String telephone;
  final String site;

  Produit({
    required this.code,
    required this.nom,
    required this.fabricant,
    required this.origine,
    required this.statut,
    required this.anomalies,
    required this.etapes,
    required this.telephone,
    required this.site,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    final contact = json['manufacturer_contact'] ?? {};
    return Produit(
      code: json['code'],
      nom: json['name'],
      fabricant: json['manufacturer'] ?? '',
      origine: json['origin'] ?? '',
      statut: json['status'],
      anomalies: List<String>.from(json['anomalies'] ?? []),
      etapes: (json['steps'] as List).map((e) => Etape.fromJson(e)).toList(),
      telephone: contact['phone'] ?? '',
      site: contact['website'] ?? '',
    );
  }
}

// Une ligne de la table SQLite "scans" (écran Mes scans).
class Scan {
  final int? id;
  final String code;
  final String nom;
  final String statut; // Authentic, Suspect ou Unknown
  final String date;
  final String note;

  Scan({
    this.id,
    required this.code,
    required this.nom,
    required this.statut,
    required this.date,
    required this.note,
  });

  factory Scan.fromMap(Map<String, dynamic> map) {
    return Scan(
      id: map['id'],
      code: map['code'],
      nom: map['nom'],
      statut: map['statut'],
      date: map['date'],
      note: map['note'],
    );
  }
}