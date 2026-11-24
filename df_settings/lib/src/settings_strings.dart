import 'package:flutter/foundation.dart';

/// User-facing copy for [df_settings] components.
///
/// Defaults are English. Pass custom strings or use [DfSettingsStrings.de] for
/// localization.
@immutable
class DfSettingsStrings {
  const DfSettingsStrings({
    this.settingsTitle = 'Settings',
    this.appearanceSectionTitle = 'Appearance',
    this.themeTitle = 'Theme',
    this.themeDialogTitle = 'Choose theme',
    this.themeSystem = 'System default',
    this.themeLight = 'Light',
    this.themeDark = 'Dark',
    this.languageSectionTitle = 'Language',
    this.languageTitle = 'Language',
    this.languageDialogTitle = 'Choose language',
    this.languageSystem = 'System default',
    this.legalSectionTitle = 'Legal & About',
    this.privacyPolicy = 'Privacy policy',
    this.termsOfService = 'Terms of service',
    this.website = 'Website',
    this.contactSupport = 'Contact support',
    this.licenses = 'Open source licenses',
    this.couldNotOpenLink = 'Could not open link.',
    this.deleteAccount = 'Delete account',
    this.deleteConfirmTitle = 'Delete your account?',
    this.deleteConfirmBody =
        'This removes your account and everything in it, on every device. '
        'It cannot be undone.',
    this.keepAccount = 'Keep account',
    this.deleteFailed = 'Could not delete the account. Please try again.',
    this.cancel = 'Cancel',
    this.versionLabel = 'Version',
    this.supportMailSubject = 'Support request',
    this.noMailApp = 'No mail app is set up on this device.',
    this.close = 'Close',
    this.chooseOption = 'Choose option',
  });

  /// German strings constructor.
  const DfSettingsStrings.de({
    this.settingsTitle = 'Einstellungen',
    this.appearanceSectionTitle = 'Erscheinungsbild',
    this.themeTitle = 'Design',
    this.themeDialogTitle = 'Design auswählen',
    this.themeSystem = 'Systemstandard',
    this.themeLight = 'Hell',
    this.themeDark = 'Dunkel',
    this.languageSectionTitle = 'Sprache',
    this.languageTitle = 'Sprache',
    this.languageDialogTitle = 'Sprache auswählen',
    this.languageSystem = 'Systemstandard',
    this.legalSectionTitle = 'Rechtliches & Info',
    this.privacyPolicy = 'Datenschutzerklärung',
    this.termsOfService = 'Nutzungsbedingungen',
    this.website = 'Webseite',
    this.contactSupport = 'Support kontaktieren',
    this.licenses = 'Open-Source-Lizenzen',
    this.couldNotOpenLink = 'Link konnte nicht geöffnet werden.',
    this.deleteAccount = 'Konto löschen',
    this.deleteConfirmTitle = 'Konto wirklich löschen?',
    this.deleteConfirmBody =
        'Dadurch wird dein Konto und alle zugehörigen Daten auf allen Geräten unwiderruflich gelöscht.',
    this.keepAccount = 'Konto behalten',
    this.deleteFailed =
        'Konto konnte nicht gelöscht werden. Bitte versuche es erneut.',
    this.cancel = 'Abbrechen',
    this.versionLabel = 'Version',
    this.supportMailSubject = 'Support-Anfrage',
    this.noMailApp = 'Keine E-Mail-App eingerichtet.',
    this.close = 'Schließen',
    this.chooseOption = 'Option auswählen',
  });

  final String settingsTitle;
  final String appearanceSectionTitle;
  final String themeTitle;
  final String themeDialogTitle;
  final String themeSystem;
  final String themeLight;
  final String themeDark;

  final String languageSectionTitle;
  final String languageTitle;
  final String languageDialogTitle;
  final String languageSystem;

  final String legalSectionTitle;
  final String privacyPolicy;
  final String termsOfService;
  final String website;
  final String contactSupport;
  final String licenses;
  final String couldNotOpenLink;

  final String deleteAccount;
  final String deleteConfirmTitle;
  final String deleteConfirmBody;
  final String keepAccount;
  final String deleteFailed;
  final String cancel;

  final String versionLabel;
  final String supportMailSubject;
  final String noMailApp;
  final String close;
  final String chooseOption;
}

