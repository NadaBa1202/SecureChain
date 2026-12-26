// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get apparence => 'Appearance';

  @override
  String get modeClair => 'Light';

  @override
  String get modeSombre => 'Dark';

  @override
  String get accueilQuestion => 'Which product are we verifying today?';

  @override
  String get scanner => 'Scan a product';

  @override
  String get derniersScans => 'Recent scans';

  @override
  String get aucunScan => 'No product scanned yet.';

  @override
  String get espaceActeur => 'Actor space';

  @override
  String get navAccueil => 'Home';

  @override
  String get navScan => 'Scan';

  @override
  String get navMesScans => 'My scans';

  @override
  String get navReglages => 'Settings';

  @override
  String get scanTitre => 'Scan product QR';

  @override
  String get scanAide =>
      'Point your camera at the SecureChain seal to inspect its blockchain history.';

  @override
  String get saisieManuelle => 'Manual code entry';

  @override
  String get codeProduit => 'Product code';

  @override
  String get verifier => 'Verify product code';

  @override
  String get cameraErreur =>
      'The camera is not available. Allow it in the phone settings, or type the code by hand.';

  @override
  String get statutAuthentique => 'Authentic';

  @override
  String get statutSuspect => 'Suspect';

  @override
  String get statutInconnu => 'Unknown';

  @override
  String get origine => 'Origin';

  @override
  String get fabricant => 'Manufacturer';

  @override
  String get parcours => 'Supply chain ledger';

  @override
  String get anomaliesTitre => 'Anomalies found';

  @override
  String get inconnuTexte =>
      'This code does not exist in the blockchain. Be careful with this product.';

  @override
  String get erreurServeur =>
      'The server does not respond. Check the connection and try again.';

  @override
  String get reessayer => 'Try again';

  @override
  String get contact => 'Manufacturer contact';

  @override
  String get appeler => 'Call';

  @override
  String get siteWeb => 'Website';

  @override
  String get poserQuestion => 'Ask AI';

  @override
  String get rapport => 'PDF report';

  @override
  String get roleFabricant => 'Manufacturer';

  @override
  String get roleFournisseur => 'Supplier';

  @override
  String get roleTransporteur => 'Carrier';

  @override
  String get roleDistributeur => 'Distributor';

  @override
  String get iaTitre => 'Ledger assistant';

  @override
  String get iaAide =>
      'Answers grounded strictly in recorded blockchain steps.';

  @override
  String get q1 => 'Where does this product come from?';

  @override
  String get q2 => 'Does its journey show any anomalies?';

  @override
  String get q3 => 'Can you summarise its history?';

  @override
  String get questionChamp => 'Ask about origin, dates or actors…';

  @override
  String get rapportTitre => 'Traceability report';

  @override
  String get rapportPret => 'The PDF report is saved on the phone.';

  @override
  String get partager => 'Share the report';

  @override
  String get statut => 'Status';

  @override
  String get role => 'Role';

  @override
  String get acteur => 'Actor';

  @override
  String get lieu => 'Place';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get modifierNote => 'Edit note';

  @override
  String get supprimer => 'Delete';

  @override
  String get annuler => 'Cancel';

  @override
  String get enregistrer => 'Save';

  @override
  String get langue => 'App language';

  @override
  String get serveur => 'Server';

  @override
  String get modeDemo => 'Demo mode: test data, no server';

  @override
  String get connexionTitre => 'Actor ledger sign in';

  @override
  String get connexionAide =>
      'For manufacturers, suppliers, carriers and distributors only.';

  @override
  String get identifiant => 'Username';

  @override
  String get motDePasse => 'Password';

  @override
  String get seConnecter => 'Sign in';

  @override
  String get seDeconnecter => 'Sign out';

  @override
  String get creerProduit => 'Create a product';

  @override
  String get ajouterEtape => 'Add a step';

  @override
  String get nomProduit => 'Product name';

  @override
  String get enregistrerBlockchain => 'Save to the blockchain';

  @override
  String get produitCree =>
      'Product saved. Print this QR code and stick it on the product.';

  @override
  String get etapeAjoutee => 'Step saved to the blockchain.';

  @override
  String get champObligatoire => 'Required field';

  @override
  String bonjour(String nom) {
    return 'Hello $nom';
  }

  @override
  String dateChoisie(String date) {
    return 'Date: $date';
  }

  @override
  String get filtreTous => 'All';

  @override
  String get verifiesAujourdhui => 'Verified today';

  @override
  String get cadreQr => 'ALIGN QR WITHIN FRAME';

  @override
  String get sansCamera => 'No camera';

  @override
  String get questionsSuggerees => 'Suggested questions';

  @override
  String get iaNom => 'SecureChain AI · Llama';

  @override
  String get mesScansSousTitre => 'Saved product passports & personal notes';

  @override
  String get horsLigne => 'Offline ready';

  @override
  String get reglagesSousTitre => 'Language, local ledger & actor access';

  @override
  String get portail => 'Supply chain portal';

  @override
  String get stockage => 'Ledger & storage';

  @override
  String get scansHorsLigne => 'Saved offline scans';

  @override
  String get reseau => 'Blockchain network';

  @override
  String get reseauLocal => 'Local Ethereum';

  @override
  String get reseauDemo => 'Demo mode';

  @override
  String get accesChaine => 'Supply chain access';

  @override
  String get connexionSousTitre =>
      'Sign in with one of the 4 pre-assigned accounts to register products or log checkpoints.';

  @override
  String get roleActeur => 'Select actor role';

  @override
  String get seConnecterRegistre => 'Sign in to ledger';

  @override
  String get consommateurs =>
      'Consumers do not need an account to scan or ask AI questions.';

  @override
  String get acteurSousTitre =>
      'Register new products or record supply chain checkpoints on Ethereum.';

  @override
  String get enregistrerQr => 'Register & generate QR';

  @override
  String get ancre => 'Anchored';

  @override
  String get ancreAide => 'Anchored to local Ethereum ledger';

  @override
  String get version => 'v1.0 · Android';

  @override
  String nbAnomalies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anomalies',
      one: '1 anomaly',
      zero: '0 anomalies',
    );
    return '$_temp0';
  }

  @override
  String nbVerifies(int n) {
    return '$n verified';
  }

  @override
  String nbEnregistres(int n) {
    return '$n stored';
  }

  @override
  String get anomalieManquante => 'A step is missing';

  @override
  String get anomalieOrdre => 'Steps are in the wrong order';

  @override
  String get anomalieDate => 'A step is dated before the previous one';
}
