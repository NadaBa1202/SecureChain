// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get apparence => 'Apparence';

  @override
  String get modeClair => 'Clair';

  @override
  String get modeSombre => 'Sombre';

  @override
  String get accueilQuestion => 'Quel produit vérifions-nous aujourd\'hui ?';

  @override
  String get scanner => 'Scanner un produit';

  @override
  String get derniersScans => 'Derniers scans';

  @override
  String get aucunScan => 'Aucun produit scanné pour l\'instant.';

  @override
  String get espaceActeur => 'Espace acteur';

  @override
  String get navAccueil => 'Accueil';

  @override
  String get navScan => 'Scan';

  @override
  String get navMesScans => 'Mes scans';

  @override
  String get navReglages => 'Réglages';

  @override
  String get scanTitre => 'Scanner un QR produit';

  @override
  String get scanAide =>
      'Pointez la caméra vers le QR code SecureChain pour voir son historique blockchain.';

  @override
  String get saisieManuelle => 'Saisie manuelle';

  @override
  String get codeProduit => 'Code du produit';

  @override
  String get verifier => 'Vérifier le code';

  @override
  String get cameraErreur =>
      'La caméra n\'est pas disponible. Autorisez-la dans les réglages du téléphone, ou saisissez le code à la main.';

  @override
  String get statutAuthentique => 'Authentique';

  @override
  String get statutSuspect => 'Suspect';

  @override
  String get statutInconnu => 'Inconnu';

  @override
  String get origine => 'Origine';

  @override
  String get fabricant => 'Fabricant';

  @override
  String get parcours => 'Registre de la chaîne';

  @override
  String get anomaliesTitre => 'Anomalies trouvées';

  @override
  String get inconnuTexte =>
      'Ce code n\'existe pas dans la blockchain. Méfiez-vous de ce produit.';

  @override
  String get erreurServeur =>
      'Le serveur ne répond pas. Vérifiez la connexion puis réessayez.';

  @override
  String get reessayer => 'Réessayer';

  @override
  String get contact => 'Contact du fabricant';

  @override
  String get appeler => 'Appeler';

  @override
  String get siteWeb => 'Site web';

  @override
  String get poserQuestion => 'Demander à l\'IA';

  @override
  String get rapport => 'Rapport PDF';

  @override
  String get roleFabricant => 'Fabricant';

  @override
  String get roleFournisseur => 'Fournisseur';

  @override
  String get roleTransporteur => 'Transporteur';

  @override
  String get roleDistributeur => 'Distributeur';

  @override
  String get iaTitre => 'Assistant du registre';

  @override
  String get iaAide =>
      'Réponses fondées uniquement sur les étapes enregistrées dans la blockchain.';

  @override
  String get q1 => 'Quelle est l\'origine de ce produit ?';

  @override
  String get q2 => 'Son parcours présente-t-il des anomalies ?';

  @override
  String get q3 => 'Pouvez-vous résumer son historique ?';

  @override
  String get questionChamp =>
      'Question sur l\'origine, les dates ou les acteurs…';

  @override
  String get rapportTitre => 'Rapport de traçabilité';

  @override
  String get rapportPret => 'Le rapport PDF est enregistré sur le téléphone.';

  @override
  String get partager => 'Partager le rapport';

  @override
  String get statut => 'Statut';

  @override
  String get role => 'Rôle';

  @override
  String get acteur => 'Acteur';

  @override
  String get lieu => 'Lieu';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get modifierNote => 'Modifier la note';

  @override
  String get supprimer => 'Supprimer';

  @override
  String get annuler => 'Annuler';

  @override
  String get enregistrer => 'Enregistrer';

  @override
  String get langue => 'Langue de l\'application';

  @override
  String get serveur => 'Serveur';

  @override
  String get modeDemo => 'Mode démo : données de test, sans serveur';

  @override
  String get connexionTitre => 'Connexion acteur';

  @override
  String get connexionAide =>
      'Réservée aux fabricants, fournisseurs, transporteurs et distributeurs.';

  @override
  String get identifiant => 'Identifiant';

  @override
  String get motDePasse => 'Mot de passe';

  @override
  String get seConnecter => 'Se connecter';

  @override
  String get seDeconnecter => 'Se déconnecter';

  @override
  String get creerProduit => 'Créer un produit';

  @override
  String get ajouterEtape => 'Ajouter une étape';

  @override
  String get nomProduit => 'Nom du produit';

  @override
  String get enregistrerBlockchain => 'Enregistrer dans la blockchain';

  @override
  String get produitCree =>
      'Produit enregistré. Imprimez ce QR code et collez-le sur le produit.';

  @override
  String get etapeAjoutee => 'Étape enregistrée dans la blockchain.';

  @override
  String get champObligatoire => 'Champ obligatoire';

  @override
  String bonjour(String nom) {
    return 'Bonjour $nom';
  }

  @override
  String dateChoisie(String date) {
    return 'Date : $date';
  }

  @override
  String get filtreTous => 'Tous';

  @override
  String get verifiesAujourdhui => 'Vérifiés aujourd\'hui';

  @override
  String get cadreQr => 'ALIGNEZ LE QR DANS LE CADRE';

  @override
  String get sansCamera => 'Sans caméra';

  @override
  String get questionsSuggerees => 'Questions suggérées';

  @override
  String get iaNom => 'SecureChain IA · Llama';

  @override
  String get mesScansSousTitre => 'Passeports produits et notes personnelles';

  @override
  String get horsLigne => 'Hors ligne';

  @override
  String get reglagesSousTitre => 'Langue, registre local et accès acteur';

  @override
  String get portail => 'Portail de la chaîne';

  @override
  String get stockage => 'Registre et stockage';

  @override
  String get scansHorsLigne => 'Scans enregistrés';

  @override
  String get reseau => 'Réseau blockchain';

  @override
  String get reseauLocal => 'Ethereum local';

  @override
  String get reseauDemo => 'Mode démo';

  @override
  String get accesChaine => 'Accès chaîne d\'approvisionnement';

  @override
  String get connexionSousTitre =>
      'Connectez-vous avec l\'un des 4 comptes acteurs pour enregistrer des produits ou des étapes.';

  @override
  String get roleActeur => 'Rôle de l\'acteur';

  @override
  String get seConnecterRegistre => 'Se connecter au registre';

  @override
  String get consommateurs =>
      'Les consommateurs n\'ont pas besoin de compte pour scanner ou poser une question.';

  @override
  String get acteurSousTitre =>
      'Enregistrez un produit ou ajoutez une étape au registre Ethereum.';

  @override
  String get enregistrerQr => 'Enregistrer et générer le QR';

  @override
  String get ancre => 'Ancré';

  @override
  String get ancreAide => 'Ancré dans le registre Ethereum local';

  @override
  String get version => 'v1.0 · Android';

  @override
  String nbAnomalies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anomalies',
      one: '1 anomalie',
      zero: '0 anomalie',
    );
    return '$_temp0';
  }

  @override
  String nbVerifies(int n) {
    return '$n vérifiés';
  }

  @override
  String nbEnregistres(int n) {
    return '$n enregistrés';
  }

  @override
  String get anomalieManquante => 'Une étape manque';

  @override
  String get anomalieOrdre => 'Les étapes ne sont pas dans le bon ordre';

  @override
  String get anomalieDate => 'Une étape est datée avant la précédente';
}
