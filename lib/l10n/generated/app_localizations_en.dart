// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageSectionSubtitle => 'Choose the language Screenora uses.';

  @override
  String get languageSystem => 'Phone language';

  @override
  String languageSystemDetail(Object language) {
    return 'Follows your phone ($language)';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get weekdayShortMonday => 'Mon';

  @override
  String get weekdayShortTuesday => 'Tue';

  @override
  String get weekdayShortWednesday => 'Wed';

  @override
  String get weekdayShortThursday => 'Thu';

  @override
  String get weekdayShortFriday => 'Fri';

  @override
  String get weekdayShortSaturday => 'Sat';

  @override
  String get weekdayShortSunday => 'Sun';

  @override
  String get weekdayMiniMonday => 'Mo';

  @override
  String get weekdayMiniTuesday => 'Tu';

  @override
  String get weekdayMiniWednesday => 'We';

  @override
  String get weekdayMiniThursday => 'Th';

  @override
  String get weekdayMiniFriday => 'Fr';

  @override
  String get weekdayMiniSaturday => 'Sa';

  @override
  String get weekdayMiniSunday => 'Su';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'May';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Oct';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String longDate(String weekday, String month, int day) {
    return '$weekday, $month $day';
  }

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHours(int hours) {
    return '${hours}h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String longDuration(String hours, String minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String get hoursUnitShort => 'h';

  @override
  String get minutesUnitShort => 'm';

  @override
  String get hoursUnit => 'hr';

  @override
  String get minutesUnit => 'min';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get use24HourClock => 'false';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabAppLimits => 'App limits';

  @override
  String get tabSchedules => 'Schedules';

  @override
  String get tabChildren => 'Children';

  @override
  String get tabSettings => 'Settings';

  @override
  String get childStatusActive => 'Connected · active';

  @override
  String get childStatusIdle => 'Connected · offline';

  @override
  String get childStatusDisconnected => 'Not connected';

  @override
  String get daysNone => 'No days selected';

  @override
  String get daysEveryDay => 'Every day';

  @override
  String get daysWeekdays => 'Mon – Fri';

  @override
  String get daysWeekend => 'Sat – Sun';

  @override
  String get accountChild => 'Child account';

  @override
  String get accountFamily => 'Family account';

  @override
  String get accountPersonal => 'Personal account';

  @override
  String get categoryAll => 'All apps';

  @override
  String get categoryGames => 'Games';

  @override
  String get categoryMusic => 'Music';

  @override
  String get categoryVideo => 'Video';

  @override
  String get categoryPhotography => 'Photography';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryNews => 'News';

  @override
  String get categoryMaps => 'Maps';

  @override
  String get categoryProductivity => 'Productivity';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryMessaging => 'Messaging';

  @override
  String get categoryLifestyle => 'Lifestyle';

  @override
  String get categoryUtilities => 'Utilities';

  @override
  String get categoryOther => 'Other';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSignOut => 'Sign out';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonNew => 'New';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonUnlimited => 'Unlimited';

  @override
  String get commonBlocked => 'Blocked';

  @override
  String get commonLimitReached => 'Limit reached';

  @override
  String get commonParentManages =>
      'Your parent manages these rules. You can see them here.';

  @override
  String get authEyebrow => 'PERSONAL ACCOUNT';

  @override
  String get authCreateTitle => 'Create your account';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authCreateSubtitle => 'A little more balance starts here.';

  @override
  String get authSignInSubtitle => 'Sign in to your Screenora workspace.';

  @override
  String get authFullName => 'Full name';

  @override
  String get authFullNameHint => 'Your full name';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authConfirmPasswordHint => 'Re-enter your password';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authOr => 'or';

  @override
  String get authSignUpWithGoogle => 'Sign up with Google';

  @override
  String get authSignInWithGoogle => 'Sign in with Google';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authNewHere => 'New to Screenora?';

  @override
  String get authLinkChildDevice => 'Link a child device';

  @override
  String get authFullNameEmpty => 'Enter your full name';

  @override
  String get authFullNameShort => 'Full name must be at least 4 characters';

  @override
  String get authFullNameChars =>
      'Full name can only contain letters and spaces';

  @override
  String get authEmailEmpty => 'Enter your email';

  @override
  String get authEmailInvalid => 'Enter a valid email';

  @override
  String get authPasswordEmpty => 'Enter a password';

  @override
  String get authPasswordShort => 'Password must be at least 6 characters';

  @override
  String get authPasswordWeak =>
      'Password must contain at least one uppercase letter, one lowercase letter, and one number';

  @override
  String get authConfirmEmpty => 'Confirm your password';

  @override
  String get authPasswordMismatch => 'Passwords do not match';

  @override
  String get authBannerEyebrow => 'A DIGITAL WELLBEING SPACE';

  @override
  String get authBannerTitle => 'More life.\nLess screen.';

  @override
  String get authBannerBody =>
      'Build a little more balance into your day, one habit at a time.';

  @override
  String get pairEnterCode => 'Enter the pairing code from your parent.';

  @override
  String get pairFailed =>
      'Couldn’t link this device. Check your connection and try again.';

  @override
  String get pairScanNotFound =>
      'That code isn’t available here. Ask your parent for their pairing code.';

  @override
  String get pairCodeNotFound =>
      'That code wasn’t found. Check it with your parent.';

  @override
  String get pairEyebrow => 'CHILD ACCESS';

  @override
  String get pairTitle => 'Link your device';

  @override
  String get pairSubtitle =>
      'Scan the QR code your parent shows you, or enter their pairing code below.';

  @override
  String get pairCodeLabel => 'Pairing code';

  @override
  String get pairCodeHint => 'Code from your parent’s app';

  @override
  String get pairLinkDevice => 'Link device';

  @override
  String get pairStopCamera => 'Stop camera';

  @override
  String get pairOpenCamera => 'Open camera';

  @override
  String get accountPasswordChanged => 'Password changed.';

  @override
  String get accountDeleteTitle => 'Delete account?';

  @override
  String get accountDeleteMessage =>
      'Delete this profile and its child profiles?';

  @override
  String get accountKeep => 'Keep account';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeletePasswordTitle => 'Enter your password';

  @override
  String get accountDeletePasswordMessage =>
      'To permanently delete your account, enter its password.';

  @override
  String get accountShowPassword => 'Show password';

  @override
  String get accountHidePassword => 'Hide password';

  @override
  String get accountDeleteFailed =>
      'Couldn’t delete the account. Check your connection and try again.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountUnlinkTitle => 'Unlink this device?';

  @override
  String get accountUnlinkMessage =>
      'You’ll need your parent’s pairing code to link it again.';

  @override
  String get accountUnlinkConfirm => 'Unlink device';

  @override
  String get accountProfile => 'Profile';

  @override
  String get accountChildProfile => 'Your child profile';

  @override
  String get accountDetails => 'Account details';

  @override
  String get accountName => 'Name';

  @override
  String get accountParentEmail => 'Parent’s email';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPassword => 'Password';

  @override
  String get accountChangePassword => 'Change password';

  @override
  String get authGoogleFailed =>
      'Couldn\'t sign in with Google. Check your connection and try again.';

  @override
  String get authGoogleNotConfigured =>
      'Google sign-in isn\'t set up in this build.';

  @override
  String get accountNoPassword => 'Not set (Google)';

  @override
  String get accountSetPassword => 'Set password';

  @override
  String get accountPasswordSet =>
      'Password set. You can now also sign in with your email.';

  @override
  String get accountDeleteGoogleNote =>
      'To confirm, you\'ll choose your Google account again.';

  @override
  String get accountNewPassword => 'New password';

  @override
  String get accountNewPasswordHint => 'Use a placeholder password';

  @override
  String get accountSavePassword => 'Save password';

  @override
  String get accountCurrentPassword => 'Current password';

  @override
  String get accountCurrentPasswordHint => 'Enter your current password';

  @override
  String get accountConfirmNewPassword => 'Confirm new password';

  @override
  String get accountConfirmNewPasswordHint => 'Re-enter the new password';

  @override
  String get accountShowPasswords => 'Show passwords';

  @override
  String get accountHidePasswords => 'Hide passwords';

  @override
  String get accountPasswordSameAsOld =>
      'The new password must be different from the current one';

  @override
  String get accountPasswordChangeFailed =>
      'Couldn’t change the password. Check your connection and try again.';

  @override
  String get accountParentManages =>
      'Your parent manages your profile and screen-time settings.';

  @override
  String get accountActions => 'Account actions';

  @override
  String get accountUnlinkDevice => 'Unlink this device';

  @override
  String get loadErrorTitle => 'Something went wrong';

  @override
  String get loadErrorMessage =>
      'Your data couldn’t be loaded. Check your connection and try again.';

  @override
  String get loadErrorRetry => 'Try again';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    return '$count unread';
  }

  @override
  String get notificationsCaughtUp => 'You’re all caught up';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmpty => 'No notifications to show.';

  @override
  String get notificationTimeUpcoming => 'Upcoming';

  @override
  String get notificationTimeToday => 'Today';

  @override
  String notificationLimitTitle(String app) {
    return '$app reached its limit';
  }

  @override
  String notificationLimitDetail(String duration) {
    return 'You’ve used $duration today.';
  }

  @override
  String get profileSheetPreferences => 'Preferences';

  @override
  String overviewHello(String name) {
    return 'Hello, $name';
  }

  @override
  String overviewGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get overviewTitle => 'A little more balance.';

  @override
  String get overviewDescription =>
      'Keep track of your screen time and make more room for what matters.';

  @override
  String get permissionsFinishSetup => 'Finish setting up Screenora';

  @override
  String get permissionsAllowAccess => 'Allow access';

  @override
  String get permissionsUsageBody =>
      'Usage access lets Screenora measure how long you spend in each app. Until then, every app shows 0 minutes and no limit can run out.';

  @override
  String get permissionsAllowUsage => 'Allow usage access';

  @override
  String get permissionsOverlayBody =>
      '“Display over other apps” lets Screenora cover an app once its limit, or your daily screen limit, is used up.';

  @override
  String get permissionsAllowOverlay => 'Allow display over apps';

  @override
  String get screenTimeTitle => 'Screen time';

  @override
  String get screenTimeWithinGoal => 'Within goal';

  @override
  String get screenTimeOverGoal => 'Over goal';

  @override
  String get screenTimeGoalReached => 'Goal reached';

  @override
  String get screenTimeToday => 'TODAY';

  @override
  String screenTimeOfGoal(String duration) {
    return 'of $duration daily goal';
  }

  @override
  String get screenTimeNoLimit => 'No daily limit';

  @override
  String get screenTimeSameAsYesterday => 'Same as yesterday';

  @override
  String screenTimeLessThanYesterday(int percent) {
    return '$percent% less than yesterday';
  }

  @override
  String screenTimeMoreThanYesterday(int percent) {
    return '$percent% more than yesterday';
  }

  @override
  String get screenTimeOver => ' over';

  @override
  String get screenTimeLeft => ' left';

  @override
  String get topAppsTitle => 'Top apps';

  @override
  String get topAppsAll => 'All apps';

  @override
  String get weeklyTitle => 'Weekly activity';

  @override
  String get weeklyAverage => 'Daily average';

  @override
  String get weeklyNoActivity => 'No activity yet';

  @override
  String get weeklyThisWeek => 'This week';

  @override
  String get weeklyLastWeek => 'Last week';

  @override
  String get appLimitsEyebrow => 'Digital boundaries';

  @override
  String get appLimitsDescription =>
      'Set a daily goal for each app and see how much time you’ve used.';

  @override
  String limitRuleRemoved(String app) {
    return '$app rule removed.';
  }

  @override
  String limitBlocked(String app) {
    return '$app blocked.';
  }

  @override
  String limitSaved(String app) {
    return '$app limit saved.';
  }

  @override
  String get appLimitsSearchHint => 'Find an app…';

  @override
  String get appLimitsNoneFound => 'No apps found';

  @override
  String get appLimitsTryAnother => 'Try another name or category.';

  @override
  String get appLimitsClearFilters => 'Clear filters';

  @override
  String get appLimitsActive => 'Active limits';

  @override
  String get appLimitsWithout => 'Apps without limits';

  @override
  String get appLimitsFootnote =>
      'When an app’s limit or your daily limit is used up, Screenora covers the app until tomorrow. This needs usage access and “Display over other apps”.';

  @override
  String get appLimitsEmptySection => 'No apps in this section.';

  @override
  String get appLimitsNoLimit => 'No limit';

  @override
  String get appLimitsSetLimit => 'Set limit';

  @override
  String appLimitsUsed(String category, String duration) {
    return '$category · $duration used';
  }

  @override
  String get dailyGoalTitle => 'Daily screen-time goal';

  @override
  String get dailyGoalAcrossApps => 'Across all apps';

  @override
  String get dailyGoalSetByParent => 'Set by your parent';

  @override
  String get dailyGoalUnlimited =>
      'Unlimited screen time · App-specific rules still apply';

  @override
  String get dailyGoalSave => 'Save goal';

  @override
  String limitEditorTitle(String app) {
    return '$app limit';
  }

  @override
  String limitEditorUsedToday(String category, String duration) {
    return '$category · $duration used today';
  }

  @override
  String get limitEditorAllowance => 'Daily allowance';

  @override
  String get limitEditorNote =>
      'Block completely or set a daily time allowance.';

  @override
  String get limitEditorSave => 'Save limit';

  @override
  String get limitEditorBlock => 'Block app';

  @override
  String get limitEditorUnblock => 'Unblock app';

  @override
  String get limitEditorRemove => 'Remove limit';

  @override
  String get schedulesEyebrow => 'Time away';

  @override
  String get schedulesDescription =>
      'Plan time away from your screen around the rhythm of your day.';

  @override
  String get schedulesYours => 'Your schedules';

  @override
  String get scheduleFormError =>
      'Enter a name, two different times, and at least one day.';

  @override
  String get scheduleNew => 'New schedule';

  @override
  String get scheduleEdit => 'Edit schedule';

  @override
  String get scheduleName => 'Schedule name';

  @override
  String get scheduleNameHint => 'e.g. Homework time';

  @override
  String get scheduleStartsAt => 'Starts at';

  @override
  String get scheduleEndsAt => 'Ends at';

  @override
  String get scheduleRepeatOn => 'Repeat on';

  @override
  String get scheduleApps => 'Apps in this schedule';

  @override
  String get scheduleSave => 'Save schedule';

  @override
  String get schedulesEmpty => 'No schedules yet.';

  @override
  String get schedulesFootnote =>
      'Schedules are saved here. They don’t block apps on your device.';

  @override
  String get scheduleActive => 'Active';

  @override
  String get schedulePaused => 'Paused';

  @override
  String weekdayScheduled(String day) {
    return '$day, scheduled';
  }

  @override
  String weekdayNotScheduled(String day) {
    return '$day, not scheduled';
  }

  @override
  String childSignOutTitle(String name) {
    return 'Sign $name out?';
  }

  @override
  String get childSignOutMessage =>
      'Their device will be unlinked and a new pairing code will be created.';

  @override
  String get childSignOut => 'Sign child out';

  @override
  String childRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String childRemoveMessage(String name) {
    return 'This deletes $name’s profile and all their rules.';
  }

  @override
  String get childRemove => 'Remove child';

  @override
  String get childNoLongerExists => 'This child profile no longer exists.';

  @override
  String get childDeviceControls => 'Device controls';

  @override
  String get childDeviceAlerts => 'Device alerts';

  @override
  String childDeviceAlertsDetail(String name) {
    return 'Alert me if $name’s device connection is lost.';
  }

  @override
  String childSchedules(String name) {
    return '$name’s schedules';
  }

  @override
  String get childrenEyebrow => 'Family space';

  @override
  String get childrenDescription =>
      'Set screen-time rules for each child and link their device.';

  @override
  String get childrenYours => 'Your children';

  @override
  String get childrenAdd => 'Add child';

  @override
  String get childrenEmptyTitle => 'No child profiles yet';

  @override
  String get childrenEmptyMessage =>
      'Add a child to set their screen-time rules and get a pairing code.';

  @override
  String get childrenFootnote =>
      'Until a backend is connected, family rules stay on this phone. They don’t sync to other devices or block apps.';

  @override
  String childrenDailyGoal(String duration) {
    return '$duration daily goal';
  }

  @override
  String childrenAppRules(String goal, int count) {
    return '$goal · $count app rules';
  }

  @override
  String get addChildTitle => 'Add a child';

  @override
  String get addChildName => 'Child’s name';

  @override
  String get addChildNameHint => 'e.g. Leo';

  @override
  String get addChildCreate => 'Create profile';

  @override
  String get pairingCodeCopied => 'Code copied.';

  @override
  String pairingLinkTitle(String name) {
    return 'Link $name’s device';
  }

  @override
  String get pairingInstructions =>
      'On the child’s phone, open Screenora, tap “Link a child device”, then scan this QR code or enter the pairing code.';

  @override
  String pairingQrLabel(String name) {
    return 'Pairing QR code for $name';
  }

  @override
  String usageOver(String duration) {
    return '$duration over';
  }

  @override
  String usageLeft(String duration) {
    return '$duration left';
  }

  @override
  String usageSemantics(String used, String limit) {
    return '$used of $limit used';
  }

  @override
  String get settingsEyebrow => 'Your space';

  @override
  String get settingsTitle => 'Preferences';

  @override
  String get settingsDescription =>
      'Make Screenora yours, from its colors to your reminders.';

  @override
  String get settingsChildrenEnabled =>
      'Children is now available in your navigation.';

  @override
  String get settingsYourSpace => 'Your space';

  @override
  String get settingsYourPersonalSpace => 'Your personal space';

  @override
  String get settingsViewChildProfile => 'View child profile';

  @override
  String get settingsViewProfile => 'View and manage your profile';

  @override
  String get settingsReminders => 'Schedule reminders';

  @override
  String get settingsRemindersDetail =>
      'Show upcoming schedules in your notification panel.';

  @override
  String get settingsFamily => 'Add children to your account';

  @override
  String get settingsFamilyDetail =>
      'Enable the Children tab to manage profiles, limits, and schedules.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle => 'Choose how Screenora looks on this device.';

  @override
  String get appearanceLightTheme => 'Light theme';

  @override
  String get appearanceDarkTheme => 'Dark theme';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceLightDetail => 'Warm and airy';

  @override
  String get appearanceDarkDetail => 'Cool and calm';

  @override
  String pairingNoCode(String name) {
    return 'No pairing code is active. Create one when $name’s phone is ready; it can be used once.';
  }

  @override
  String get pairingCreateCode => 'Create pairing code';

  @override
  String pairingExpiresAt(String time) {
    return 'Expires at $time';
  }

  @override
  String childLinkedDevice(String device) {
    return 'Linked phone: $device';
  }

  @override
  String childAppsPending(String name) {
    return '$name’s apps appear here once their phone is linked.';
  }

  @override
  String get familySaveFailed =>
      'Couldn’t save the change. Check your connection and try again.';

  @override
  String get familyModeFailed =>
      'Couldn’t change family mode. Check your connection and try again.';
}
