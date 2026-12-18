import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Market Mate'**
  String get appTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen bei Market Mate'**
  String get loginWelcome;

  /// No description provided for @emailLabel.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get passwordLabel;

  /// No description provided for @loginEmailRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib deine E-Mail ein'**
  String get loginEmailRequired;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib eine gültige E-Mail ein'**
  String get loginEmailInvalid;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib dein Passwort ein'**
  String get loginPasswordRequired;

  /// No description provided for @loginButton.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Konto? Jetzt registrieren'**
  String get loginNoAccount;

  /// No description provided for @loginForgotPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get loginForgotPassword;

  /// No description provided for @signInWithApple.
  ///
  /// In de, this message translates to:
  /// **'Mit Apple anmelden'**
  String get signInWithApple;

  /// No description provided for @registerTitle.
  ///
  /// In de, this message translates to:
  /// **'Registrieren'**
  String get registerTitle;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Passwort (mind. 6 Zeichen)'**
  String get registerPasswordLabel;

  /// No description provided for @registerButton.
  ///
  /// In de, this message translates to:
  /// **'Konto erstellen'**
  String get registerButton;

  /// No description provided for @forgotTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen'**
  String get forgotTitle;

  /// No description provided for @forgotIntro.
  ///
  /// In de, this message translates to:
  /// **'Gib deine E-Mail ein – wir schicken dir einen Link zum Zurücksetzen.'**
  String get forgotIntro;

  /// No description provided for @forgotSent.
  ///
  /// In de, this message translates to:
  /// **'E-Mail zum Zurücksetzen wurde gesendet.'**
  String get forgotSent;

  /// No description provided for @forgotButton.
  ///
  /// In de, this message translates to:
  /// **'Link senden'**
  String get forgotButton;

  /// No description provided for @profileSetupTitle.
  ///
  /// In de, this message translates to:
  /// **'Profil einrichten'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupIntro.
  ///
  /// In de, this message translates to:
  /// **'Willkommen! Wie sollen dich deine Freunde im Team sehen?'**
  String get profileSetupIntro;

  /// No description provided for @nameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @chooseAvatar.
  ///
  /// In de, this message translates to:
  /// **'Wähle einen Avatar'**
  String get chooseAvatar;

  /// No description provided for @profileSetupMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Namen ein und wähle einen Avatar.'**
  String get profileSetupMissing;

  /// No description provided for @saveFailed.
  ///
  /// In de, this message translates to:
  /// **'Speichern fehlgeschlagen: {error}'**
  String saveFailed(Object error);

  /// No description provided for @profileSetupStart.
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get profileSetupStart;

  /// No description provided for @profileLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Dein Profil konnte nicht geladen werden.\n{error}'**
  String profileLoadFailed(Object error);

  /// No description provided for @signInFailedWithError.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung fehlgeschlagen.\n{error}'**
  String signInFailedWithError(Object error);

  /// No description provided for @unknownUser.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get unknownUser;

  /// No description provided for @menuProfile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get menuProfile;

  /// No description provided for @menuSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get menuSettings;

  /// No description provided for @menuAdmin.
  ///
  /// In de, this message translates to:
  /// **'Admin'**
  String get menuAdmin;

  /// No description provided for @menuSignOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get menuSignOut;

  /// No description provided for @navInfo.
  ///
  /// In de, this message translates to:
  /// **'Infos'**
  String get navInfo;

  /// No description provided for @navMap.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get navMap;

  /// No description provided for @navTeam.
  ///
  /// In de, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// No description provided for @authErrorGeneric.
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen. Bitte versuche es erneut.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In de, this message translates to:
  /// **'Diese E-Mail-Adresse ist ungültig.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In de, this message translates to:
  /// **'Dieses Konto wurde deaktiviert.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In de, this message translates to:
  /// **'E-Mail oder Passwort ist falsch.'**
  String get authErrorWrongCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In de, this message translates to:
  /// **'Für diese E-Mail gibt es schon ein Konto. Melde dich an.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist zu schwach – bitte mindestens 6 Zeichen.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Bitte warte kurz.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In de, this message translates to:
  /// **'Keine Internetverbindung.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorOtherCredential.
  ///
  /// In de, this message translates to:
  /// **'Für diese E-Mail gibt es schon ein Konto mit Passwort. Melde dich damit an.'**
  String get authErrorOtherCredential;

  /// No description provided for @authErrorFallback.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung fehlgeschlagen.'**
  String get authErrorFallback;

  /// No description provided for @pageOpenFailed.
  ///
  /// In de, this message translates to:
  /// **'Seite konnte nicht geöffnet werden.'**
  String get pageOpenFailed;

  /// No description provided for @locationAllowed.
  ///
  /// In de, this message translates to:
  /// **'Erlaubt, während die App genutzt wird'**
  String get locationAllowed;

  /// No description provided for @locationNotYet.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht erlaubt'**
  String get locationNotYet;

  /// No description provided for @locationDenied.
  ///
  /// In de, this message translates to:
  /// **'Nicht erlaubt – in den iOS-Einstellungen änderbar'**
  String get locationDenied;

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'Wie auf dem Gerät'**
  String get languageSystem;

  /// No description provided for @languageGerman.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageEnglish.
  ///
  /// In de, this message translates to:
  /// **'English (Englisch)'**
  String get languageEnglish;

  /// No description provided for @settingsPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get settingsPrivacy;

  /// No description provided for @settingsLocation.
  ///
  /// In de, this message translates to:
  /// **'Standort'**
  String get settingsLocation;

  /// No description provided for @settingsLocationInfo.
  ///
  /// In de, this message translates to:
  /// **'{status}\nZeigt deine Position auf der Marktkarte. Der Standort wird nicht gespeichert.'**
  String settingsLocationInfo(Object status);

  /// No description provided for @privacyPolicy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutzerklärung'**
  String get privacyPolicy;

  /// No description provided for @imprint.
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get imprint;

  /// No description provided for @settingsAccount.
  ///
  /// In de, this message translates to:
  /// **'Konto'**
  String get settingsAccount;

  /// No description provided for @editProfile.
  ///
  /// In de, this message translates to:
  /// **'Profil bearbeiten'**
  String get editProfile;

  /// No description provided for @appVersion.
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String appVersion(Object version);

  /// No description provided for @profileSaved.
  ///
  /// In de, this message translates to:
  /// **'Profil gespeichert.'**
  String get profileSaved;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountText.
  ///
  /// In de, this message translates to:
  /// **'Dein Profil, deine Favoriten und deine Teammitgliedschaften werden gelöscht. Das lässt sich nicht rückgängig machen.'**
  String get deleteAccountText;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @deleteForever.
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In de, this message translates to:
  /// **'Dein Konto wurde gelöscht.'**
  String get accountDeleted;

  /// No description provided for @reauthTitle.
  ///
  /// In de, this message translates to:
  /// **'Bitte erneut anmelden'**
  String get reauthTitle;

  /// No description provided for @reauthText.
  ///
  /// In de, this message translates to:
  /// **'Aus Sicherheitsgründen musst du dich kurz neu anmelden. Lösche das Konto danach bitte noch einmal.'**
  String get reauthText;

  /// No description provided for @ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @deleteFailed.
  ///
  /// In de, this message translates to:
  /// **'Löschen fehlgeschlagen: {error}'**
  String deleteFailed(Object error);

  /// No description provided for @profileTitle.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @changeAvatar.
  ///
  /// In de, this message translates to:
  /// **'Avatar ändern'**
  String get changeAvatar;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @signOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get deleteAccount;

  /// No description provided for @catGluehwein.
  ///
  /// In de, this message translates to:
  /// **'Glühwein & Heißgetränke'**
  String get catGluehwein;

  /// No description provided for @catFoodSavory.
  ///
  /// In de, this message translates to:
  /// **'Herzhaftes'**
  String get catFoodSavory;

  /// No description provided for @catFoodSweet.
  ///
  /// In de, this message translates to:
  /// **'Süßes & Gebäck'**
  String get catFoodSweet;

  /// No description provided for @catCrafts.
  ///
  /// In de, this message translates to:
  /// **'Handwerk & Geschenke'**
  String get catCrafts;

  /// No description provided for @catDecoration.
  ///
  /// In de, this message translates to:
  /// **'Weihnachtsdeko'**
  String get catDecoration;

  /// No description provided for @catKids.
  ///
  /// In de, this message translates to:
  /// **'Für Kinder'**
  String get catKids;

  /// No description provided for @catStage.
  ///
  /// In de, this message translates to:
  /// **'Bühne & Programm'**
  String get catStage;

  /// No description provided for @catService.
  ///
  /// In de, this message translates to:
  /// **'Service'**
  String get catService;

  /// No description provided for @catOther.
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get catOther;

  /// No description provided for @postTypeNews.
  ///
  /// In de, this message translates to:
  /// **'Neuigkeit'**
  String get postTypeNews;

  /// No description provided for @postTypeOpening.
  ///
  /// In de, this message translates to:
  /// **'Eröffnung'**
  String get postTypeOpening;

  /// No description provided for @postTypeTip.
  ///
  /// In de, this message translates to:
  /// **'Tipp'**
  String get postTypeTip;

  /// No description provided for @postTypeEvent.
  ///
  /// In de, this message translates to:
  /// **'Programm'**
  String get postTypeEvent;

  /// No description provided for @favoriteRemove.
  ///
  /// In de, this message translates to:
  /// **'Aus Favoriten entfernen'**
  String get favoriteRemove;

  /// No description provided for @favoriteAdd.
  ///
  /// In de, this message translates to:
  /// **'Merken'**
  String get favoriteAdd;

  /// No description provided for @infoDates.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum'**
  String get infoDates;

  /// No description provided for @infoOpeningHours.
  ///
  /// In de, this message translates to:
  /// **'Öffnungszeiten'**
  String get infoOpeningHours;

  /// No description provided for @infoEntry.
  ///
  /// In de, this message translates to:
  /// **'Eintritt'**
  String get infoEntry;

  /// No description provided for @infoOrganizer.
  ///
  /// In de, this message translates to:
  /// **'Veranstalter'**
  String get infoOrganizer;

  /// No description provided for @infoStands.
  ///
  /// In de, this message translates to:
  /// **'Stände'**
  String get infoStands;

  /// No description provided for @infoAbout.
  ///
  /// In de, this message translates to:
  /// **'Über den Markt'**
  String get infoAbout;

  /// No description provided for @infoTip.
  ///
  /// In de, this message translates to:
  /// **'Unser Tipp'**
  String get infoTip;

  /// No description provided for @joinFailed.
  ///
  /// In de, this message translates to:
  /// **'Beitreten fehlgeschlagen: {error}'**
  String joinFailed(Object error);

  /// No description provided for @toMarketMap.
  ///
  /// In de, this message translates to:
  /// **'Zur Marktkarte'**
  String get toMarketMap;

  /// No description provided for @planLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Lageplan konnte nicht geladen werden.'**
  String get planLoadFailed;

  /// No description provided for @standsLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Stände konnten nicht geladen werden.'**
  String get standsLoadFailed;

  /// No description provided for @standSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Stand suchen, z. B. Crêpes'**
  String get standSearchHint;

  /// No description provided for @planHide.
  ///
  /// In de, this message translates to:
  /// **'Lageplan ausblenden'**
  String get planHide;

  /// No description provided for @planShow.
  ///
  /// In de, this message translates to:
  /// **'Lageplan einblenden'**
  String get planShow;

  /// No description provided for @showWholeMarket.
  ///
  /// In de, this message translates to:
  /// **'Ganzen Markt zeigen'**
  String get showWholeMarket;

  /// No description provided for @standsPullUp.
  ///
  /// In de, this message translates to:
  /// **'{count} Stände – nach oben ziehen für die Liste'**
  String standsPullUp(int count);

  /// No description provided for @standsFiltered.
  ///
  /// In de, this message translates to:
  /// **'{visible} von {total} Ständen'**
  String standsFiltered(int visible, int total);

  /// No description provided for @noStandMatches.
  ///
  /// In de, this message translates to:
  /// **'Kein Stand passt zur Suche.'**
  String get noStandMatches;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @teamLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Team konnte nicht geladen werden.\n{error}'**
  String teamLoadFailed(Object error);

  /// No description provided for @teamCreateTitle.
  ///
  /// In de, this message translates to:
  /// **'Team gründen'**
  String get teamCreateTitle;

  /// No description provided for @teamNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Teamname'**
  String get teamNameLabel;

  /// No description provided for @teamNameHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Glühwein-Crew'**
  String get teamNameHint;

  /// No description provided for @teamCreateAction.
  ///
  /// In de, this message translates to:
  /// **'Gründen'**
  String get teamCreateAction;

  /// No description provided for @teamCreateFailed.
  ///
  /// In de, this message translates to:
  /// **'Team konnte nicht gegründet werden: {error}'**
  String teamCreateFailed(Object error);

  /// No description provided for @teamJoinTitle.
  ///
  /// In de, this message translates to:
  /// **'Team beitreten'**
  String get teamJoinTitle;

  /// No description provided for @teamCodeLabel.
  ///
  /// In de, this message translates to:
  /// **'Team-Code'**
  String get teamCodeLabel;

  /// No description provided for @teamCodeHint.
  ///
  /// In de, this message translates to:
  /// **'6 Zeichen, z. B. K7Q2XM'**
  String get teamCodeHint;

  /// No description provided for @teamJoinAction.
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get teamJoinAction;

  /// No description provided for @teamWelcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen im Team „{name}“!'**
  String teamWelcome(Object name);

  /// No description provided for @teamNotFound.
  ///
  /// In de, this message translates to:
  /// **'Kein Team mit diesem Code gefunden.'**
  String get teamNotFound;

  /// No description provided for @teamOtherMarket.
  ///
  /// In de, this message translates to:
  /// **'Dieses Team gehört zu einem anderen Markt.'**
  String get teamOtherMarket;

  /// No description provided for @teamIntroTitle.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsam über den Markt'**
  String get teamIntroTitle;

  /// No description provided for @teamIntroText.
  ///
  /// In de, this message translates to:
  /// **'Gründe ein Team und teile den Code mit deinen Freunden – oder tritt mit einem Code bei.'**
  String get teamIntroText;

  /// No description provided for @teamJoinWithCode.
  ///
  /// In de, this message translates to:
  /// **'Mit Code beitreten'**
  String get teamJoinWithCode;

  /// No description provided for @teamLeaveTitle.
  ///
  /// In de, this message translates to:
  /// **'Team verlassen?'**
  String get teamLeaveTitle;

  /// No description provided for @teamLeaveLast.
  ///
  /// In de, this message translates to:
  /// **'Du bist das letzte Mitglied – das Team wird dann gelöscht.'**
  String get teamLeaveLast;

  /// No description provided for @teamLeaveRejoin.
  ///
  /// In de, this message translates to:
  /// **'Du kannst später mit dem Code wieder beitreten.'**
  String get teamLeaveRejoin;

  /// No description provided for @teamLeaveAction.
  ///
  /// In de, this message translates to:
  /// **'Verlassen'**
  String get teamLeaveAction;

  /// No description provided for @teamLeaveFailed.
  ///
  /// In de, this message translates to:
  /// **'Verlassen fehlgeschlagen: {error}'**
  String teamLeaveFailed(Object error);

  /// No description provided for @teamCopyCode.
  ///
  /// In de, this message translates to:
  /// **'Code kopieren'**
  String get teamCopyCode;

  /// No description provided for @teamCodeCopied.
  ///
  /// In de, this message translates to:
  /// **'Code kopiert – schick ihn deinen Freunden.'**
  String get teamCodeCopied;

  /// No description provided for @teamMembers.
  ///
  /// In de, this message translates to:
  /// **'Mitglieder ({count})'**
  String teamMembers(int count);

  /// No description provided for @teamMembersLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Mitglieder konnten nicht geladen werden: {error}'**
  String teamMembersLoadFailed(Object error);

  /// No description provided for @teamMemberYou.
  ///
  /// In de, this message translates to:
  /// **'{name} (du)'**
  String teamMemberYou(Object name);

  /// No description provided for @teamFounder.
  ///
  /// In de, this message translates to:
  /// **'Gründer'**
  String get teamFounder;

  /// No description provided for @teamShareLocation.
  ///
  /// In de, this message translates to:
  /// **'Standort mit dem Team teilen'**
  String get teamShareLocation;

  /// No description provided for @comingSoon.
  ///
  /// In de, this message translates to:
  /// **'Kommt bald'**
  String get comingSoon;

  /// No description provided for @teamLeave.
  ///
  /// In de, this message translates to:
  /// **'Team verlassen'**
  String get teamLeave;

  /// No description provided for @bannerToday.
  ///
  /// In de, this message translates to:
  /// **'Heute: {label}'**
  String bannerToday(Object label);

  /// No description provided for @bannerTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Morgen: {label}'**
  String bannerTomorrow(Object label);

  /// No description provided for @bannerMilestoneOn.
  ///
  /// In de, this message translates to:
  /// **'{label} am {date}'**
  String bannerMilestoneOn(Object label, DateTime date);

  /// No description provided for @countdownToday.
  ///
  /// In de, this message translates to:
  /// **'Heute ist {label}'**
  String countdownToday(Object label);

  /// No description provided for @countdownTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Morgen ist {label}'**
  String countdownTomorrow(Object label);

  /// No description provided for @countdownDays.
  ///
  /// In de, this message translates to:
  /// **'Tage bis {label}'**
  String countdownDays(Object label);

  /// No description provided for @statusOver.
  ///
  /// In de, this message translates to:
  /// **'Vorbei'**
  String get statusOver;

  /// No description provided for @statusOpensToday.
  ///
  /// In de, this message translates to:
  /// **'Öffnet heute'**
  String get statusOpensToday;

  /// No description provided for @statusOpensTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Öffnet morgen'**
  String get statusOpensTomorrow;

  /// No description provided for @statusOpensInDays.
  ///
  /// In de, this message translates to:
  /// **'Öffnet in {days} Tagen'**
  String statusOpensInDays(int days);

  /// No description provided for @statusFrom.
  ///
  /// In de, this message translates to:
  /// **'Ab {date}'**
  String statusFrom(DateTime date);

  /// No description provided for @statusLastDay.
  ///
  /// In de, this message translates to:
  /// **'Letzter Tag'**
  String get statusLastDay;

  /// No description provided for @statusUntilTomorrow.
  ///
  /// In de, this message translates to:
  /// **'Läuft · noch bis morgen'**
  String get statusUntilTomorrow;

  /// No description provided for @statusDaysLeft.
  ///
  /// In de, this message translates to:
  /// **'Läuft · noch {days} Tage'**
  String statusDaysLeft(int days);

  /// No description provided for @newsOpensToday.
  ///
  /// In de, this message translates to:
  /// **'{name} öffnet heute'**
  String newsOpensToday(Object name);

  /// No description provided for @newsOpensSoon.
  ///
  /// In de, this message translates to:
  /// **'{name} öffnet bald'**
  String newsOpensSoon(Object name);

  /// No description provided for @newsLastDays.
  ///
  /// In de, this message translates to:
  /// **'Letzte Chance: {name}'**
  String newsLastDays(Object name);

  /// No description provided for @newsIsNew.
  ///
  /// In de, this message translates to:
  /// **'Neu in Market Mate: {name}'**
  String newsIsNew(Object name);

  /// No description provided for @relToday.
  ///
  /// In de, this message translates to:
  /// **'heute'**
  String get relToday;

  /// No description provided for @relYesterday.
  ///
  /// In de, this message translates to:
  /// **'gestern'**
  String get relYesterday;

  /// No description provided for @relDaysAgo.
  ///
  /// In de, this message translates to:
  /// **'vor {days} Tagen'**
  String relDaysAgo(int days);

  /// No description provided for @pillFavorite.
  ///
  /// In de, this message translates to:
  /// **'Favorit'**
  String get pillFavorite;

  /// No description provided for @standsCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Stände'**
  String standsCount(int count);

  /// No description provided for @toMarket.
  ///
  /// In de, this message translates to:
  /// **'Zum Markt'**
  String get toMarket;

  /// No description provided for @readMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr erfahren'**
  String get readMore;

  /// No description provided for @marketsLoadFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Märkte konnten nicht geladen werden.'**
  String get marketsLoadFailed;

  /// No description provided for @homeFavorites.
  ///
  /// In de, this message translates to:
  /// **'Deine Favoriten'**
  String get homeFavorites;

  /// No description provided for @homeNews.
  ///
  /// In de, this message translates to:
  /// **'Neuigkeiten'**
  String get homeNews;

  /// No description provided for @noMarkets.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Märkte vorhanden.'**
  String get noMarkets;

  /// No description provided for @demoBadge.
  ///
  /// In de, this message translates to:
  /// **'Beispiel'**
  String get demoBadge;

  /// No description provided for @noMarketsHint.
  ///
  /// In de, this message translates to:
  /// **'Sobald ein Markt angelegt ist, findest du ihn hier.'**
  String get noMarketsHint;

  /// No description provided for @homeRunning.
  ///
  /// In de, this message translates to:
  /// **'Läuft gerade'**
  String get homeRunning;

  /// No description provided for @homeUpcoming.
  ///
  /// In de, this message translates to:
  /// **'Demnächst'**
  String get homeUpcoming;

  /// No description provided for @homePast.
  ///
  /// In de, this message translates to:
  /// **'Vergangene Märkte'**
  String get homePast;

  /// No description provided for @appleSignInFailed.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung mit Apple fehlgeschlagen. Bitte versuche es erneut.'**
  String get appleSignInFailed;

  /// No description provided for @marketOpenUntil.
  ///
  /// In de, this message translates to:
  /// **'Geöffnet · bis {time} Uhr'**
  String marketOpenUntil(String time);

  /// No description provided for @marketOpensAt.
  ///
  /// In de, this message translates to:
  /// **'Öffnet heute um {time} Uhr'**
  String marketOpensAt(String time);

  /// No description provided for @marketClosedToday.
  ///
  /// In de, this message translates to:
  /// **'Heute geschlossen'**
  String get marketClosedToday;

  /// No description provided for @marketBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Übersicht'**
  String get marketBack;

  /// No description provided for @marketInfoAction.
  ///
  /// In de, this message translates to:
  /// **'Infos'**
  String get marketInfoAction;

  /// No description provided for @marketTeamAction.
  ///
  /// In de, this message translates to:
  /// **'Team'**
  String get marketTeamAction;

  /// No description provided for @marketMapAction.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get marketMapAction;

  /// No description provided for @standOffer.
  ///
  /// In de, this message translates to:
  /// **'Angebot'**
  String get standOffer;

  /// No description provided for @standPromotion.
  ///
  /// In de, this message translates to:
  /// **'Aktion'**
  String get standPromotion;

  /// No description provided for @standCopyMeet.
  ///
  /// In de, this message translates to:
  /// **'Als Treffpunkt kopieren'**
  String get standCopyMeet;

  /// No description provided for @standMeetText.
  ///
  /// In de, this message translates to:
  /// **'Treffpunkt: Stand „{stand}“ – {market}. Wer ist dabei?'**
  String standMeetText(String stand, String market);

  /// No description provided for @standMeetCopied.
  ///
  /// In de, this message translates to:
  /// **'Kopiert – füge es in euren Gruppenchat ein.'**
  String get standMeetCopied;

  /// No description provided for @standShowOnMap.
  ///
  /// In de, this message translates to:
  /// **'Auf der Karte zeigen'**
  String get standShowOnMap;

  /// No description provided for @standNoDetails.
  ///
  /// In de, this message translates to:
  /// **'Für diesen Stand gibt es noch keine weiteren Angaben.'**
  String get standNoDetails;

  /// No description provided for @homeHeadline.
  ///
  /// In de, this message translates to:
  /// **'Wohin heute?'**
  String get homeHeadline;

  /// No description provided for @homeGreeting.
  ///
  /// In de, this message translates to:
  /// **'Hallo {name}'**
  String homeGreeting(String name);

  /// No description provided for @marketSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Markt suchen'**
  String get marketSearchHint;

  /// No description provided for @marketSearchNone.
  ///
  /// In de, this message translates to:
  /// **'Kein Markt gefunden. Versuch’s mit einem anderen Namen.'**
  String get marketSearchNone;

  /// No description provided for @homeSearchResults.
  ///
  /// In de, this message translates to:
  /// **'Treffer'**
  String get homeSearchResults;

  /// No description provided for @onbSkip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get onbStart;

  /// No description provided for @onb1Title.
  ///
  /// In de, this message translates to:
  /// **'Alle Stände auf einer Karte'**
  String get onb1Title;

  /// No description provided for @onb1Text.
  ///
  /// In de, this message translates to:
  /// **'Vom Weihnachtsmarkt bis zum Weinfest: Du siehst sofort, was wo steht.'**
  String get onb1Text;

  /// No description provided for @onb2Title.
  ///
  /// In de, this message translates to:
  /// **'Finden statt suchen'**
  String get onb2Title;

  /// No description provided for @onb2Text.
  ///
  /// In de, this message translates to:
  /// **'Wo gibt’s hier Crêpes? Such nach Ständen, filtere nach Kategorie und merk dir Favoriten.'**
  String get onb2Text;

  /// No description provided for @onb3Title.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsam über den Markt'**
  String get onb3Title;

  /// No description provided for @onb3Text.
  ///
  /// In de, this message translates to:
  /// **'Gründe ein Team, teile den Code mit Freunden und verabredet euch am Lieblingsstand.'**
  String get onb3Text;

  /// No description provided for @teamInviteCopy.
  ///
  /// In de, this message translates to:
  /// **'Einladung kopieren'**
  String get teamInviteCopy;

  /// No description provided for @teamInviteText.
  ///
  /// In de, this message translates to:
  /// **'Komm in mein Team „{team}“ ({market})! Gib in Market Mate diesen Code ein: {code}'**
  String teamInviteText(String team, String market, String code);

  /// No description provided for @teamInviteCopied.
  ///
  /// In de, this message translates to:
  /// **'Einladung kopiert – schick sie deinen Freunden.'**
  String get teamInviteCopied;

  /// No description provided for @teamRenewCode.
  ///
  /// In de, this message translates to:
  /// **'Neuen Code erzeugen'**
  String get teamRenewCode;

  /// No description provided for @teamRenewCodeText.
  ///
  /// In de, this message translates to:
  /// **'Der alte Code funktioniert danach nicht mehr. Wer schon im Team ist, bleibt drin.'**
  String get teamRenewCodeText;

  /// No description provided for @teamCodeRenewed.
  ///
  /// In de, this message translates to:
  /// **'Neuer Code ist aktiv.'**
  String get teamCodeRenewed;

  /// No description provided for @teamRenewFailed.
  ///
  /// In de, this message translates to:
  /// **'Code konnte nicht erneuert werden: {error}'**
  String teamRenewFailed(String error);

  /// No description provided for @teamCodeHow.
  ///
  /// In de, this message translates to:
  /// **'Freunde geben diesen Code unter „Team“ bei „Mit Code beitreten“ ein.'**
  String get teamCodeHow;

  /// No description provided for @navGuide.
  ///
  /// In de, this message translates to:
  /// **'Hinführen'**
  String get navGuide;

  /// No description provided for @navTo.
  ///
  /// In de, this message translates to:
  /// **'Zu {name}'**
  String navTo(String name);

  /// No description provided for @navDirection0.
  ///
  /// In de, this message translates to:
  /// **'nach Norden'**
  String get navDirection0;

  /// No description provided for @navDirection1.
  ///
  /// In de, this message translates to:
  /// **'nach Nordosten'**
  String get navDirection1;

  /// No description provided for @navDirection2.
  ///
  /// In de, this message translates to:
  /// **'nach Osten'**
  String get navDirection2;

  /// No description provided for @navDirection3.
  ///
  /// In de, this message translates to:
  /// **'nach Südosten'**
  String get navDirection3;

  /// No description provided for @navDirection4.
  ///
  /// In de, this message translates to:
  /// **'nach Süden'**
  String get navDirection4;

  /// No description provided for @navDirection5.
  ///
  /// In de, this message translates to:
  /// **'nach Südwesten'**
  String get navDirection5;

  /// No description provided for @navDirection6.
  ///
  /// In de, this message translates to:
  /// **'nach Westen'**
  String get navDirection6;

  /// No description provided for @navDirection7.
  ///
  /// In de, this message translates to:
  /// **'nach Nordwesten'**
  String get navDirection7;

  /// No description provided for @navDistance.
  ///
  /// In de, this message translates to:
  /// **'{distance} {direction}'**
  String navDistance(String distance, String direction);

  /// No description provided for @navArrived.
  ///
  /// In de, this message translates to:
  /// **'Du bist da!'**
  String get navArrived;

  /// No description provided for @navWaitingForLocation.
  ///
  /// In de, this message translates to:
  /// **'Suche deinen Standort …'**
  String get navWaitingForLocation;

  /// No description provided for @navStop.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get navStop;

  /// No description provided for @navOpenMaps.
  ///
  /// In de, this message translates to:
  /// **'In Apple Karten öffnen'**
  String get navOpenMaps;

  /// No description provided for @locationServicesOff.
  ///
  /// In de, this message translates to:
  /// **'Ortungsdienste sind aus. Schalte sie in den Einstellungen ein.'**
  String get locationServicesOff;

  /// No description provided for @locationNotAllowed.
  ///
  /// In de, this message translates to:
  /// **'Market Mate darf deinen Standort nicht nutzen. Du kannst das in den Einstellungen ändern.'**
  String get locationNotAllowed;

  /// No description provided for @openSystemSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get openSystemSettings;

  /// No description provided for @teamShareLocationOn.
  ///
  /// In de, this message translates to:
  /// **'Standort mit dem Team teilen'**
  String get teamShareLocationOn;

  /// No description provided for @teamShareLocationHint.
  ///
  /// In de, this message translates to:
  /// **'Dein Team sieht dich auf der Marktkarte, auch wenn die App im Hintergrund läuft oder das Handy gesperrt ist – höchstens 4 Stunden. Dein iPhone zeigt dir dabei den blauen Standort-Hinweis.'**
  String get teamShareLocationHint;

  /// No description provided for @teamShareLocationActive.
  ///
  /// In de, this message translates to:
  /// **'Geteilt bis {time} Uhr'**
  String teamShareLocationActive(String time);

  /// No description provided for @teamFriendsOnMap.
  ///
  /// In de, this message translates to:
  /// **'{count} aus deinem Team auf der Karte'**
  String teamFriendsOnMap(String count);

  /// No description provided for @teamFriendSeen.
  ///
  /// In de, this message translates to:
  /// **'vor {minutes} Min.'**
  String teamFriendSeen(String minutes);

  /// No description provided for @teamFriendSeenNow.
  ///
  /// In de, this message translates to:
  /// **'gerade eben'**
  String get teamFriendSeenNow;

  /// No description provided for @teamFriendHint.
  ///
  /// In de, this message translates to:
  /// **'Teilt seinen Standort mit eurem Team'**
  String get teamFriendHint;

  /// No description provided for @teamShareFailed.
  ///
  /// In de, this message translates to:
  /// **'Standort konnte nicht geteilt werden: {error}'**
  String teamShareFailed(String error);

  /// No description provided for @teamInviteShare.
  ///
  /// In de, this message translates to:
  /// **'Freunde einladen'**
  String get teamInviteShare;

  /// No description provided for @teamInviteShareSubject.
  ///
  /// In de, this message translates to:
  /// **'Komm in mein Team bei Market Mate'**
  String get teamInviteShareSubject;

  /// No description provided for @inviteJoinTitle.
  ///
  /// In de, this message translates to:
  /// **'Einladung ins Team'**
  String get inviteJoinTitle;

  /// No description provided for @inviteJoinText.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du dem Team „{team}“ auf dem {market} beitreten?'**
  String inviteJoinText(String team, String market);

  /// No description provided for @inviteJoinAction.
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get inviteJoinAction;

  /// No description provided for @inviteNotFound.
  ///
  /// In de, this message translates to:
  /// **'Diese Einladung ist nicht mehr gültig. Frag nach einem neuen Link.'**
  String get inviteNotFound;

  /// No description provided for @inviteAlreadyMember.
  ///
  /// In de, this message translates to:
  /// **'Du bist schon in diesem Team.'**
  String get inviteAlreadyMember;

  /// No description provided for @inviteOtherTeam.
  ///
  /// In de, this message translates to:
  /// **'Du bist auf diesem Markt schon in einem anderen Team. Verlass es zuerst.'**
  String get inviteOtherTeam;

  /// No description provided for @imageOpen.
  ///
  /// In de, this message translates to:
  /// **'Bild vergrößern'**
  String get imageOpen;

  /// No description provided for @promotionAdLabel.
  ///
  /// In de, this message translates to:
  /// **'Anzeige'**
  String get promotionAdLabel;

  /// No description provided for @promotionVoucherCode.
  ///
  /// In de, this message translates to:
  /// **'Gutscheincode'**
  String get promotionVoucherCode;

  /// No description provided for @promotionCopyCode.
  ///
  /// In de, this message translates to:
  /// **'Code kopieren'**
  String get promotionCopyCode;

  /// No description provided for @promotionCodeCopied.
  ///
  /// In de, this message translates to:
  /// **'Code kopiert'**
  String get promotionCodeCopied;

  /// No description provided for @promotionValidUntil.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis {date}'**
  String promotionValidUntil(Object date);

  /// No description provided for @teamDissolve.
  ///
  /// In de, this message translates to:
  /// **'Team auflösen'**
  String get teamDissolve;

  /// No description provided for @teamDissolveTitle.
  ///
  /// In de, this message translates to:
  /// **'Team auflösen?'**
  String get teamDissolveTitle;

  /// No description provided for @teamDissolveText.
  ///
  /// In de, this message translates to:
  /// **'Alle Mitglieder werden entfernt und der Code funktioniert nicht mehr. Das lässt sich nicht rückgängig machen.'**
  String get teamDissolveText;

  /// No description provided for @teamDissolveFailed.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt: {error}'**
  String teamDissolveFailed(String error);

  /// No description provided for @teamRemoveMemberTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} aus dem Team entfernen?'**
  String teamRemoveMemberTitle(String name);

  /// No description provided for @teamRemoveMemberAction.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get teamRemoveMemberAction;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
