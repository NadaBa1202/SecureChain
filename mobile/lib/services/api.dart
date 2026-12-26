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

// Les routes et les noms JSON sont ceux du serveur FastAPI de Nada (en anglais).
class Api {
  // true : fausses données, pour avancer sans le serveur de Nada.
  // false : le vrai serveur FastAPI.
  static const bool mock = false;

  // L'adresse IP du PC sur le Wi-Fi (commande ipconfig) : le téléphone et
  // l'émulateur la joignent tous les deux. Émulateur seul : 'http://10.0.2.2:8000'.
  static const String baseUrl = 'http://192.168.100.8:8000';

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
    final json = _lire(reponse);
    // Le serveur de Nada répond 200 avec "status": "Unknown" pour un code absent.
    if (json['status'] == 'Unknown') throw ProduitInconnu();
    return Produit.fromJson(json);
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
        .get(Uri.parse('$baseUrl/products/$code/report/text?lang=$langue'))
        .timeout(const Duration(seconds: 90));
    return _lire(reponse)['text'];
  }

  // L'identifiant est le nom du rôle : manufacturer, supplier...
  static Future<void> login(String identifiant, String motDePasse) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 600));
      final compte = _fauxComptes[identifiant];
      if (compte == null || motDePasse != 'demo123') {
        throw ApiException('Identifiants incorrects');
      }
      token = 'faux-jeton';
      role = compte.$1;
      nom = compte.$2;
      return;
    }
    final json = await _post('/auth/login', {
      'username': identifiant,
      'password': motDePasse,
    });
    token = json['token'];
    role = json['role'];
    nom = json['name'];
  }

  // Renvoie le code enregistré par le serveur (pour dessiner le QR code).
  static Future<String> creerProduit({
    required String code,
    required String nom,
    required String origine,
    required String date,
  }) async {
    if (mock) {
      await Future.delayed(const Duration(milliseconds: 800));
      return code;
    }
    final json = await _post('/products', {
      'code': code,
      'name': nom,
      'origin': origine,
      'place': origine, // lieu de la première étape (celle du fabricant)
      'date': date,
    });
    return json['code'];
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

  // Les 4 comptes de démonstration : identifiant -> (rôle, nom de l'acteur)
  static const _fauxComptes = {
    'manufacturer': ('manufacturer', 'Domaine Sfax'),
    'supplier': ('supplier', 'Medina Export'),
    'transporter': ('transporter', 'Maghreb Freight'),
    'distributor': ('distributor', 'Tunis Gourmet Market'),
  };

  // Fausses fiches, au même format que le serveur de Nada.
  static final Map<String, Map<String, dynamic>> _fauxProduits = {
    'P1': {
      'code': 'P1',
      'name': 'Huile d\'olive extra vierge',
      'manufacturer': 'Domaine Sfax',
      'origin': 'Sfax, Tunisie',
      'status': 'Authentic',
      'anomalies': [],
      'manufacturer_contact': {
        'phone': '+216 74 000 000',
        'website': 'https://example.com',
      },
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
      'manufacturer_contact': {'phone': '+212 5 00 00 00 00', 'website': ''},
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