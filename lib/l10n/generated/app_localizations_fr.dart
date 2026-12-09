// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageSectionTitle => 'Langue';

  @override
  String get languageSectionSubtitle =>
      'Choisissez la langue utilisée par Screenora.';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String languageSystemDetail(Object language) {
    return 'Suit votre téléphone ($language)';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdayTuesday => 'Mardi';

  @override
  String get weekdayWednesday => 'Mercredi';

  @override
  String get weekdayThursday => 'Jeudi';

  @override
  String get weekdayFriday => 'Vendredi';

  @override
  String get weekdaySaturday => 'Samedi';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get weekdayShortMonday => 'Lun';

  @override
  String get weekdayShortTuesday => 'Mar';

  @override
  String get weekdayShortWednesday => 'Mer';

  @override
  String get weekdayShortThursday => 'Jeu';

  @override
  String get weekdayShortFriday => 'Ven';

  @override
  String get weekdayShortSaturday => 'Sam';

  @override
  String get weekdayShortSunday => 'Dim';

  @override
  String get weekdayMiniMonday => 'Lu';

  @override
  String get weekdayMiniTuesday => 'Ma';

  @override
  String get weekdayMiniWednesday => 'Me';

  @override
  String get weekdayMiniThursday => 'Je';

  @override
  String get weekdayMiniFriday => 'Ve';

  @override
  String get weekdayMiniSaturday => 'Sa';

  @override
  String get weekdayMiniSunday => 'Di';

  @override
  String get monthJan => 'janv.';

  @override
  String get monthFeb => 'févr.';

  @override
  String get monthMar => 'mars';

  @override
  String get monthApr => 'avr.';

  @override
  String get monthMay => 'mai';

  @override
  String get monthJun => 'juin';

  @override
  String get monthJul => 'juil.';

  @override
  String get monthAug => 'août';

  @override
  String get monthSep => 'sept.';

  @override
  String get monthOct => 'oct.';

  @override
  String get monthNov => 'nov.';

  @override
  String get monthDec => 'déc.';

  @override
  String longDate(String weekday, String month, int day) {
    return '$weekday $day $month';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes';
  }

  @override
  String longDuration(String hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get hoursUnitShort => 'h';

  @override
  String get minutesUnitShort => 'min';

  @override
  String get hoursUnit => 'h';

  @override
  String get minutesUnit => 'min';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get use24HourClock => 'true';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get tabOverview => 'Aperçu';

  @override
  String get tabAppLimits => 'Limites';

  @override
  String get tabSchedules => 'Plannings';

  @override
  String get tabChildren => 'Enfants';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get childStatusActive => 'Connecté · actif';

  @override
  String get childStatusIdle => 'Connecté · hors ligne';

  @override
  String get childStatusDisconnected => 'Non connecté';

  @override
  String get daysNone => 'Aucun jour sélectionné';

  @override
  String get daysEveryDay => 'Tous les jours';

  @override
  String get daysWeekdays => 'Lun – Ven';

  @override
  String get daysWeekend => 'Sam – Dim';

  @override
  String get accountChild => 'Compte enfant';

  @override
  String get accountFamily => 'Compte famille';

  @override
  String get accountPersonal => 'Compte personnel';

  @override
  String get categoryAll => 'Toutes les apps';

  @override
  String get categoryGames => 'Jeux';

  @override
  String get categoryMusic => 'Musique';

  @override
  String get categoryVideo => 'Vidéo';

  @override
  String get categoryPhotography => 'Photo';

  @override
  String get categorySocial => 'Réseaux sociaux';

  @override
  String get categoryNews => 'Actualités';

  @override
  String get categoryMaps => 'Cartes';

  @override
  String get categoryProductivity => 'Productivité';

  @override
  String get categoryEntertainment => 'Divertissement';

  @override
  String get categoryEducation => 'Éducation';

  @override
  String get categoryTravel => 'Voyage';

  @override
  String get categoryMessaging => 'Messagerie';

  @override
  String get categoryLifestyle => 'Style de vie';

  @override
  String get categoryUtilities => 'Utilitaires';

  @override
  String get categoryOther => 'Autre';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSignOut => 'Se déconnecter';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonNew => 'Nouveau';

  @override
  String get commonCopy => 'Copier';

  @override
  String get commonUnlimited => 'Illimité';

  @override
  String get commonBlocked => 'Bloquée';

  @override
  String get commonLimitReached => 'Limite atteinte';

  @override
  String get commonParentManages =>
      'Ces règles sont gérées par ton parent. Tu peux les consulter ici.';

  @override
  String get authEyebrow => 'COMPTE PERSONNEL';

  @override
  String get authCreateTitle => 'Créez votre compte';

  @override
  String get authWelcomeBack => 'Bon retour';

  @override
  String get authCreateSubtitle => 'Un peu plus d’équilibre commence ici.';

  @override
  String get authSignInSubtitle => 'Connectez-vous à votre espace Screenora.';

  @override
  String get authFullName => 'Nom complet';

  @override
  String get authFullNameHint => 'Votre nom complet';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authEmailHint => 'vous@exemple.com';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authPasswordHint => 'Saisissez votre mot de passe';

  @override
  String get authConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get authConfirmPasswordHint =>
      'Saisissez à nouveau votre mot de passe';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignUp => 'S’inscrire';

  @override
  String get authOr => 'ou';

  @override
  String get authSignUpWithGoogle => 'S’inscrire avec Google';

  @override
  String get authSignInWithGoogle => 'Se connecter avec Google';

  @override
  String get authHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get authNewHere => 'Nouveau sur Screenora ?';

  @override
  String get authLinkChildDevice => 'Associer l’appareil d’un enfant';

  @override
  String get authFullNameEmpty => 'Saisissez votre nom complet';

  @override
  String get authFullNameShort =>
      'Le nom complet doit comporter au moins 4 caractères';

  @override
  String get authFullNameChars =>
      'Le nom complet ne peut contenir que des lettres et des espaces';

  @override
  String get authEmailEmpty => 'Saisissez votre e-mail';

  @override
  String get authEmailInvalid => 'Saisissez un e-mail valide';

  @override
  String get authPasswordEmpty => 'Saisissez un mot de passe';

  @override
  String get authPasswordShort =>
      'Le mot de passe doit comporter au moins 6 caractères';

  @override
  String get authPasswordWeak =>
      'Le mot de passe doit contenir au moins une majuscule, une minuscule et un chiffre';

  @override
  String get authConfirmEmpty => 'Confirmez votre mot de passe';

  @override
  String get authPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get authBannerEyebrow => 'UN ESPACE DE BIEN-ÊTRE NUMÉRIQUE';

  @override
  String get authBannerTitle => 'Plus de vie.\nMoins d’écran.';

  @override
  String get authBannerBody =>
      'Apportez un peu plus d’équilibre à vos journées, une habitude à la fois.';

  @override
  String get pairEnterCode =>
      'Saisis le code d’association donné par ton parent.';

  @override
  String get pairFailed =>
      'Impossible d’associer cet appareil. Vérifie ta connexion et réessaie.';

  @override
  String get pairScanNotFound =>
      'Ce code n’est pas disponible ici. Demande à ton parent son code d’association.';

  @override
  String get pairCodeNotFound =>
      'Ce code est introuvable. Vérifie-le avec ton parent.';

  @override
  String get pairEyebrow => 'ACCÈS ENFANT';

  @override
  String get pairTitle => 'Associe ton appareil';

  @override
  String get pairSubtitle =>
      'Scanne le code QR que ton parent te montre, ou saisis son code d’association ci-dessous.';

  @override
  String get pairCodeLabel => 'Code d’association';

  @override
  String get pairCodeHint => 'Code de l’appli de ton parent';

  @override
  String get pairLinkDevice => 'Associer l’appareil';

  @override
  String get pairStopCamera => 'Arrêter la caméra';

  @override
  String get pairOpenCamera => 'Ouvrir la caméra';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié.';

  @override
  String get accountDeleteTitle => 'Supprimer le compte ?';

  @override
  String get accountDeleteMessage =>
      'Supprimer ce profil et ses profils enfants ?';

  @override
  String get accountKeep => 'Garder le compte';

  @override
  String get accountDelete => 'Supprimer le compte';

  @override
  String get accountDeletePasswordTitle => 'Saisissez votre mot de passe';

  @override
  String get accountDeletePasswordMessage =>
      'Pour supprimer définitivement votre compte, saisissez son mot de passe.';

  @override
  String get accountShowPassword => 'Afficher le mot de passe';

  @override
  String get accountHidePassword => 'Masquer le mot de passe';

  @override
  String get accountDeleteFailed =>
      'Impossible de supprimer le compte. Vérifiez votre connexion et réessayez.';

  @override
  String get accountDeleted => 'Compte supprimé';

  @override
  String get accountUnlinkTitle => 'Dissocier cet appareil ?';

  @override
  String get accountUnlinkMessage =>
      'Tu auras besoin du code d’association de ton parent pour l’associer à nouveau.';

  @override
  String get accountUnlinkConfirm => 'Dissocier l’appareil';

  @override
  String get accountProfile => 'Profil';

  @override
  String get accountChildProfile => 'Ton profil enfant';

  @override
  String get accountDetails => 'Détails du compte';

  @override
  String get accountName => 'Nom';

  @override
  String get accountParentEmail => 'E-mail du parent';

  @override
  String get accountEmail => 'E-mail';

  @override
  String get accountPassword => 'Mot de passe';

  @override
  String get accountChangePassword => 'Changer le mot de passe';

  @override
  String get authGoogleFailed =>
      'Impossible de se connecter avec Google. Vérifiez votre connexion et réessayez.';

  @override
  String get authGoogleNotConfigured =>
      'La connexion Google n\'est pas configurée dans cette version.';

  @override
  String get accountNoPassword => 'Aucun (Google)';

  @override
  String get accountSetPassword => 'Définir';

  @override
  String get accountPasswordSet =>
      'Mot de passe défini. Vous pouvez aussi vous connecter avec votre e-mail.';

  @override
  String get accountDeleteGoogleNote =>
      'Pour confirmer, vous choisirez à nouveau votre compte Google.';

  @override
  String get accountNewPassword => 'Nouveau mot de passe';

  @override
  String get accountNewPasswordHint => 'Utilisez un mot de passe fictif';

  @override
  String get accountSavePassword => 'Enregistrer le mot de passe';

  @override
  String get accountCurrentPassword => 'Mot de passe actuel';

  @override
  String get accountCurrentPasswordHint =>
      'Saisissez votre mot de passe actuel';

  @override
  String get accountConfirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get accountConfirmNewPasswordHint =>
      'Saisissez à nouveau le nouveau mot de passe';

  @override
  String get accountShowPasswords => 'Afficher les mots de passe';

  @override
  String get accountHidePasswords => 'Masquer les mots de passe';

  @override
  String get accountPasswordSameAsOld =>
      'Le nouveau mot de passe doit être différent de l’actuel';

  @override
  String get accountPasswordChangeFailed =>
      'Impossible de changer le mot de passe. Vérifiez votre connexion et réessayez.';

  @override
  String get accountParentManages =>
      'Ton parent gère ton profil et tes réglages de temps d’écran.';

  @override
  String get accountActions => 'Actions du compte';

  @override
  String get accountUnlinkDevice => 'Dissocier cet appareil';

  @override
  String get loadErrorTitle => 'Une erreur s’est produite';

  @override
  String get loadErrorMessage =>
      'Vos données n’ont pas pu être chargées. Vérifiez votre connexion et réessayez.';

  @override
  String get loadErrorRetry => 'Réessayer';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    return '$count non lues';
  }

  @override
  String get notificationsCaughtUp => 'Vous êtes à jour';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsEmpty => 'Aucune notification à afficher.';

  @override
  String get notificationTimeUpcoming => 'À venir';

  @override
  String get notificationTimeToday => 'Aujourd’hui';

  @override
  String notificationLimitTitle(String app) {
    return '$app a atteint sa limite';
  }

  @override
  String notificationLimitDetail(String duration) {
    return 'Vous l’avez utilisée $duration aujourd’hui.';
  }

  @override
  String get profileSheetPreferences => 'Préférences';

  @override
  String overviewHello(String name) {
    return 'Salut, $name';
  }

  @override
  String overviewGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get overviewTitle => 'Un peu plus d’équilibre.';

  @override
  String get overviewDescription =>
      'Suivez votre temps d’écran et faites plus de place à ce qui compte.';

  @override
  String get permissionsFinishSetup => 'Terminez la configuration de Screenora';

  @override
  String get permissionsAllowAccess => 'Autoriser l’accès';

  @override
  String get permissionsUsageBody =>
      'L’accès aux données d’utilisation permet à Screenora de mesurer le temps passé dans chaque app. D’ici là, chaque app affiche 0 minute et aucune limite ne peut être atteinte.';

  @override
  String get permissionsAllowUsage => 'Autoriser l’accès à l’utilisation';

  @override
  String get permissionsOverlayBody =>
      '« Afficher par-dessus les autres apps » permet à Screenora de masquer une app une fois sa limite, ou votre limite quotidienne, atteinte.';

  @override
  String get permissionsAllowOverlay => 'Autoriser l’affichage par-dessus';

  @override
  String get screenTimeTitle => 'Temps d’écran';

  @override
  String get screenTimeWithinGoal => 'Objectif respecté';

  @override
  String get screenTimeOverGoal => 'Objectif dépassé';

  @override
  String get screenTimeGoalReached => 'Objectif atteint';

  @override
  String get screenTimeToday => 'AUJOURD’HUI';

  @override
  String screenTimeOfGoal(String duration) {
    return 'sur un objectif de $duration';
  }

  @override
  String get screenTimeNoLimit => 'Pas de limite quotidienne';

  @override
  String get screenTimeSameAsYesterday => 'Comme hier';

  @override
  String screenTimeLessThanYesterday(int percent) {
    return '$percent % de moins qu’hier';
  }

  @override
  String screenTimeMoreThanYesterday(int percent) {
    return '$percent % de plus qu’hier';
  }

  @override
  String get screenTimeOver => ' de trop';

  @override
  String get screenTimeLeft => ' restant';

  @override
  String get topAppsTitle => 'Les plus utilisées';

  @override
  String get topAppsAll => 'Toutes';

  @override
  String get weeklyTitle => 'Activité de la semaine';

  @override
  String get weeklyAverage => 'Moyenne quotidienne';

  @override
  String get weeklyNoActivity => 'Aucune activité';

  @override
  String get weeklyThisWeek => 'Cette semaine';

  @override
  String get weeklyLastWeek => 'Semaine dernière';

  @override
  String get appLimitsEyebrow => 'Limites numériques';

  @override
  String get appLimitsDescription =>
      'Fixez un objectif quotidien pour chaque app et voyez le temps déjà utilisé.';

  @override
  String limitRuleRemoved(String app) {
    return 'Règle de $app supprimée.';
  }

  @override
  String limitBlocked(String app) {
    return '$app bloquée.';
  }

  @override
  String limitSaved(String app) {
    return 'Limite de $app enregistrée.';
  }

  @override
  String get appLimitsSearchHint => 'Rechercher une app…';

  @override
  String get appLimitsNoneFound => 'Aucune app trouvée';

  @override
  String get appLimitsTryAnother =>
      'Essayez un autre nom ou une autre catégorie.';

  @override
  String get appLimitsClearFilters => 'Effacer les filtres';

  @override
  String get appLimitsActive => 'Limites actives';

  @override
  String get appLimitsWithout => 'Apps sans limite';

  @override
  String get appLimitsFootnote =>
      'Quand la limite d’une app ou votre limite quotidienne est atteinte, Screenora masque l’app jusqu’au lendemain. Cela nécessite l’accès à l’utilisation et « Afficher par-dessus les autres apps ».';

  @override
  String get appLimitsEmptySection => 'Aucune app dans cette section.';

  @override
  String get appLimitsNoLimit => 'Aucune limite';

  @override
  String get appLimitsSetLimit => 'Définir';

  @override
  String appLimitsUsed(String category, String duration) {
    return '$category · $duration utilisées';
  }

  @override
  String get dailyGoalTitle => 'Objectif quotidien de temps d’écran';

  @override
  String get dailyGoalAcrossApps => 'Toutes apps confondues';

  @override
  String get dailyGoalSetByParent => 'Fixé par ton parent';

  @override
  String get dailyGoalUnlimited =>
      'Temps d’écran illimité · Les règles par app s’appliquent toujours';

  @override
  String get dailyGoalSave => 'Enregistrer';

  @override
  String limitEditorTitle(String app) {
    return 'Limite de $app';
  }

  @override
  String limitEditorUsedToday(String category, String duration) {
    return '$category · $duration utilisées aujourd’hui';
  }

  @override
  String get limitEditorAllowance => 'Temps autorisé par jour';

  @override
  String get limitEditorNote =>
      'Bloquez complètement ou définissez un temps quotidien autorisé.';

  @override
  String get limitEditorSave => 'Enregistrer la limite';

  @override
  String get limitEditorBlock => 'Bloquer l’app';

  @override
  String get limitEditorUnblock => 'Débloquer l’app';

  @override
  String get limitEditorRemove => 'Supprimer la limite';

  @override
  String get schedulesEyebrow => 'Temps de pause';

  @override
  String get schedulesDescription =>
      'Planifiez du temps loin de l’écran au rythme de votre journée.';

  @override
  String get schedulesYours => 'Vos plannings';

  @override
  String get scheduleFormError =>
      'Saisissez un nom, deux heures différentes et au moins un jour.';

  @override
  String get scheduleNew => 'Nouveau planning';

  @override
  String get scheduleEdit => 'Modifier le planning';

  @override
  String get scheduleName => 'Nom du planning';

  @override
  String get scheduleNameHint => 'ex. Heure des devoirs';

  @override
  String get scheduleStartsAt => 'Début';

  @override
  String get scheduleEndsAt => 'Fin';

  @override
  String get scheduleRepeatOn => 'Répéter le';

  @override
  String get scheduleApps => 'Apps de ce planning';

  @override
  String get scheduleSave => 'Enregistrer le planning';

  @override
  String get schedulesEmpty => 'Aucun planning pour l’instant.';

  @override
  String get schedulesFootnote =>
      'Les plannings sont enregistrés ici. Ils ne bloquent pas les apps sur votre appareil.';

  @override
  String get scheduleActive => 'Actif';

  @override
  String get schedulePaused => 'En pause';

  @override
  String weekdayScheduled(String day) {
    return '$day, planifié';
  }

  @override
  String weekdayNotScheduled(String day) {
    return '$day, non planifié';
  }

  @override
  String childSignOutTitle(String name) {
    return 'Déconnecter $name ?';
  }

  @override
  String get childSignOutMessage =>
      'Son appareil sera dissocié et un nouveau code d’association sera créé.';

  @override
  String get childSignOut => 'Déconnecter l’enfant';

  @override
  String childRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String childRemoveMessage(String name) {
    return 'Cela supprime le profil de $name et toutes ses règles.';
  }

  @override
  String get childRemove => 'Retirer l’enfant';

  @override
  String get childNoLongerExists => 'Ce profil enfant n’existe plus.';

  @override
  String get childDeviceControls => 'Contrôles de l’appareil';

  @override
  String get childDeviceAlerts => 'Alertes de l’appareil';

  @override
  String childDeviceAlertsDetail(String name) {
    return 'M’alerter si l’appareil de $name perd la connexion.';
  }

  @override
  String childSchedules(String name) {
    return 'Plannings de $name';
  }

  @override
  String get childrenEyebrow => 'Espace famille';

  @override
  String get childrenDescription =>
      'Définissez des règles de temps d’écran pour chaque enfant et associez son appareil.';

  @override
  String get childrenYours => 'Vos enfants';

  @override
  String get childrenAdd => 'Ajouter';

  @override
  String get childrenEmptyTitle => 'Aucun profil enfant pour l’instant';

  @override
  String get childrenEmptyMessage =>
      'Ajoutez un enfant pour définir ses règles de temps d’écran et obtenir un code d’association.';

  @override
  String get childrenFootnote =>
      'Tant qu’aucun serveur n’est connecté, les règles familiales restent sur ce téléphone. Elles ne se synchronisent pas avec d’autres appareils et ne bloquent pas d’apps.';

  @override
  String childrenDailyGoal(String duration) {
    return 'Objectif : $duration par jour';
  }

  @override
  String childrenAppRules(String goal, int count) {
    return '$goal · $count règles d’app';
  }

  @override
  String get addChildTitle => 'Ajouter un enfant';

  @override
  String get addChildName => 'Prénom de l’enfant';

  @override
  String get addChildNameHint => 'ex. Léo';

  @override
  String get addChildCreate => 'Créer le profil';

  @override
  String get pairingCodeCopied => 'Code copié.';

  @override
  String pairingLinkTitle(String name) {
    return 'Associer l’appareil de $name';
  }

  @override
  String get pairingInstructions =>
      'Sur le téléphone de l’enfant, ouvrez Screenora, appuyez sur « Associer l’appareil d’un enfant », puis scannez ce code QR ou saisissez le code d’association.';

  @override
  String pairingQrLabel(String name) {
    return 'Code QR d’association pour $name';
  }

  @override
  String usageOver(String duration) {
    return '$duration de trop';
  }

  @override
  String usageLeft(String duration) {
    return '$duration restant';
  }

  @override
  String usageSemantics(String used, String limit) {
    return '$used utilisées sur $limit';
  }

  @override
  String get settingsEyebrow => 'Votre espace';

  @override
  String get settingsTitle => 'Préférences';

  @override
  String get settingsDescription =>
      'Personnalisez Screenora, de ses couleurs à vos rappels.';

  @override
  String get settingsChildrenEnabled =>
      'L’onglet Enfants est maintenant disponible dans votre navigation.';

  @override
  String get settingsYourSpace => 'Ton espace';

  @override
  String get settingsYourPersonalSpace => 'Votre espace personnel';

  @override
  String get settingsViewChildProfile => 'Voir le profil enfant';

  @override
  String get settingsViewProfile => 'Voir et gérer votre profil';

  @override
  String get settingsReminders => 'Rappels de planning';

  @override
  String get settingsRemindersDetail =>
      'Afficher les plannings à venir dans le panneau de notifications.';

  @override
  String get settingsFamily => 'Ajouter des enfants à votre compte';

  @override
  String get settingsFamilyDetail =>
      'Activez l’onglet Enfants pour gérer les profils, les limites et les plannings.';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get appearanceSubtitle =>
      'Choisissez l’apparence de Screenora sur cet appareil.';

  @override
  String get appearanceLightTheme => 'Thème clair';

  @override
  String get appearanceDarkTheme => 'Thème sombre';

  @override
  String get appearanceLight => 'Clair';

  @override
  String get appearanceDark => 'Sombre';

  @override
  String get appearanceLightDetail => 'Chaleureux et aéré';

  @override
  String get appearanceDarkDetail => 'Frais et apaisant';

  @override
  String pairingNoCode(String name) {
    return 'Aucun code d’association actif. Crée-en un quand le téléphone de $name est prêt ; il ne sert qu’une fois.';
  }

  @override
  String get pairingCreateCode => 'Créer un code';

  @override
  String pairingExpiresAt(String time) {
    return 'Expire à $time';
  }

  @override
  String childLinkedDevice(String device) {
    return 'Téléphone associé : $device';
  }

  @override
  String childAppsPending(String name) {
    return 'Les applis de $name s’afficheront ici une fois son téléphone associé.';
  }

  @override
  String get familySaveFailed =>
      'Impossible d’enregistrer la modification. Vérifie ta connexion et réessaie.';

  @override
  String get familyModeFailed =>
      'Impossible de changer le mode famille. Vérifie ta connexion et réessaie.';
}
