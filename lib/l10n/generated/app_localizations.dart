import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language Screenora uses.'**
  String get languageSectionSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @languageSystemDetail.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone ({language})'**
  String languageSystemDetail(Object language);

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @weekdayShortMonday.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayShortMonday;

  /// No description provided for @weekdayShortTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayShortTuesday;

  /// No description provided for @weekdayShortWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayShortWednesday;

  /// No description provided for @weekdayShortThursday.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayShortThursday;

  /// No description provided for @weekdayShortFriday.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayShortFriday;

  /// No description provided for @weekdayShortSaturday.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdayShortSaturday;

  /// No description provided for @weekdayShortSunday.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdayShortSunday;

  /// No description provided for @weekdayMiniMonday.
  ///
  /// In en, this message translates to:
  /// **'Mo'**
  String get weekdayMiniMonday;

  /// No description provided for @weekdayMiniTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tu'**
  String get weekdayMiniTuesday;

  /// No description provided for @weekdayMiniWednesday.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get weekdayMiniWednesday;

  /// No description provided for @weekdayMiniThursday.
  ///
  /// In en, this message translates to:
  /// **'Th'**
  String get weekdayMiniThursday;

  /// No description provided for @weekdayMiniFriday.
  ///
  /// In en, this message translates to:
  /// **'Fr'**
  String get weekdayMiniFriday;

  /// No description provided for @weekdayMiniSaturday.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get weekdayMiniSaturday;

  /// No description provided for @weekdayMiniSunday.
  ///
  /// In en, this message translates to:
  /// **'Su'**
  String get weekdayMiniSunday;

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDec;

  /// No description provided for @longDate.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {month} {day}'**
  String longDate(String weekday, String month, int day);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @longDuration.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr {minutes} min'**
  String longDuration(String hours, String minutes);

  /// No description provided for @hoursUnitShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hoursUnitShort;

  /// No description provided for @minutesUnitShort.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minutesUnitShort;

  /// No description provided for @hoursUnit.
  ///
  /// In en, this message translates to:
  /// **'hr'**
  String get hoursUnit;

  /// No description provided for @minutesUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesUnit;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// Write "true" if this language normally uses a 24-hour clock.
  ///
  /// In en, this message translates to:
  /// **'false'**
  String get use24HourClock;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabAppLimits.
  ///
  /// In en, this message translates to:
  /// **'App limits'**
  String get tabAppLimits;

  /// No description provided for @tabSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get tabSchedules;

  /// No description provided for @tabChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get tabChildren;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @childStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Connected · active'**
  String get childStatusActive;

  /// No description provided for @childStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Connected · offline'**
  String get childStatusIdle;

  /// No description provided for @childStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get childStatusDisconnected;

  /// No description provided for @daysNone.
  ///
  /// In en, this message translates to:
  /// **'No days selected'**
  String get daysNone;

  /// No description provided for @daysEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get daysEveryDay;

  /// No description provided for @daysWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Mon – Fri'**
  String get daysWeekdays;

  /// No description provided for @daysWeekend.
  ///
  /// In en, this message translates to:
  /// **'Sat – Sun'**
  String get daysWeekend;

  /// No description provided for @accountChild.
  ///
  /// In en, this message translates to:
  /// **'Child account'**
  String get accountChild;

  /// No description provided for @accountFamily.
  ///
  /// In en, this message translates to:
  /// **'Family account'**
  String get accountFamily;

  /// No description provided for @accountPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal account'**
  String get accountPersonal;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get categoryAll;

  /// No description provided for @categoryGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get categoryGames;

  /// No description provided for @categoryMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryMusic;

  /// No description provided for @categoryVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get categoryVideo;

  /// No description provided for @categoryPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get categoryPhotography;

  /// No description provided for @categorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get categorySocial;

  /// No description provided for @categoryNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get categoryNews;

  /// No description provided for @categoryMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get categoryMaps;

  /// No description provided for @categoryProductivity.
  ///
  /// In en, this message translates to:
  /// **'Productivity'**
  String get categoryProductivity;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// No description provided for @categoryMessaging.
  ///
  /// In en, this message translates to:
  /// **'Messaging'**
  String get categoryMessaging;

  /// No description provided for @categoryLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get categoryLifestyle;

  /// No description provided for @categoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get categoryUtilities;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get commonSignOut;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get commonNew;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get commonUnlimited;

  /// No description provided for @commonBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get commonBlocked;

  /// No description provided for @commonLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get commonLimitReached;

  /// No description provided for @commonParentManages.
  ///
  /// In en, this message translates to:
  /// **'Your parent manages these rules. You can see them here.'**
  String get commonParentManages;

  /// No description provided for @authEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL ACCOUNT'**
  String get authEyebrow;

  /// No description provided for @authCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateTitle;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A little more balance starts here.'**
  String get authCreateSubtitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Screenora workspace.'**
  String get authSignInSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get authFullNameHint;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get authEmailHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authSignUpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get authSignUpWithGoogle;

  /// No description provided for @authSignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authSignInWithGoogle;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authNewHere.
  ///
  /// In en, this message translates to:
  /// **'New to Screenora?'**
  String get authNewHere;

  /// No description provided for @authLinkChildDevice.
  ///
  /// In en, this message translates to:
  /// **'Link a child device'**
  String get authLinkChildDevice;

  /// No description provided for @authFullNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get authFullNameEmpty;

  /// No description provided for @authFullNameShort.
  ///
  /// In en, this message translates to:
  /// **'Full name must be at least 4 characters'**
  String get authFullNameShort;

  /// No description provided for @authFullNameChars.
  ///
  /// In en, this message translates to:
  /// **'Full name can only contain letters and spaces'**
  String get authFullNameChars;

  /// No description provided for @authEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEmailEmpty;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get authPasswordEmpty;

  /// No description provided for @authPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordShort;

  /// No description provided for @authPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter, one lowercase letter, and one number'**
  String get authPasswordWeak;

  /// No description provided for @authConfirmEmpty.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get authConfirmEmpty;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordMismatch;

  /// No description provided for @authBannerEyebrow.
  ///
  /// In en, this message translates to:
  /// **'A DIGITAL WELLBEING SPACE'**
  String get authBannerEyebrow;

  /// No description provided for @authBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'More life.\nLess screen.'**
  String get authBannerTitle;

  /// No description provided for @authBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Build a little more balance into your day, one habit at a time.'**
  String get authBannerBody;

  /// No description provided for @pairEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the pairing code from your parent.'**
  String get pairEnterCode;

  /// No description provided for @pairFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t link this device. Check your connection and try again.'**
  String get pairFailed;

  /// No description provided for @pairScanNotFound.
  ///
  /// In en, this message translates to:
  /// **'That code isn’t available here. Ask your parent for their pairing code.'**
  String get pairScanNotFound;

  /// No description provided for @pairCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'That code wasn’t found. Check it with your parent.'**
  String get pairCodeNotFound;

  /// No description provided for @pairEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CHILD ACCESS'**
  String get pairEyebrow;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Link your device'**
  String get pairTitle;

  /// No description provided for @pairSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code your parent shows you, or enter their pairing code below.'**
  String get pairSubtitle;

  /// No description provided for @pairCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get pairCodeLabel;

  /// No description provided for @pairCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Code from your parent’s app'**
  String get pairCodeHint;

  /// No description provided for @pairLinkDevice.
  ///
  /// In en, this message translates to:
  /// **'Link device'**
  String get pairLinkDevice;

  /// No description provided for @pairStopCamera.
  ///
  /// In en, this message translates to:
  /// **'Stop camera'**
  String get pairStopCamera;

  /// No description provided for @pairOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get pairOpenCamera;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get accountPasswordChanged;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this profile and its child profiles?'**
  String get accountDeleteMessage;

  /// No description provided for @accountKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get accountKeep;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeletePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get accountDeletePasswordTitle;

  /// No description provided for @accountDeletePasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'To permanently delete your account, enter its password.'**
  String get accountDeletePasswordMessage;

  /// No description provided for @accountShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get accountShowPassword;

  /// No description provided for @accountHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get accountHidePassword;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the account. Check your connection and try again.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @accountUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink this device?'**
  String get accountUnlinkTitle;

  /// No description provided for @accountUnlinkMessage.
  ///
  /// In en, this message translates to:
  /// **'You’ll need your parent’s pairing code to link it again.'**
  String get accountUnlinkMessage;

  /// No description provided for @accountUnlinkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unlink device'**
  String get accountUnlinkConfirm;

  /// No description provided for @accountProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get accountProfile;

  /// No description provided for @accountChildProfile.
  ///
  /// In en, this message translates to:
  /// **'Your child profile'**
  String get accountChildProfile;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetails;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountParentEmail.
  ///
  /// In en, this message translates to:
  /// **'Parent’s email'**
  String get accountParentEmail;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// No description provided for @accountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountChangePassword;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Check your connection and try again.'**
  String get authGoogleFailed;

  /// No description provided for @authGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t set up in this build.'**
  String get authGoogleNotConfigured;

  /// No description provided for @accountNoPassword.
  ///
  /// In en, this message translates to:
  /// **'Not set (Google)'**
  String get accountNoPassword;

  /// No description provided for @accountSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get accountSetPassword;

  /// No description provided for @accountPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Password set. You can now also sign in with your email.'**
  String get accountPasswordSet;

  /// No description provided for @accountDeleteGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'To confirm, you\'ll choose your Google account again.'**
  String get accountDeleteGoogleNote;

  /// No description provided for @accountNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get accountNewPassword;

  /// No description provided for @accountNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use a placeholder password'**
  String get accountNewPasswordHint;

  /// No description provided for @accountSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get accountSavePassword;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get accountCurrentPassword;

  /// No description provided for @accountCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get accountCurrentPasswordHint;

  /// No description provided for @accountConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get accountConfirmNewPassword;

  /// No description provided for @accountConfirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter the new password'**
  String get accountConfirmNewPasswordHint;

  /// No description provided for @accountShowPasswords.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get accountShowPasswords;

  /// No description provided for @accountHidePasswords.
  ///
  /// In en, this message translates to:
  /// **'Hide passwords'**
  String get accountHidePasswords;

  /// No description provided for @accountPasswordSameAsOld.
  ///
  /// In en, this message translates to:
  /// **'The new password must be different from the current one'**
  String get accountPasswordSameAsOld;

  /// No description provided for @accountPasswordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change the password. Check your connection and try again.'**
  String get accountPasswordChangeFailed;

  /// No description provided for @accountParentManages.
  ///
  /// In en, this message translates to:
  /// **'Your parent manages your profile and screen-time settings.'**
  String get accountParentManages;

  /// No description provided for @accountActions.
  ///
  /// In en, this message translates to:
  /// **'Account actions'**
  String get accountActions;

  /// No description provided for @accountUnlinkDevice.
  ///
  /// In en, this message translates to:
  /// **'Unlink this device'**
  String get accountUnlinkDevice;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your data couldn’t be loaded. Check your connection and try again.'**
  String get loadErrorMessage;

  /// No description provided for @loadErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get loadErrorRetry;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnread(int count);

  /// No description provided for @notificationsCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up'**
  String get notificationsCaughtUp;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications to show.'**
  String get notificationsEmpty;

  /// No description provided for @notificationTimeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get notificationTimeUpcoming;

  /// No description provided for @notificationTimeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationTimeToday;

  /// No description provided for @notificationLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} reached its limit'**
  String notificationLimitTitle(String app);

  /// No description provided for @notificationLimitDetail.
  ///
  /// In en, this message translates to:
  /// **'You’ve used {duration} today.'**
  String notificationLimitDetail(String duration);

  /// No description provided for @profileSheetPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSheetPreferences;

  /// No description provided for @overviewHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String overviewHello(String name);

  /// No description provided for @overviewGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String overviewGreeting(String greeting, String name);

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'A little more balance.'**
  String get overviewTitle;

  /// No description provided for @overviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your screen time and make more room for what matters.'**
  String get overviewDescription;

  /// No description provided for @permissionsFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up Screenora'**
  String get permissionsFinishSetup;

  /// No description provided for @permissionsAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get permissionsAllowAccess;

  /// No description provided for @permissionsUsageBody.
  ///
  /// In en, this message translates to:
  /// **'Usage access lets Screenora measure how long you spend in each app. Until then, every app shows 0 minutes and no limit can run out.'**
  String get permissionsUsageBody;

  /// No description provided for @permissionsAllowUsage.
  ///
  /// In en, this message translates to:
  /// **'Allow usage access'**
  String get permissionsAllowUsage;

  /// No description provided for @permissionsOverlayBody.
  ///
  /// In en, this message translates to:
  /// **'“Display over other apps” lets Screenora cover an app once its limit, or your daily screen limit, is used up.'**
  String get permissionsOverlayBody;

  /// No description provided for @permissionsAllowOverlay.
  ///
  /// In en, this message translates to:
  /// **'Allow display over apps'**
  String get permissionsAllowOverlay;

  /// No description provided for @screenTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get screenTimeTitle;

  /// No description provided for @screenTimeWithinGoal.
  ///
  /// In en, this message translates to:
  /// **'Within goal'**
  String get screenTimeWithinGoal;

  /// No description provided for @screenTimeOverGoal.
  ///
  /// In en, this message translates to:
  /// **'Over goal'**
  String get screenTimeOverGoal;

  /// No description provided for @screenTimeGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get screenTimeGoalReached;

  /// No description provided for @screenTimeToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get screenTimeToday;

  /// No description provided for @screenTimeOfGoal.
  ///
  /// In en, this message translates to:
  /// **'of {duration} daily goal'**
  String screenTimeOfGoal(String duration);

  /// No description provided for @screenTimeNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No daily limit'**
  String get screenTimeNoLimit;

  /// No description provided for @screenTimeSameAsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Same as yesterday'**
  String get screenTimeSameAsYesterday;

  /// No description provided for @screenTimeLessThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than yesterday'**
  String screenTimeLessThanYesterday(int percent);

  /// No description provided for @screenTimeMoreThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than yesterday'**
  String screenTimeMoreThanYesterday(int percent);

  /// No description provided for @screenTimeOver.
  ///
  /// In en, this message translates to:
  /// **' over'**
  String get screenTimeOver;

  /// No description provided for @screenTimeLeft.
  ///
  /// In en, this message translates to:
  /// **' left'**
  String get screenTimeLeft;

  /// No description provided for @topAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Top apps'**
  String get topAppsTitle;

  /// No description provided for @topAppsAll.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get topAppsAll;

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly activity'**
  String get weeklyTitle;

  /// No description provided for @weeklyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get weeklyAverage;

  /// No description provided for @weeklyNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get weeklyNoActivity;

  /// No description provided for @weeklyThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weeklyThisWeek;

  /// No description provided for @weeklyLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get weeklyLastWeek;

  /// No description provided for @appLimitsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Digital boundaries'**
  String get appLimitsEyebrow;

  /// No description provided for @appLimitsDescription.
  ///
  /// In en, this message translates to:
  /// **'Set a daily goal for each app and see how much time you’ve used.'**
  String get appLimitsDescription;

  /// No description provided for @limitRuleRemoved.
  ///
  /// In en, this message translates to:
  /// **'{app} rule removed.'**
  String limitRuleRemoved(String app);

  /// No description provided for @limitBlocked.
  ///
  /// In en, this message translates to:
  /// **'{app} blocked.'**
  String limitBlocked(String app);

  /// No description provided for @limitSaved.
  ///
  /// In en, this message translates to:
  /// **'{app} limit saved.'**
  String limitSaved(String app);

  /// No description provided for @appLimitsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find an app…'**
  String get appLimitsSearchHint;

  /// No description provided for @appLimitsNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No apps found'**
  String get appLimitsNoneFound;

  /// No description provided for @appLimitsTryAnother.
  ///
  /// In en, this message translates to:
  /// **'Try another name or category.'**
  String get appLimitsTryAnother;

  /// No description provided for @appLimitsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get appLimitsClearFilters;

  /// No description provided for @appLimitsActive.
  ///
  /// In en, this message translates to:
  /// **'Active limits'**
  String get appLimitsActive;

  /// No description provided for @appLimitsWithout.
  ///
  /// In en, this message translates to:
  /// **'Apps without limits'**
  String get appLimitsWithout;

  /// No description provided for @appLimitsFootnote.
  ///
  /// In en, this message translates to:
  /// **'When an app’s limit or your daily limit is used up, Screenora covers the app until tomorrow. This needs usage access and “Display over other apps”.'**
  String get appLimitsFootnote;

  /// No description provided for @appLimitsEmptySection.
  ///
  /// In en, this message translates to:
  /// **'No apps in this section.'**
  String get appLimitsEmptySection;

  /// No description provided for @appLimitsNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get appLimitsNoLimit;

  /// No description provided for @appLimitsSetLimit.
  ///
  /// In en, this message translates to:
  /// **'Set limit'**
  String get appLimitsSetLimit;

  /// No description provided for @appLimitsUsed.
  ///
  /// In en, this message translates to:
  /// **'{category} · {duration} used'**
  String appLimitsUsed(String category, String duration);

  /// No description provided for @dailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily screen-time goal'**
  String get dailyGoalTitle;

  /// No description provided for @dailyGoalAcrossApps.
  ///
  /// In en, this message translates to:
  /// **'Across all apps'**
  String get dailyGoalAcrossApps;

  /// No description provided for @dailyGoalSetByParent.
  ///
  /// In en, this message translates to:
  /// **'Set by your parent'**
  String get dailyGoalSetByParent;

  /// No description provided for @dailyGoalUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited screen time · App-specific rules still apply'**
  String get dailyGoalUnlimited;

  /// No description provided for @dailyGoalSave.
  ///
  /// In en, this message translates to:
  /// **'Save goal'**
  String get dailyGoalSave;

  /// No description provided for @limitEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} limit'**
  String limitEditorTitle(String app);

  /// No description provided for @limitEditorUsedToday.
  ///
  /// In en, this message translates to:
  /// **'{category} · {duration} used today'**
  String limitEditorUsedToday(String category, String duration);

  /// No description provided for @limitEditorAllowance.
  ///
  /// In en, this message translates to:
  /// **'Daily allowance'**
  String get limitEditorAllowance;

  /// No description provided for @limitEditorNote.
  ///
  /// In en, this message translates to:
  /// **'Block completely or set a daily time allowance.'**
  String get limitEditorNote;

  /// No description provided for @limitEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save limit'**
  String get limitEditorSave;

  /// No description provided for @limitEditorBlock.
  ///
  /// In en, this message translates to:
  /// **'Block app'**
  String get limitEditorBlock;

  /// No description provided for @limitEditorUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock app'**
  String get limitEditorUnblock;

  /// No description provided for @limitEditorRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove limit'**
  String get limitEditorRemove;

  /// No description provided for @schedulesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Time away'**
  String get schedulesEyebrow;

  /// No description provided for @schedulesDescription.
  ///
  /// In en, this message translates to:
  /// **'Plan time away from your screen around the rhythm of your day.'**
  String get schedulesDescription;

  /// No description provided for @schedulesYours.
  ///
  /// In en, this message translates to:
  /// **'Your schedules'**
  String get schedulesYours;

  /// No description provided for @scheduleFormError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name, two different times, and at least one day.'**
  String get scheduleFormError;

  /// No description provided for @scheduleNew.
  ///
  /// In en, this message translates to:
  /// **'New schedule'**
  String get scheduleNew;

  /// No description provided for @scheduleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit schedule'**
  String get scheduleEdit;

  /// No description provided for @scheduleName.
  ///
  /// In en, this message translates to:
  /// **'Schedule name'**
  String get scheduleName;

  /// No description provided for @scheduleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Homework time'**
  String get scheduleNameHint;

  /// No description provided for @scheduleStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get scheduleStartsAt;

  /// No description provided for @scheduleEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends at'**
  String get scheduleEndsAt;

  /// No description provided for @scheduleRepeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get scheduleRepeatOn;

  /// No description provided for @scheduleApps.
  ///
  /// In en, this message translates to:
  /// **'Apps in this schedule'**
  String get scheduleApps;

  /// No description provided for @scheduleSave.
  ///
  /// In en, this message translates to:
  /// **'Save schedule'**
  String get scheduleSave;

  /// No description provided for @schedulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No schedules yet.'**
  String get schedulesEmpty;

  /// No description provided for @schedulesFootnote.
  ///
  /// In en, this message translates to:
  /// **'Schedules are saved here. They don’t block apps on your device.'**
  String get schedulesFootnote;

  /// No description provided for @scheduleActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get scheduleActive;

  /// No description provided for @schedulePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get schedulePaused;

  /// No description provided for @weekdayScheduled.
  ///
  /// In en, this message translates to:
  /// **'{day}, scheduled'**
  String weekdayScheduled(String day);

  /// No description provided for @weekdayNotScheduled.
  ///
  /// In en, this message translates to:
  /// **'{day}, not scheduled'**
  String weekdayNotScheduled(String day);

  /// No description provided for @childSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign {name} out?'**
  String childSignOutTitle(String name);

  /// No description provided for @childSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Their device will be unlinked and a new pairing code will be created.'**
  String get childSignOutMessage;

  /// No description provided for @childSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign child out'**
  String get childSignOut;

  /// No description provided for @childRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String childRemoveTitle(String name);

  /// No description provided for @childRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes {name}’s profile and all their rules.'**
  String childRemoveMessage(String name);

  /// No description provided for @childRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove child'**
  String get childRemove;

  /// No description provided for @childNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This child profile no longer exists.'**
  String get childNoLongerExists;

  /// No description provided for @childDeviceControls.
  ///
  /// In en, this message translates to:
  /// **'Device controls'**
  String get childDeviceControls;

  /// No description provided for @childDeviceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Device alerts'**
  String get childDeviceAlerts;

  /// No description provided for @childDeviceAlertsDetail.
  ///
  /// In en, this message translates to:
  /// **'Alert me if {name}’s device connection is lost.'**
  String childDeviceAlertsDetail(String name);

  /// No description provided for @childSchedules.
  ///
  /// In en, this message translates to:
  /// **'{name}’s schedules'**
  String childSchedules(String name);

  /// No description provided for @childrenEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Family space'**
  String get childrenEyebrow;

  /// No description provided for @childrenDescription.
  ///
  /// In en, this message translates to:
  /// **'Set screen-time rules for each child and link their device.'**
  String get childrenDescription;

  /// No description provided for @childrenYours.
  ///
  /// In en, this message translates to:
  /// **'Your children'**
  String get childrenYours;

  /// No description provided for @childrenAdd.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get childrenAdd;

  /// No description provided for @childrenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No child profiles yet'**
  String get childrenEmptyTitle;

  /// No description provided for @childrenEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a child to set their screen-time rules and get a pairing code.'**
  String get childrenEmptyMessage;

  /// No description provided for @childrenFootnote.
  ///
  /// In en, this message translates to:
  /// **'Until a backend is connected, family rules stay on this phone. They don’t sync to other devices or block apps.'**
  String get childrenFootnote;

  /// No description provided for @childrenDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'{duration} daily goal'**
  String childrenDailyGoal(String duration);

  /// No description provided for @childrenAppRules.
  ///
  /// In en, this message translates to:
  /// **'{goal} · {count} app rules'**
  String childrenAppRules(String goal, int count);

  /// No description provided for @addChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addChildTitle;

  /// No description provided for @addChildName.
  ///
  /// In en, this message translates to:
  /// **'Child’s name'**
  String get addChildName;

  /// No description provided for @addChildNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Leo'**
  String get addChildNameHint;

  /// No description provided for @addChildCreate.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get addChildCreate;

  /// No description provided for @pairingCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get pairingCodeCopied;

  /// No description provided for @pairingLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link {name}’s device'**
  String pairingLinkTitle(String name);

  /// No description provided for @pairingInstructions.
  ///
  /// In en, this message translates to:
  /// **'On the child’s phone, open Screenora, tap “Link a child device”, then scan this QR code or enter the pairing code.'**
  String get pairingInstructions;

  /// No description provided for @pairingQrLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing QR code for {name}'**
  String pairingQrLabel(String name);

  /// No description provided for @usageOver.
  ///
  /// In en, this message translates to:
  /// **'{duration} over'**
  String usageOver(String duration);

  /// No description provided for @usageLeft.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String usageLeft(String duration);

  /// No description provided for @usageSemantics.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} used'**
  String usageSemantics(String used, String limit);

  /// No description provided for @settingsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get settingsEyebrow;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsTitle;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Make Screenora yours, from its colors to your reminders.'**
  String get settingsDescription;

  /// No description provided for @settingsChildrenEnabled.
  ///
  /// In en, this message translates to:
  /// **'Children is now available in your navigation.'**
  String get settingsChildrenEnabled;

  /// No description provided for @settingsYourSpace.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get settingsYourSpace;

  /// No description provided for @settingsYourPersonalSpace.
  ///
  /// In en, this message translates to:
  /// **'Your personal space'**
  String get settingsYourPersonalSpace;

  /// No description provided for @settingsViewChildProfile.
  ///
  /// In en, this message translates to:
  /// **'View child profile'**
  String get settingsViewChildProfile;

  /// No description provided for @settingsViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View and manage your profile'**
  String get settingsViewProfile;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Schedule reminders'**
  String get settingsReminders;

  /// No description provided for @settingsRemindersDetail.
  ///
  /// In en, this message translates to:
  /// **'Show upcoming schedules in your notification panel.'**
  String get settingsRemindersDetail;

  /// No description provided for @settingsFamily.
  ///
  /// In en, this message translates to:
  /// **'Add children to your account'**
  String get settingsFamily;

  /// No description provided for @settingsFamilyDetail.
  ///
  /// In en, this message translates to:
  /// **'Enable the Children tab to manage profiles, limits, and schedules.'**
  String get settingsFamilyDetail;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how Screenora looks on this device.'**
  String get appearanceSubtitle;

  /// No description provided for @appearanceLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get appearanceLightTheme;

  /// No description provided for @appearanceDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get appearanceDarkTheme;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceLightDetail.
  ///
  /// In en, this message translates to:
  /// **'Warm and airy'**
  String get appearanceLightDetail;

  /// No description provided for @appearanceDarkDetail.
  ///
  /// In en, this message translates to:
  /// **'Cool and calm'**
  String get appearanceDarkDetail;

  /// No description provided for @pairingNoCode.
  ///
  /// In en, this message translates to:
  /// **'No pairing code is active. Create one when {name}’s phone is ready; it can be used once.'**
  String pairingNoCode(String name);

  /// No description provided for @pairingCreateCode.
  ///
  /// In en, this message translates to:
  /// **'Create pairing code'**
  String get pairingCreateCode;

  /// No description provided for @pairingExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires at {time}'**
  String pairingExpiresAt(String time);

  /// No description provided for @childLinkedDevice.
  ///
  /// In en, this message translates to:
  /// **'Linked phone: {device}'**
  String childLinkedDevice(String device);

  /// No description provided for @childAppsPending.
  ///
  /// In en, this message translates to:
  /// **'{name}’s apps appear here once their phone is linked.'**
  String childAppsPending(String name);

  /// No description provided for @familySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the change. Check your connection and try again.'**
  String get familySaveFailed;

  /// No description provided for @familyModeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change family mode. Check your connection and try again.'**
  String get familyModeFailed;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
