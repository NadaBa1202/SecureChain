import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';

// Levée quand le code n'existe pas dans la blockchain (statut Unknown).
class ProduitInconnu implements Exception {}

// Levée quand le serveur répond par une erreur.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

// Les routes et les noms JSON sont ceux du serveur FastAPI (en anglais).
class Api {
  // true : fausses données, pour avancer sans le serveur.
  // false : le vrai serveur FastAPI.
  static const bool mock = true;

  // Émulateur Android : 10.0.2.2 = le PC. Vrai téléphone : l'IP du PC.
  static const String baseUrl = 'http://10.0.2.2:8000';

  // Session de l'acteur connecté, gardée en mémoire seulement.
  static String? token;
  static String? role; // manufacturer, supplier, transporter ou distributor
  static String? nom;

  static Future<Produit> getProduit(String code) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 600));
      final json = _fauxProduits[code];
      if (json == null) throw ProduitInconnu();
      return Produit.fromJson(json);
    }
    final reponse = await http
        .get(Uri.parse('$baseUrl/products/$code'))
        .timeout(const Duration(seconds: 15));
    if (reponse.statusCode == 404) throw ProduitInconnu();
    return Produit.fromJson(_lire(reponse));
  }

  static Future<String> poserQuestion(
    String code,
    String question,
    String langue,
  ) async {
    if (mock) {
      await Future.delayed(const Duration(seconds: 1));
      return 'Réponse de test : le serveur IA n\'est pas encore branché. '
          'Votre question était : « $question »';
    }
    final json = await _post('/products/$code/ask', {
      'question': question,
      'lang': langue,
    }, attente: 90);
    return json['answer'];
  }

  static Future<String> texteRapport(String code, String langue) async {
    if (mock) {
      await Future.delayed(const Duration(seconds: 1));
      return 'Texte de test. Le serveur rédigera ici l\'explication du '
          'parcours du produit $code.';
    }
    final reponse = await http
        .get(Uri.parse('$baseUrl/products/$code/report?lang=$langue'))
        .timeout(const Duration(seconds: 90));
    return _lire(reponse)['text'];
  }

  static Future<void> login(String email, String motDePasse) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 600));
      final compte = _fauxComptes[email];
      if (compte == null || motDePasse != 'demo123') {
        throw ApiException('Identifiants incorrects');
      }
      token = 'faux-jeton';
      role = compte.$1;
      nom = compte.$2;
      return;
    }
    final json = await _post('/login', {
      'email': email,
      'password': motDePasse,
    });
    token = json['token'];
    role = json['role'];
    nom = json['name'];
  }

  static Future<void> creerProduit({
    required String code,
    required String nom,
    required String origine,
    required String date,
  }) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 800));
      return;
    }
    await _post('/products', {
      'code': code,
      'name': nom,
      'origin': origine,
      'date': date,
    });
  }

  static Future<void> ajouterEtape({
    required String code,
    required String lieu,
    required String date,
  }) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 800));
      return;
    }
    await _post('/products/$code/steps', {'place': lieu, 'date': date});
  }

  // Envoie un POST en JSON, avec le jeton de l'acteur s'il est connecté.
  static Future<Map<String, dynamic>> _post(
    String chemin,
    Map<String, dynamic> corps, {
    int attente = 15,
  }) async {
    final reponse = await http
        .post(
          Uri.parse('$baseUrl$chemin'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode(corps),
        )
        .timeout(Duration(seconds: attente));
    return _lire(reponse);
  }

  // Décode la réponse, ou lève une erreur avec le message de FastAPI.
  static Map<String, dynamic> _lire(http.Response reponse) {
    final json = jsonDecode(utf8.decode(reponse.bodyBytes));
    if (reponse.statusCode >= 400) {
      throw ApiException('${json['detail'] ?? 'Erreur ${reponse.statusCode}'}');
    }
    return json;
  }

  // Les 4 comptes de démonstration : email -> (rôle, nom de l'acteur)
  static const _fauxComptes = {
    'fabricant@securechain.tn': ('manufacturer', 'Domaine Sfax'),
    'fournisseur@securechain.tn': ('supplier', 'Medina Export'),
    'transporteur@securechain.tn': ('transporter', 'Maghreb Freight'),
    'distributeur@securechain.tn': ('distributor', 'Tunis Gourmet Market'),
  };

  // Fausses fiches, au même format que le serveur.
  static final Map<String, Map<String, dynamic>> _fauxProduits = {
    'P1': {
      'code': 'P1',
      'name': 'Huile d\'olive extra vierge',
      'manufacturer': 'Domaine Sfax',
      'origin': 'Sfax, Tunisie',
      'status': 'Authentic',
      'anomalies': [],
      'contact': {'phone': '+216 74 000 000', 'website': 'https://example.com'},
      'steps': [
        {
          'role': 'manufacturer',
          'actor': 'Domaine Sfax',
          'place': 'Sfax',
          'date': '2026-12-12',
        },
        {
          'role': 'supplier',
          'actor': 'Medina Export',
          'place': 'Sousse',
          'date': '2026-12-14',
        },
        {
          'role': 'transporter',
          'actor': 'Maghreb Freight',
          'place': 'Autoroute A1',
          'date': '2026-12-17',
        },
        {
          'role': 'distributor',
          'actor': 'Tunis Gourmet Market',
          'place': 'Tunis',
          'date': '2026-12-19',
        },
      ],
    },
    'P2': {
      'code': 'P2',
      'name': 'Sérum à l\'huile d\'argan',
      'manufacturer': 'Atlas Argan',
      'origin': 'Agadir, Maroc',
      'status': 'Suspect',
      // Les messages exacts de anomaly_rules.py
      'anomalies': [
        'A step is missing',
        'A step is dated before the previous one',
      ],
      'contact': {'phone': '+212 5 00 00 00 00', 'website': ''},
      'steps': [
        {
          'role': 'manufacturer',
          'actor': 'Atlas Argan',
          'place': 'Agadir',
          'date': '2026-12-10',
        },
        {
          'role': 'transporter',
          'actor': 'TransX',
          'place': 'Tunis',
          'date': '2026-12-08',
        },
      ],
    },
  };
}