import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @apparence.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get apparence;

  /// No description provided for @modeClair.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get modeClair;

  /// No description provided for @modeSombre.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get modeSombre;

  /// No description provided for @accueilQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Quel produit vérifions-nous aujourd\'hui ?'**
  String get accueilQuestion;

  /// No description provided for @scanner.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un produit'**
  String get scanner;

  /// No description provided for @derniersScans.
  ///
  /// In fr, this message translates to:
  /// **'Derniers scans'**
  String get derniersScans;

  /// No description provided for @aucunScan.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit scanné pour l\'instant.'**
  String get aucunScan;

  /// No description provided for @espaceActeur.
  ///
  /// In fr, this message translates to:
  /// **'Espace acteur'**
  String get espaceActeur;

  /// No description provided for @navAccueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navAccueil;

  /// No description provided for @navScan.
  ///
  /// In fr, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navMesScans.
  ///
  /// In fr, this message translates to:
  /// **'Mes scans'**
  String get navMesScans;

  /// No description provided for @navReglages.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navReglages;

  /// No description provided for @scanTitre.
  ///
  /// In fr, this message translates to:
  /// **'Scanner un QR produit'**
  String get scanTitre;

  /// No description provided for @scanAide.
  ///
  /// In fr, this message translates to:
  /// **'Pointez la caméra vers le QR code SecureChain pour voir son historique blockchain.'**
  String get scanAide;

  /// No description provided for @saisieManuelle.
  ///
  /// In fr, this message translates to:
  /// **'Saisie manuelle'**
  String get saisieManuelle;

  /// No description provided for @codeProduit.
  ///
  /// In fr, this message translates to:
  /// **'Code du produit'**
  String get codeProduit;

  /// No description provided for @verifier.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier le code'**
  String get verifier;

  /// No description provided for @cameraErreur.
  ///
  /// In fr, this message translates to:
  /// **'La caméra n\'est pas disponible. Autorisez-la dans les réglages du téléphone, ou saisissez le code à la main.'**
  String get cameraErreur;

  /// No description provided for @statutAuthentique.
  ///
  /// In fr, this message translates to:
  /// **'Authentique'**
  String get statutAuthentique;

  /// No description provided for @statutSuspect.
  ///
  /// In fr, this message translates to:
  /// **'Suspect'**
  String get statutSuspect;

  /// No description provided for @statutInconnu.
  ///
  /// In fr, this message translates to:
  /// **'Inconnu'**
  String get statutInconnu;

  /// No description provided for @origine.
  ///
  /// In fr, this message translates to:
  /// **'Origine'**
  String get origine;

  /// No description provided for @fabricant.
  ///
  /// In fr, this message translates to:
  /// **'Fabricant'**
  String get fabricant;

  /// No description provided for @parcours.
  ///
  /// In fr, this message translates to:
  /// **'Registre de la chaîne'**
  String get parcours;

  /// No description provided for @anomaliesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Anomalies trouvées'**
  String get anomaliesTitre;

  /// No description provided for @inconnuTexte.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'existe pas dans la blockchain. Méfiez-vous de ce produit.'**
  String get inconnuTexte;

  /// No description provided for @erreurServeur.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur ne répond pas. Vérifiez la connexion puis réessayez.'**
  String get erreurServeur;

  /// No description provided for @reessayer.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get reessayer;

  /// No description provided for @contact.
  ///
  /// In fr, this message translates to:
  /// **'Contact du fabricant'**
  String get contact;

  /// No description provided for @appeler.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get appeler;

  /// No description provided for @siteWeb.
  ///
  /// In fr, this message translates to:
  /// **'Site web'**
  String get siteWeb;

  /// No description provided for @poserQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Demander à l\'IA'**
  String get poserQuestion;

  /// No description provided for @rapport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport PDF'**
  String get rapport;

  /// No description provided for @roleFabricant.
  ///
  /// In fr, this message translates to:
  /// **'Fabricant'**
  String get roleFabricant;

  /// No description provided for @roleFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get roleFournisseur;

  /// No description provided for @roleTransporteur.
  ///
  /// In fr, this message translates to:
  /// **'Transporteur'**
  String get roleTransporteur;

  /// No description provided for @roleDistributeur.
  ///
  /// In fr, this message translates to:
  /// **'Distributeur'**
  String get roleDistributeur;

  /// No description provided for @iaTitre.
  ///
  /// In fr, this message translates to:
  /// **'Assistant du registre'**
  String get iaTitre;

  /// No description provided for @iaAide.
  ///
  /// In fr, this message translates to:
  /// **'Réponses fondées uniquement sur les étapes enregistrées dans la blockchain.'**
  String get iaAide;

  /// No description provided for @q1.
  ///
  /// In fr, this message translates to:
  /// **'Quelle est l\'origine de ce produit ?'**
  String get q1;

  /// No description provided for @q2.
  ///
  /// In fr, this message translates to:
  /// **'Son parcours présente-t-il des anomalies ?'**
  String get q2;

  /// No description provided for @q3.
  ///
  /// In fr, this message translates to:
  /// **'Pouvez-vous résumer son historique ?'**
  String get q3;

  /// No description provided for @questionChamp.
  ///
  /// In fr, this message translates to:
  /// **'Question sur l\'origine, les dates ou les acteurs…'**
  String get questionChamp;

  /// No description provided for @rapportTitre.
  ///
  /// In fr, this message translates to:
  /// **'Rapport de traçabilité'**
  String get rapportTitre;

  /// No description provided for @rapportPret.
  ///
  /// In fr, this message translates to:
  /// **'Le rapport PDF est enregistré sur le téléphone.'**
  String get rapportPret;

  /// No description provided for @partager.
  ///
  /// In fr, this message translates to:
  /// **'Partager le rapport'**
  String get partager;

  /// No description provided for @statut.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get statut;

  /// No description provided for @role.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get role;

  /// No description provided for @acteur.
  ///
  /// In fr, this message translates to:
  /// **'Acteur'**
  String get acteur;

  /// No description provided for @lieu.
  ///
  /// In fr, this message translates to:
  /// **'Lieu'**
  String get lieu;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @modifierNote.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la note'**
  String get modifierNote;

  /// No description provided for @supprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get supprimer;

  /// No description provided for @annuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get annuler;

  /// No description provided for @enregistrer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get enregistrer;

  /// No description provided for @langue.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'application'**
  String get langue;

  /// No description provided for @serveur.
  ///
  /// In fr, this message translates to:
  /// **'Serveur'**
  String get serveur;

  /// No description provided for @modeDemo.
  ///
  /// In fr, this message translates to:
  /// **'Mode démo : données de test, sans serveur'**
  String get modeDemo;

  /// No description provided for @connexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connexion acteur'**
  String get connexionTitre;

  /// No description provided for @connexionAide.
  ///
  /// In fr, this message translates to:
  /// **'Réservée aux fabricants, fournisseurs, transporteurs et distributeurs.'**
  String get connexionAide;

  /// No description provided for @identifiant.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get identifiant;

  /// No description provided for @motDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get motDePasse;

  /// No description provided for @seConnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get seConnecter;

  /// No description provided for @seDeconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get seDeconnecter;

  /// No description provided for @creerProduit.
  ///
  /// In fr, this message translates to:
  /// **'Créer un produit'**
  String get creerProduit;

  /// No description provided for @ajouterEtape.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une étape'**
  String get ajouterEtape;

  /// No description provided for @nomProduit.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get nomProduit;

  /// No description provided for @enregistrerBlockchain.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer dans la blockchain'**
  String get enregistrerBlockchain;

  /// No description provided for @produitCree.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré. Imprimez ce QR code et collez-le sur le produit.'**
  String get produitCree;

  /// No description provided for @etapeAjoutee.
  ///
  /// In fr, this message translates to:
  /// **'Étape enregistrée dans la blockchain.'**
  String get etapeAjoutee;

  /// No description provided for @champObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get champObligatoire;

  /// No description provided for @bonjour.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {nom}'**
  String bonjour(String nom);

  /// No description provided for @dateChoisie.
  ///
  /// In fr, this message translates to:
  /// **'Date : {date}'**
  String dateChoisie(String date);

  /// No description provided for @filtreTous.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filtreTous;

  /// No description provided for @verifiesAujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiés aujourd\'hui'**
  String get verifiesAujourdhui;

  /// No description provided for @cadreQr.
  ///
  /// In fr, this message translates to:
  /// **'ALIGNEZ LE QR DANS LE CADRE'**
  String get cadreQr;

  /// No description provided for @sansCamera.
  ///
  /// In fr, this message translates to:
  /// **'Sans caméra'**
  String get sansCamera;

  /// No description provided for @questionsSuggerees.
  ///
  /// In fr, this message translates to:
  /// **'Questions suggérées'**
  String get questionsSuggerees;

  /// No description provided for @iaNom.
  ///
  /// In fr, this message translates to:
  /// **'SecureChain IA · Llama'**
  String get iaNom;

  /// No description provided for @mesScansSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Passeports produits et notes personnelles'**
  String get mesScansSousTitre;

  /// No description provided for @horsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get horsLigne;

  /// No description provided for @reglagesSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Langue, registre local et accès acteur'**
  String get reglagesSousTitre;

  /// No description provided for @portail.
  ///
  /// In fr, this message translates to:
  /// **'Portail de la chaîne'**
  String get portail;

  /// No description provided for @stockage.
  ///
  /// In fr, this message translates to:
  /// **'Registre et stockage'**
  String get stockage;

  /// No description provided for @scansHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Scans enregistrés'**
  String get scansHorsLigne;

  /// No description provided for @reseau.
  ///
  /// In fr, this message translates to:
  /// **'Réseau blockchain'**
  String get reseau;

  /// No description provided for @reseauLocal.
  ///
  /// In fr, this message translates to:
  /// **'Ethereum local'**
  String get reseauLocal;

  /// No description provided for @reseauDemo.
  ///
  /// In fr, this message translates to:
  /// **'Mode démo'**
  String get reseauDemo;

  /// No description provided for @accesChaine.
  ///
  /// In fr, this message translates to:
  /// **'Accès chaîne d\'approvisionnement'**
  String get accesChaine;

  /// No description provided for @connexionSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous avec l\'un des 4 comptes acteurs pour enregistrer des produits ou des étapes.'**
  String get connexionSousTitre;

  /// No description provided for @roleActeur.
  ///
  /// In fr, this message translates to:
  /// **'Rôle de l\'acteur'**
  String get roleActeur;

  /// No description provided for @seConnecterRegistre.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter au registre'**
  String get seConnecterRegistre;

  /// No description provided for @consommateurs.
  ///
  /// In fr, this message translates to:
  /// **'Les consommateurs n\'ont pas besoin de compte pour scanner ou poser une question.'**
  String get consommateurs;

  /// No description provided for @acteurSousTitre.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrez un produit ou ajoutez une étape au registre Ethereum.'**
  String get acteurSousTitre;

  /// No description provided for @enregistrerQr.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer et générer le QR'**
  String get enregistrerQr;

  /// No description provided for @ancre.
  ///
  /// In fr, this message translates to:
  /// **'Ancré'**
  String get ancre;

  /// No description provided for @ancreAide.
  ///
  /// In fr, this message translates to:
  /// **'Ancré dans le registre Ethereum local'**
  String get ancreAide;

  /// No description provided for @version.
  ///
  /// In fr, this message translates to:
  /// **'v1.0 · Android'**
  String get version;

  /// No description provided for @nbAnomalies.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{0 anomalie} =1{1 anomalie} other{{n} anomalies}}'**
  String nbAnomalies(int n);

  /// No description provided for @nbVerifies.
  ///
  /// In fr, this message translates to:
  /// **'{n} vérifiés'**
  String nbVerifies(int n);

  /// No description provided for @nbEnregistres.
  ///
  /// In fr, this message translates to:
  /// **'{n} enregistrés'**
  String nbEnregistres(int n);

  /// No description provided for @anomalieManquante.
  ///
  /// In fr, this message translates to:
  /// **'Une étape manque'**
  String get anomalieManquante;

  /// No description provided for @anomalieOrdre.
  ///
  /// In fr, this message translates to:
  /// **'Les étapes ne sont pas dans le bon ordre'**
  String get anomalieOrdre;

  /// No description provided for @anomalieDate.
  ///
  /// In fr, this message translates to:
  /// **'Une étape est datée avant la précédente'**
  String get anomalieDate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
