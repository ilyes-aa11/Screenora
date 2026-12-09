// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageSectionTitle => 'اللغة';

  @override
  String get languageSectionSubtitle => 'اختر اللغة التي يستخدمها Screenora.';

  @override
  String get languageSystem => 'لغة الهاتف';

  @override
  String languageSystemDetail(Object language) {
    return 'تتبع هاتفك ($language)';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get weekdayShortMonday => 'اثنين';

  @override
  String get weekdayShortTuesday => 'ثلاثاء';

  @override
  String get weekdayShortWednesday => 'أربعاء';

  @override
  String get weekdayShortThursday => 'خميس';

  @override
  String get weekdayShortFriday => 'جمعة';

  @override
  String get weekdayShortSaturday => 'سبت';

  @override
  String get weekdayShortSunday => 'أحد';

  @override
  String get weekdayMiniMonday => 'ن';

  @override
  String get weekdayMiniTuesday => 'ث';

  @override
  String get weekdayMiniWednesday => 'ر';

  @override
  String get weekdayMiniThursday => 'خ';

  @override
  String get weekdayMiniFriday => 'ج';

  @override
  String get weekdayMiniSaturday => 'س';

  @override
  String get weekdayMiniSunday => 'ح';

  @override
  String get monthJan => 'يناير';

  @override
  String get monthFeb => 'فبراير';

  @override
  String get monthMar => 'مارس';

  @override
  String get monthApr => 'أبريل';

  @override
  String get monthMay => 'مايو';

  @override
  String get monthJun => 'يونيو';

  @override
  String get monthJul => 'يوليو';

  @override
  String get monthAug => 'أغسطس';

  @override
  String get monthSep => 'سبتمبر';

  @override
  String get monthOct => 'أكتوبر';

  @override
  String get monthNov => 'نوفمبر';

  @override
  String get monthDec => 'ديسمبر';

  @override
  String longDate(String weekday, String month, int day) {
    return '$weekday، $day $month';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durationHours(int hours) {
    return '$hours س';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String longDuration(String hours, String minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get hoursUnitShort => 'س';

  @override
  String get minutesUnitShort => 'د';

  @override
  String get hoursUnit => 'س';

  @override
  String get minutesUnit => 'د';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get use24HourClock => 'false';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String get tabOverview => 'نظرة عامة';

  @override
  String get tabAppLimits => 'حدود التطبيقات';

  @override
  String get tabSchedules => 'الجداول';

  @override
  String get tabChildren => 'الأطفال';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get childStatusActive => 'متصل · نشط';

  @override
  String get childStatusIdle => 'متصل · غير نشط';

  @override
  String get childStatusDisconnected => 'غير متصل';

  @override
  String get daysNone => 'لم يتم اختيار أي يوم';

  @override
  String get daysEveryDay => 'كل يوم';

  @override
  String get daysWeekdays => 'الاثنين – الجمعة';

  @override
  String get daysWeekend => 'السبت – الأحد';

  @override
  String get accountChild => 'حساب طفل';

  @override
  String get accountFamily => 'حساب عائلي';

  @override
  String get accountPersonal => 'حساب شخصي';

  @override
  String get categoryAll => 'كل التطبيقات';

  @override
  String get categoryGames => 'ألعاب';

  @override
  String get categoryMusic => 'موسيقى';

  @override
  String get categoryVideo => 'فيديو';

  @override
  String get categoryPhotography => 'تصوير';

  @override
  String get categorySocial => 'تواصل اجتماعي';

  @override
  String get categoryNews => 'أخبار';

  @override
  String get categoryMaps => 'خرائط';

  @override
  String get categoryProductivity => 'إنتاجية';

  @override
  String get categoryEntertainment => 'ترفيه';

  @override
  String get categoryEducation => 'تعليم';

  @override
  String get categoryTravel => 'سفر';

  @override
  String get categoryMessaging => 'مراسلة';

  @override
  String get categoryLifestyle => 'أسلوب حياة';

  @override
  String get categoryUtilities => 'أدوات';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSignOut => 'تسجيل الخروج';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonRemove => 'إزالة';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonNew => 'جديد';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonUnlimited => 'غير محدود';

  @override
  String get commonBlocked => 'محظور';

  @override
  String get commonLimitReached => 'تم بلوغ الحد';

  @override
  String get commonParentManages =>
      'يدير والدك هذه القواعد. يمكنك الاطلاع عليها هنا.';

  @override
  String get authEyebrow => 'حساب شخصي';

  @override
  String get authCreateTitle => 'أنشئ حسابك';

  @override
  String get authWelcomeBack => 'مرحبًا بعودتك';

  @override
  String get authCreateSubtitle => 'المزيد من التوازن يبدأ من هنا.';

  @override
  String get authSignInSubtitle => 'سجّل الدخول إلى مساحتك في Screenora.';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'اسمك الكامل';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'you@example.com';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authOr => 'أو';

  @override
  String get authSignUpWithGoogle => 'التسجيل باستخدام Google';

  @override
  String get authSignInWithGoogle => 'تسجيل الدخول باستخدام Google';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authNewHere => 'جديد على Screenora؟';

  @override
  String get authLinkChildDevice => 'ربط جهاز طفل';

  @override
  String get authFullNameEmpty => 'أدخل اسمك الكامل';

  @override
  String get authFullNameShort =>
      'يجب أن يتكون الاسم الكامل من 4 أحرف على الأقل';

  @override
  String get authFullNameChars =>
      'يمكن أن يحتوي الاسم الكامل على أحرف ومسافات فقط';

  @override
  String get authEmailEmpty => 'أدخل بريدك الإلكتروني';

  @override
  String get authEmailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get authPasswordEmpty => 'أدخل كلمة مرور';

  @override
  String get authPasswordShort =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get authPasswordWeak =>
      'يجب أن تحتوي كلمة المرور على حرف كبير وحرف صغير ورقم واحد على الأقل';

  @override
  String get authConfirmEmpty => 'أكّد كلمة المرور';

  @override
  String get authPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authBannerEyebrow => 'مساحة للرفاهية الرقمية';

  @override
  String get authBannerTitle => 'حياة أكثر.\nشاشة أقل.';

  @override
  String get authBannerBody =>
      'أضف المزيد من التوازن إلى يومك، عادةً تلو الأخرى.';

  @override
  String get pairEnterCode => 'أدخل رمز الربط الذي أعطاك إياه والدك.';

  @override
  String get pairFailed =>
      'تعذّر ربط هذا الجهاز. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get pairScanNotFound =>
      'هذا الرمز غير متاح هنا. اطلب من والدك رمز الربط.';

  @override
  String get pairCodeNotFound =>
      'لم يتم العثور على هذا الرمز. تحقق منه مع والدك.';

  @override
  String get pairEyebrow => 'دخول الطفل';

  @override
  String get pairTitle => 'اربط جهازك';

  @override
  String get pairSubtitle =>
      'امسح رمز QR الذي يعرضه عليك والدك، أو أدخل رمز الربط أدناه.';

  @override
  String get pairCodeLabel => 'رمز الربط';

  @override
  String get pairCodeHint => 'الرمز من تطبيق والدك';

  @override
  String get pairLinkDevice => 'ربط الجهاز';

  @override
  String get pairStopCamera => 'إيقاف الكاميرا';

  @override
  String get pairOpenCamera => 'فتح الكاميرا';

  @override
  String get accountPasswordChanged => 'تم تغيير كلمة المرور.';

  @override
  String get accountDeleteTitle => 'حذف الحساب؟';

  @override
  String get accountDeleteMessage =>
      'هل تريد حذف هذا الملف وملفات الأطفال التابعة له؟';

  @override
  String get accountKeep => 'الاحتفاظ بالحساب';

  @override
  String get accountDelete => 'حذف الحساب';

  @override
  String get accountDeletePasswordTitle => 'أدخل كلمة المرور';

  @override
  String get accountDeletePasswordMessage =>
      'لحذف حسابك نهائيًا، أدخل كلمة المرور الخاصة به.';

  @override
  String get accountShowPassword => 'إظهار كلمة المرور';

  @override
  String get accountHidePassword => 'إخفاء كلمة المرور';

  @override
  String get accountDeleteFailed =>
      'تعذّر حذف الحساب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountDeleted => 'تم حذف الحساب';

  @override
  String get accountUnlinkTitle => 'إلغاء ربط هذا الجهاز؟';

  @override
  String get accountUnlinkMessage =>
      'ستحتاج إلى رمز الربط من والدك لربطه مرة أخرى.';

  @override
  String get accountUnlinkConfirm => 'إلغاء ربط الجهاز';

  @override
  String get accountProfile => 'الملف الشخصي';

  @override
  String get accountChildProfile => 'ملفك كطفل';

  @override
  String get accountDetails => 'تفاصيل الحساب';

  @override
  String get accountName => 'الاسم';

  @override
  String get accountParentEmail => 'بريد الوالد';

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get accountPassword => 'كلمة المرور';

  @override
  String get accountChangePassword => 'تغيير كلمة المرور';

  @override
  String get authGoogleFailed =>
      'تعذّر تسجيل الدخول باستخدام Google. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get authGoogleNotConfigured =>
      'تسجيل الدخول باستخدام Google غير مُعدّ في هذا الإصدار.';

  @override
  String get accountNoPassword => 'غير مُعيّنة (Google)';

  @override
  String get accountSetPassword => 'تعيين كلمة المرور';

  @override
  String get accountPasswordSet =>
      'تم تعيين كلمة المرور. يمكنك الآن تسجيل الدخول ببريدك الإلكتروني أيضًا.';

  @override
  String get accountDeleteGoogleNote =>
      'للتأكيد، ستختار حساب Google الخاص بك مرة أخرى.';

  @override
  String get accountNewPassword => 'كلمة مرور جديدة';

  @override
  String get accountNewPasswordHint => 'استخدم كلمة مرور مؤقتة';

  @override
  String get accountSavePassword => 'حفظ كلمة المرور';

  @override
  String get accountCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get accountCurrentPasswordHint => 'أدخل كلمة المرور الحالية';

  @override
  String get accountConfirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get accountConfirmNewPasswordHint => 'أعد إدخال كلمة المرور الجديدة';

  @override
  String get accountShowPasswords => 'إظهار كلمات المرور';

  @override
  String get accountHidePasswords => 'إخفاء كلمات المرور';

  @override
  String get accountPasswordSameAsOld =>
      'يجب أن تختلف كلمة المرور الجديدة عن الحالية';

  @override
  String get accountPasswordChangeFailed =>
      'تعذّر تغيير كلمة المرور. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountParentManages =>
      'يدير والدك ملفك الشخصي وإعدادات وقت الشاشة.';

  @override
  String get accountActions => 'إجراءات الحساب';

  @override
  String get accountUnlinkDevice => 'إلغاء ربط هذا الجهاز';

  @override
  String get loadErrorTitle => 'حدث خطأ ما';

  @override
  String get loadErrorMessage =>
      'تعذّر تحميل بياناتك. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get loadErrorRetry => 'حاول مرة أخرى';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsUnread(int count) {
    return '$count غير مقروءة';
  }

  @override
  String get notificationsCaughtUp => 'لا يوجد جديد';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات لعرضها.';

  @override
  String get notificationTimeUpcoming => 'قريبًا';

  @override
  String get notificationTimeToday => 'اليوم';

  @override
  String notificationLimitTitle(String app) {
    return 'بلغ $app حده';
  }

  @override
  String notificationLimitDetail(String duration) {
    return 'استخدمته لمدة $duration اليوم.';
  }

  @override
  String get profileSheetPreferences => 'التفضيلات';

  @override
  String overviewHello(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String overviewGreeting(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String get overviewTitle => 'المزيد من التوازن.';

  @override
  String get overviewDescription =>
      'تابع وقت الشاشة وأفسح المجال لما يهمك حقًا.';

  @override
  String get permissionsFinishSetup => 'أكمل إعداد Screenora';

  @override
  String get permissionsAllowAccess => 'السماح بالوصول';

  @override
  String get permissionsUsageBody =>
      'يتيح الوصول إلى بيانات الاستخدام لـ Screenora قياس الوقت الذي تقضيه في كل تطبيق. حتى ذلك الحين، يعرض كل تطبيق 0 دقيقة ولا يمكن بلوغ أي حد.';

  @override
  String get permissionsAllowUsage => 'السماح بالوصول إلى الاستخدام';

  @override
  String get permissionsOverlayBody =>
      'يتيح «الظهور فوق التطبيقات الأخرى» لـ Screenora تغطية التطبيق عند انتهاء حده أو حدك اليومي لوقت الشاشة.';

  @override
  String get permissionsAllowOverlay => 'السماح بالظهور فوق التطبيقات';

  @override
  String get screenTimeTitle => 'وقت الشاشة';

  @override
  String get screenTimeWithinGoal => 'ضمن الهدف';

  @override
  String get screenTimeOverGoal => 'تجاوز الهدف';

  @override
  String get screenTimeGoalReached => 'تم بلوغ الهدف';

  @override
  String get screenTimeToday => 'اليوم';

  @override
  String screenTimeOfGoal(String duration) {
    return 'من هدف يومي قدره $duration';
  }

  @override
  String get screenTimeNoLimit => 'لا يوجد حد يومي';

  @override
  String get screenTimeSameAsYesterday => 'مثل الأمس';

  @override
  String screenTimeLessThanYesterday(int percent) {
    return 'أقل من الأمس بـ $percent%';
  }

  @override
  String screenTimeMoreThanYesterday(int percent) {
    return 'أكثر من الأمس بـ $percent%';
  }

  @override
  String get screenTimeOver => ' زيادة';

  @override
  String get screenTimeLeft => ' متبقية';

  @override
  String get topAppsTitle => 'الأكثر استخدامًا';

  @override
  String get topAppsAll => 'كل التطبيقات';

  @override
  String get weeklyTitle => 'النشاط الأسبوعي';

  @override
  String get weeklyAverage => 'المتوسط اليومي';

  @override
  String get weeklyNoActivity => 'لا يوجد نشاط بعد';

  @override
  String get weeklyThisWeek => 'هذا الأسبوع';

  @override
  String get weeklyLastWeek => 'الأسبوع الماضي';

  @override
  String get appLimitsEyebrow => 'حدود رقمية';

  @override
  String get appLimitsDescription =>
      'حدّد هدفًا يوميًا لكل تطبيق واطّلع على الوقت الذي استخدمته.';

  @override
  String limitRuleRemoved(String app) {
    return 'تمت إزالة قاعدة $app.';
  }

  @override
  String limitBlocked(String app) {
    return 'تم حظر $app.';
  }

  @override
  String limitSaved(String app) {
    return 'تم حفظ حد $app.';
  }

  @override
  String get appLimitsSearchHint => 'ابحث عن تطبيق…';

  @override
  String get appLimitsNoneFound => 'لم يتم العثور على تطبيقات';

  @override
  String get appLimitsTryAnother => 'جرّب اسمًا أو فئة أخرى.';

  @override
  String get appLimitsClearFilters => 'مسح عوامل التصفية';

  @override
  String get appLimitsActive => 'حدود نشطة';

  @override
  String get appLimitsWithout => 'تطبيقات بدون حدود';

  @override
  String get appLimitsFootnote =>
      'عند انتهاء حد التطبيق أو حدك اليومي، يغطي Screenora التطبيق حتى الغد. يتطلب ذلك الوصول إلى الاستخدام و«الظهور فوق التطبيقات الأخرى».';

  @override
  String get appLimitsEmptySection => 'لا توجد تطبيقات في هذا القسم.';

  @override
  String get appLimitsNoLimit => 'بدون حد';

  @override
  String get appLimitsSetLimit => 'تعيين حد';

  @override
  String appLimitsUsed(String category, String duration) {
    return '$category · استُخدم $duration';
  }

  @override
  String get dailyGoalTitle => 'الهدف اليومي لوقت الشاشة';

  @override
  String get dailyGoalAcrossApps => 'لكل التطبيقات';

  @override
  String get dailyGoalSetByParent => 'حدده والدك';

  @override
  String get dailyGoalUnlimited =>
      'وقت شاشة غير محدود · تبقى قواعد التطبيقات سارية';

  @override
  String get dailyGoalSave => 'حفظ الهدف';

  @override
  String limitEditorTitle(String app) {
    return 'حد $app';
  }

  @override
  String limitEditorUsedToday(String category, String duration) {
    return '$category · استُخدم $duration اليوم';
  }

  @override
  String get limitEditorAllowance => 'الوقت المسموح يوميًا';

  @override
  String get limitEditorNote =>
      'احظر التطبيق تمامًا أو حدّد وقتًا يوميًا مسموحًا.';

  @override
  String get limitEditorSave => 'حفظ الحد';

  @override
  String get limitEditorBlock => 'حظر التطبيق';

  @override
  String get limitEditorUnblock => 'إلغاء حظر التطبيق';

  @override
  String get limitEditorRemove => 'إزالة الحد';

  @override
  String get schedulesEyebrow => 'وقت بعيد عن الشاشة';

  @override
  String get schedulesDescription =>
      'خطّط لوقت بعيد عن شاشتك بما يناسب إيقاع يومك.';

  @override
  String get schedulesYours => 'جداولك';

  @override
  String get scheduleFormError =>
      'أدخل اسمًا ووقتين مختلفين ويومًا واحدًا على الأقل.';

  @override
  String get scheduleNew => 'جدول جديد';

  @override
  String get scheduleEdit => 'تعديل الجدول';

  @override
  String get scheduleName => 'اسم الجدول';

  @override
  String get scheduleNameHint => 'مثال: وقت الواجبات';

  @override
  String get scheduleStartsAt => 'يبدأ في';

  @override
  String get scheduleEndsAt => 'ينتهي في';

  @override
  String get scheduleRepeatOn => 'التكرار في';

  @override
  String get scheduleApps => 'التطبيقات في هذا الجدول';

  @override
  String get scheduleSave => 'حفظ الجدول';

  @override
  String get schedulesEmpty => 'لا توجد جداول بعد.';

  @override
  String get schedulesFootnote =>
      'تُحفظ الجداول هنا. لا تحظر التطبيقات على جهازك.';

  @override
  String get scheduleActive => 'نشط';

  @override
  String get schedulePaused => 'متوقف';

  @override
  String weekdayScheduled(String day) {
    return '$day، مجدول';
  }

  @override
  String weekdayNotScheduled(String day) {
    return '$day، غير مجدول';
  }

  @override
  String childSignOutTitle(String name) {
    return 'تسجيل خروج $name؟';
  }

  @override
  String get childSignOutMessage => 'سيتم إلغاء ربط جهازه وإنشاء رمز ربط جديد.';

  @override
  String get childSignOut => 'تسجيل خروج الطفل';

  @override
  String childRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String childRemoveMessage(String name) {
    return 'سيؤدي هذا إلى حذف ملف $name وكل قواعده.';
  }

  @override
  String get childRemove => 'إزالة الطفل';

  @override
  String get childNoLongerExists => 'ملف هذا الطفل لم يعد موجودًا.';

  @override
  String get childDeviceControls => 'التحكم في الجهاز';

  @override
  String get childDeviceAlerts => 'تنبيهات الجهاز';

  @override
  String childDeviceAlertsDetail(String name) {
    return 'نبّهني إذا انقطع اتصال جهاز $name.';
  }

  @override
  String childSchedules(String name) {
    return 'جداول $name';
  }

  @override
  String get childrenEyebrow => 'مساحة العائلة';

  @override
  String get childrenDescription =>
      'حدّد قواعد وقت الشاشة لكل طفل واربط جهازه.';

  @override
  String get childrenYours => 'أطفالك';

  @override
  String get childrenAdd => 'إضافة طفل';

  @override
  String get childrenEmptyTitle => 'لا توجد ملفات أطفال بعد';

  @override
  String get childrenEmptyMessage =>
      'أضف طفلًا لتحديد قواعد وقت الشاشة والحصول على رمز ربط.';

  @override
  String get childrenFootnote =>
      'إلى أن يتم ربط خادم، تبقى قواعد العائلة على هذا الهاتف. لا تتم مزامنتها مع أجهزة أخرى ولا تحظر التطبيقات.';

  @override
  String childrenDailyGoal(String duration) {
    return 'هدف يومي $duration';
  }

  @override
  String childrenAppRules(String goal, int count) {
    return '$goal · $count قواعد تطبيقات';
  }

  @override
  String get addChildTitle => 'إضافة طفل';

  @override
  String get addChildName => 'اسم الطفل';

  @override
  String get addChildNameHint => 'مثال: ليو';

  @override
  String get addChildCreate => 'إنشاء الملف';

  @override
  String get pairingCodeCopied => 'تم نسخ الرمز.';

  @override
  String pairingLinkTitle(String name) {
    return 'ربط جهاز $name';
  }

  @override
  String get pairingInstructions =>
      'على هاتف الطفل، افتح Screenora واضغط على «ربط جهاز طفل»، ثم امسح رمز QR هذا أو أدخل رمز الربط.';

  @override
  String pairingQrLabel(String name) {
    return 'رمز QR لربط $name';
  }

  @override
  String usageOver(String duration) {
    return '$duration زيادة';
  }

  @override
  String usageLeft(String duration) {
    return '$duration متبقية';
  }

  @override
  String usageSemantics(String used, String limit) {
    return 'استُخدم $used من $limit';
  }

  @override
  String get settingsEyebrow => 'مساحتك';

  @override
  String get settingsTitle => 'التفضيلات';

  @override
  String get settingsDescription =>
      'اجعل Screenora خاصًا بك، من ألوانه إلى تذكيراتك.';

  @override
  String get settingsChildrenEnabled => 'أصبح قسم الأطفال متاحًا في التنقل.';

  @override
  String get settingsYourSpace => 'مساحتك';

  @override
  String get settingsYourPersonalSpace => 'مساحتك الشخصية';

  @override
  String get settingsViewChildProfile => 'عرض ملف الطفل';

  @override
  String get settingsViewProfile => 'عرض ملفك الشخصي وإدارته';

  @override
  String get settingsReminders => 'تذكيرات الجداول';

  @override
  String get settingsRemindersDetail =>
      'عرض الجداول القادمة في لوحة الإشعارات.';

  @override
  String get settingsFamily => 'إضافة أطفال إلى حسابك';

  @override
  String get settingsFamilyDetail =>
      'فعّل قسم الأطفال لإدارة الملفات والحدود والجداول.';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get appearanceSubtitle => 'اختر شكل Screenora على هذا الجهاز.';

  @override
  String get appearanceLightTheme => 'المظهر الفاتح';

  @override
  String get appearanceDarkTheme => 'المظهر الداكن';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get appearanceLightDetail => 'دافئ ومريح';

  @override
  String get appearanceDarkDetail => 'هادئ ومنعش';

  @override
  String pairingNoCode(String name) {
    return 'لا يوجد رمز ربط نشط. أنشئ رمزًا عندما يكون هاتف $name جاهزًا؛ يُستخدم مرة واحدة فقط.';
  }

  @override
  String get pairingCreateCode => 'إنشاء رمز ربط';

  @override
  String pairingExpiresAt(String time) {
    return 'تنتهي صلاحيته عند $time';
  }

  @override
  String childLinkedDevice(String device) {
    return 'الهاتف المرتبط: $device';
  }

  @override
  String childAppsPending(String name) {
    return 'ستظهر تطبيقات $name هنا بعد ربط هاتفه.';
  }

  @override
  String get familySaveFailed =>
      'تعذّر حفظ التغيير. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get familyModeFailed =>
      'تعذّر تغيير وضع العائلة. تحقّق من اتصالك وحاول مرة أخرى.';
}