/// User-facing copy for choice tiles and pickers such as [DfSettingsChoiceTile].
@immutable
class DfSettingsChoiceStrings extends DfSettingsStrings {
  const DfSettingsChoiceStrings({
    super.settingsTitle,
    super.appearanceSectionTitle,
    super.themeTitle,
    super.themeDialogTitle,
    super.themeSystem,
    super.themeLight,
    super.themeDark,
    super.languageSectionTitle,
    super.languageTitle,
    super.languageDialogTitle,
    super.languageSystem,
    super.legalSectionTitle,
    super.privacyPolicy,
    super.termsOfService,
    super.website,
    super.contactSupport,
    super.licenses,
    super.couldNotOpenLink,
    super.deleteAccount,
    super.deleteConfirmTitle,
    super.deleteConfirmBody,
    super.keepAccount,
    super.deleteFailed,
    super.cancel,
    super.versionLabel,
    super.supportMailSubject,
    super.noMailApp,
    super.close = 'Close',
    super.chooseOption = 'Choose option',
  });

  /// German strings constructor.
  const DfSettingsChoiceStrings.de({
    super.settingsTitle,
    super.appearanceSectionTitle,
    super.themeTitle,
    super.themeDialogTitle,
    super.themeSystem,
    super.themeLight,
    super.themeDark,
    super.languageSectionTitle,
    super.languageTitle,
    super.languageDialogTitle,
    super.languageSystem,
    super.legalSectionTitle,
    super.privacyPolicy,
    super.termsOfService,
    super.website,
    super.contactSupport,
    super.licenses,
    super.couldNotOpenLink,
    super.deleteAccount,
    super.deleteConfirmTitle,
    super.deleteConfirmBody,
    super.keepAccount,
    super.deleteFailed,
    super.cancel,
    super.versionLabel,
    super.supportMailSubject,
    super.noMailApp,
    super.close = 'Schließen',
    super.chooseOption = 'Option auswählen',
  }) : super.de();

  /// Creates a [DfSettingsChoiceStrings] instance from a generic [DfSettingsStrings].
  factory DfSettingsChoiceStrings.from(
    DfSettingsStrings strings, {
    String? close,
    String? chooseOption,
  }) {
    if (strings is DfSettingsChoiceStrings) {
      if (close == null && chooseOption == null) {
        return strings;
      }
      return DfSettingsChoiceStrings(
        settingsTitle: strings.settingsTitle,
        appearanceSectionTitle: strings.appearanceSectionTitle,
        themeTitle: strings.themeTitle,
        themeDialogTitle: strings.themeDialogTitle,
        themeSystem: strings.themeSystem,
        themeLight: strings.themeLight,
        themeDark: strings.themeDark,
        languageSectionTitle: strings.languageSectionTitle,
        languageTitle: strings.languageTitle,
        languageDialogTitle: strings.languageDialogTitle,
        languageSystem: strings.languageSystem,
        legalSectionTitle: strings.legalSectionTitle,
        privacyPolicy: strings.privacyPolicy,
        termsOfService: strings.termsOfService,
        website: strings.website,
        contactSupport: strings.contactSupport,
        licenses: strings.licenses,
        couldNotOpenLink: strings.couldNotOpenLink,
        deleteAccount: strings.deleteAccount,
        deleteConfirmTitle: strings.deleteConfirmTitle,
        deleteConfirmBody: strings.deleteConfirmBody,
        keepAccount: strings.keepAccount,
        deleteFailed: strings.deleteFailed,
        cancel: strings.cancel,
        versionLabel: strings.versionLabel,
        supportMailSubject: strings.supportMailSubject,
        noMailApp: strings.noMailApp,
        close: close ?? strings.close,
        chooseOption: chooseOption ?? strings.chooseOption,
      );
    }
    return DfSettingsChoiceStrings(
      settingsTitle: strings.settingsTitle,
      appearanceSectionTitle: strings.appearanceSectionTitle,
      themeTitle: strings.themeTitle,
      themeDialogTitle: strings.themeDialogTitle,
      themeSystem: strings.themeSystem,
      themeLight: strings.themeLight,
      themeDark: strings.themeDark,
      languageSectionTitle: strings.languageSectionTitle,
      languageTitle: strings.languageTitle,
      languageDialogTitle: strings.languageDialogTitle,
      languageSystem: strings.languageSystem,
      legalSectionTitle: strings.legalSectionTitle,
      privacyPolicy: strings.privacyPolicy,
      termsOfService: strings.termsOfService,
      website: strings.website,
      contactSupport: strings.contactSupport,
      licenses: strings.licenses,
      couldNotOpenLink: strings.couldNotOpenLink,
      deleteAccount: strings.deleteAccount,
      deleteConfirmTitle: strings.deleteConfirmTitle,
      deleteConfirmBody: strings.deleteConfirmBody,
      keepAccount: strings.keepAccount,
      deleteFailed: strings.deleteFailed,
      cancel: strings.cancel,
      versionLabel: strings.versionLabel,
      supportMailSubject: strings.supportMailSubject,
      noMailApp: strings.noMailApp,
      close: close ?? strings.close,
      chooseOption: chooseOption ?? strings.chooseOption,
    );
  }
}
