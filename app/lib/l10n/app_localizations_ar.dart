// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'كارتوايز';

  @override
  String get welcomeTitle => 'قائمة تسوقك، مرتبة.';

  @override
  String get welcomeBody =>
      'اكتب أي شيء. يجد كارتوايز القسم والصورة والسعر والأهم.';

  @override
  String get welcomeBullet1 => 'أقسام وأسعار تُملأ تلقائيًا';

  @override
  String get welcomeBullet2 => 'يعمل داخل المتجر بدون إنترنت';

  @override
  String get welcomeBullet3 => 'عائلتك ترى القائمة نفسها مباشرة';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get displayName => 'اسمك';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get noAccount => 'جديد في كارتوايز؟';

  @override
  String get haveAccount => 'لديك حساب؟';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get sendResetLink => 'أرسل رابط الإعادة';

  @override
  String get addAnything => 'أضف أي شيء…';

  @override
  String get runningLow => 'على وشك النفاد؟';

  @override
  String get estimatedTotal => 'الإجمالي التقديري';

  @override
  String itemsUnpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر بدون سعر',
      many: '$count عنصرًا بدون سعر',
      few: '$count عناصر بدون سعر',
      two: 'عنصران بدون سعر',
      one: 'عنصر واحد بدون سعر',
      zero: 'لا عناصر بدون سعر',
    );
    return '$_temp0';
  }

  @override
  String get imShopping => 'أنا أتسوق';

  @override
  String get byAisle => 'حسب القسم';

  @override
  String get byPriority => 'حسب الأولوية';

  @override
  String get aToZ => 'أ–ي';

  @override
  String get all => 'الكل';

  @override
  String get mustBuy => 'ضروري';

  @override
  String get mine => 'لي';

  @override
  String get missing => 'غير موجود';

  @override
  String get sorting => 'جارٍ الترتيب…';

  @override
  String get alreadyOnList => 'موجود في قائمتك — دمج؟';

  @override
  String get merge => 'دمج';

  @override
  String get undo => 'تراجع';

  @override
  String get delete => 'حذف';

  @override
  String get itemName => 'الاسم';

  @override
  String get quantity => 'الكمية';

  @override
  String get note => 'ملاحظة';

  @override
  String get aisle => 'القسم';

  @override
  String get importance => 'الأهمية';

  @override
  String get nice => 'اختياري';

  @override
  String get should => 'مستحسن';

  @override
  String get must => 'ضروري';

  @override
  String get price => 'السعر';

  @override
  String get yourPrice => 'سعرك';

  @override
  String get estimate => 'تقدير';

  @override
  String get yourReceipts => 'إيصالاتك';

  @override
  String get you => 'أنت';

  @override
  String get ai => 'ذكاء اصطناعي';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get findSubstitute => 'ابحث عن بديل';

  @override
  String get history => 'السجل';

  @override
  String boughtTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اشتُري $count مرة',
      many: 'اشتُري $count مرة',
      few: 'اشتُري $count مرات',
      two: 'اشتُري مرتين',
      one: 'اشتُري مرة واحدة',
      zero: 'لم يُشترَ بعد',
    );
    return '$_temp0';
  }

  @override
  String tryAlternative(String name) {
    return 'جرّب $name — عادةً أرخص';
  }

  @override
  String get addDetails => 'أضف تفاصيل';

  @override
  String get retryAi => 'أعد المحاولة بالذكاء الاصطناعي';

  @override
  String get startShopping => 'ابدأ التسوق';

  @override
  String get store => 'المتجر';

  @override
  String get budgetOptional => 'الميزانية (اختياري)';

  @override
  String get start => 'ابدأ';

  @override
  String get inCart => 'في السلة';

  @override
  String get left => 'المتبقي';

  @override
  String get finish => 'إنهاء';

  @override
  String get fit => 'ضبط الميزانية';

  @override
  String get notFound => 'غير موجود';

  @override
  String get missingTray => 'سلة المفقودات';

  @override
  String get substitutes => 'البدائل';

  @override
  String whileYoureHere(String name) {
    return 'بينما أنت هنا: $name؟';
  }

  @override
  String get illTakeThis => 'سأتولى هذا';

  @override
  String claimedBy(String name) {
    return '$name يتولى هذا';
  }

  @override
  String get tripSummary => 'ملخص الرحلة';

  @override
  String get bought => 'تم شراؤه';

  @override
  String get estimated => 'التقديري';

  @override
  String get actual => 'الفعلي';

  @override
  String get carryMissing => 'انقل العناصر المفقودة إلى القائمة';

  @override
  String get done => 'تم';

  @override
  String get meals => 'الوجبات';

  @override
  String get whatAreYouCooking => 'ماذا تطبخ؟';

  @override
  String get planMeal => 'خطّط للوجبة';

  @override
  String addItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضف $count عنصر',
      many: 'أضف $count عنصرًا',
      few: 'أضف $count عناصر',
      two: 'أضف عنصرين',
      one: 'أضف عنصرًا واحدًا',
      zero: 'أضف عناصر',
    );
    return '$_temp0';
  }

  @override
  String get alreadyOnYourList => 'موجود في قائمتك';

  @override
  String get insights => 'التحليلات';

  @override
  String get spendThisMonth => 'مصروف هذا الشهر';

  @override
  String get estimateAccuracy => 'دقة التقدير';

  @override
  String offBy(String pct) {
    return 'كانت التقديرات بعيدة بنحو $pct% في المتوسط';
  }

  @override
  String get topItems => 'الأكثر شراءً';

  @override
  String get aiUsage => 'استخدام الذكاء الاصطناعي هذا الشهر';

  @override
  String get house => 'المنزل';

  @override
  String get settings => 'الإعدادات';

  @override
  String get members => 'الأعضاء';

  @override
  String get invite => 'دعوة';

  @override
  String get inviteCode => 'رمز الدعوة';

  @override
  String get shareInvite => 'شارك الدعوة';

  @override
  String get regenerate => 'أنشئ رمزًا جديدًا';

  @override
  String get leaveHouse => 'مغادرة المنزل';

  @override
  String get remove => 'إزالة';

  @override
  String get transfer => 'نقل الملكية';

  @override
  String get stores => 'المتاجر';

  @override
  String get lists => 'القوائم';

  @override
  String get diet => 'قواعد الغذاء';

  @override
  String get household => 'أفراد المنزل';

  @override
  String get adults => 'بالغون';

  @override
  String get children => 'أطفال';

  @override
  String get babies => 'رضّع';

  @override
  String get pets => 'حيوانات أليفة';

  @override
  String get tripBudget => 'ميزانية الرحلة الافتراضية';

  @override
  String get aiSettings => 'إعدادات الذكاء الاصطناعي';

  @override
  String get aiKey => 'مفتاح OpenRouter';

  @override
  String get aiKeySet => 'المفتاح مضبوط';

  @override
  String get aiKeyMissing => 'لا يوجد مفتاح بعد';

  @override
  String get verify => 'تحقق';

  @override
  String get replace => 'استبدال';

  @override
  String get removeKey => 'إزالة المفتاح';

  @override
  String get monthlyBudget => 'الميزانية الشهرية';

  @override
  String get photos => 'صور العناصر';

  @override
  String get prices => 'تقديرات الأسعار';

  @override
  String get altHints => 'اقتراحات أفضل قيمة';

  @override
  String get autocomplete => 'إكمال تلقائي بالذكاء الاصطناعي';

  @override
  String get spendByFeature => 'المصروف حسب الميزة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'وضع العرض';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get openKeyboard => 'افتح لوحة المفاتيح عند البدء';

  @override
  String get haptics => 'الاهتزاز';

  @override
  String get sessions => 'الأجهزة المسجّلة';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get exportData => 'تصدير بياناتي';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get ok => 'حسنًا';

  @override
  String get error => 'حدث خطأ ما';

  @override
  String get offlineSyncing => 'ستتم المزامنة عند الاتصال';

  @override
  String get noKeyOwner => 'أضف مفتاح ذكاء اصطناعي لترتيب العناصر تلقائيًا';

  @override
  String get noKeyMember => 'اطلب من المالك إضافة مفتاح ذكاء اصطناعي';

  @override
  String get fix => 'إصلاح';

  @override
  String get budgetWarning => 'تم استخدام 80% من ميزانية الذكاء الاصطناعي';

  @override
  String get aiPaused => 'الذكاء الاصطناعي متوقف حتى تتجدد الميزانية';

  @override
  String shoppingNow(String name) {
    return '$name يتسوق الآن';
  }

  @override
  String get createHouse => 'أنشئ منزلًا';

  @override
  String get joinHouse => 'انضم برمز';

  @override
  String get houseName => 'اسم المنزل';

  @override
  String get country => 'الدولة';

  @override
  String get city => 'المدينة';

  @override
  String get language => 'اللغة';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get skipForNow => 'تخطَّ الآن';

  @override
  String get aiSetupTitle => 'دع الذكاء الاصطناعي يرتب';

  @override
  String get aiSetupBody =>
      'يستخدم كارتوايز الذكاء الاصطناعي عبر OpenRouter. أنشئ مفتاحًا على openrouter.ai/keys، أضف بعض الرصيد، والصقه هنا. لا يمكن لأعضاء منزلك رؤيته.';

  @override
  String get pasteKey => 'الصق مفتاح OpenRouter';

  @override
  String get disclosure =>
      'تُرسل أسماء العناصر إلى OpenRouter وإلى مزوّدي النماذج الذين يوجّه الطلبات إليهم.';

  @override
  String joinPreview(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return 'الانضمام إلى $name؟ ($_temp0)';
  }

  @override
  String get join => 'انضم';

  @override
  String get invalidCode => 'هذا الرمز غير صالح';

  @override
  String get welcomeExamples => 'جرّب حليب، 24 بيضة، حفاضات مقاس 3';

  @override
  String get search => 'بحث';

  @override
  String get add => 'إضافة';

  @override
  String get notFoundItem => 'غير موجود';

  @override
  String get keepShopping => 'متابعة التسوق';

  @override
  String get finishTrip => 'إنهاء الرحلة';

  @override
  String get estimatedShort => 'تقديري';

  @override
  String get overBudget => 'فوق الميزانية';

  @override
  String get budgetLine => 'خط الميزانية';

  @override
  String get fitToBudget => 'ضبط حسب الميزانية';

  @override
  String deferItems(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصرين',
      one: 'عنصرًا واحدًا',
      zero: 'لا عناصر',
    );
    return 'أجّل $_temp0 (≈ $amount)';
  }

  @override
  String get apply => 'تطبيق';

  @override
  String get unpriced => 'بدون سعر';

  @override
  String get per => 'لكل';

  @override
  String get illustrative => 'توضيحية';

  @override
  String get noMembers => 'أنت وحدك حتى الآن';

  @override
  String get owner => 'المالك';

  @override
  String get member => 'عضو';

  @override
  String get joinTitle => 'الانضمام إلى منزل';

  @override
  String get enterCode => 'أدخل الرمز المكوّن من 8 أحرف';

  @override
  String get codeHint => 'ABCD-EFGH';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get failed => 'فشل';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get voice => 'صوت';

  @override
  String get listName => 'اسم القائمة';

  @override
  String get newList => 'قائمة جديدة';

  @override
  String get renameList => 'إعادة تسمية القائمة';

  @override
  String get storeName => 'اسم المتجر';

  @override
  String get newStore => 'متجر جديد';

  @override
  String get reorderSections => 'أعد ترتيب الأقسام';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get noInsightsYet => 'أنهِ رحلة لعرض التحليلات.';

  @override
  String get selectStore => 'اختر متجرًا';

  @override
  String get shelfPrice => 'سعر الرف';

  @override
  String get pricePaid => 'السعر المدفوع';

  @override
  String get savePrice => 'حفظ السعر';

  @override
  String estToActual(String est, String actual) {
    return 'تقديري $est ← $actual';
  }

  @override
  String get navList => 'القائمة';

  @override
  String get navShop => 'التسوق';

  @override
  String get clear => 'مسح';

  @override
  String get claimLive => 'يرى المتسوقون الآخرون من يتولى هذا القسم مباشرة.';

  @override
  String get nobodyClaimed => 'لم يتولَّ أحد هذا القسم';

  @override
  String get unclaimedOpen => 'الأقسام غير المحجوزة متاحة للجميع.';

  @override
  String get releaseSection => 'إلغاء تولي القسم';

  @override
  String get noStore => 'بدون متجر';

  @override
  String get cancelTrip => 'إلغاء الرحلة';

  @override
  String get cancelTripQuestion => 'إلغاء هذه الرحلة؟';

  @override
  String get cancelTripBody => 'ستعود العناصر المحددة والمفقودة إلى القائمة.';

  @override
  String get mayConflictDiet => 'قد يتعارض مع قواعد نظامك الغذائي';

  @override
  String get createListFirst => 'أنشئ قائمة أولاً.';

  @override
  String addedCountTo(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصرين',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return 'تمت إضافة $_temp0 إلى $list';
  }

  @override
  String get servingsLabel => 'الحصص';

  @override
  String get moreServings => 'حصص أكثر';

  @override
  String get fewerServings => 'حصص أقل';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get atLeast10Chars => '10 أحرف على الأقل';

  @override
  String get focusAddField => 'فتح حقل الإضافة تلقائيًا عند بدء التطبيق';

  @override
  String get hapticsDesc => 'اهتزازات خفيفة عند تحديد العناصر';

  @override
  String get thisDevice => 'هذا الجهاز';

  @override
  String get signOutQuestion => 'تسجيل الخروج من كارتوايز على هذا الجهاز؟';

  @override
  String get currencyLabel => 'العملة';

  @override
  String exportAs(String format) {
    return 'تصدير بصيغة $format';
  }

  @override
  String deleteHouseQuestion(String name) {
    return 'حذف $name؟';
  }

  @override
  String get rejoinLater => 'يمكنك الانضمام مجدداً لاحقاً برمز دعوة جديد.';

  @override
  String get aiStatusUnavailable => 'حالة الذكاء الاصطناعي غير متاحة';

  @override
  String get creditRemaining => 'الرصيد المتبقي';

  @override
  String get illustrativePictures => 'صور توضيحية للعناصر الجديدة';

  @override
  String get estimatedPrices => 'أسعار رف تقديرية وإجماليات القائمة';

  @override
  String get cheaperAlternative => 'اقتراح منتج مماثل أرخص عادةً';

  @override
  String get countrySuggestions => 'اقتراحات حسب البلد أثناء الكتابة';

  @override
  String get noAiSpend => 'لا يوجد استخدام للذكاء الاصطناعي هذا الشهر بعد.';

  @override
  String get generateInviteCode => 'إنشاء رمز دعوة';

  @override
  String get copyCode => 'نسخ الرمز';

  @override
  String get youLabel => 'أنت';

  @override
  String get more => 'المزيد';

  @override
  String get youOnSection => 'أنت تتولى هذا القسم';

  @override
  String get auto => 'تلقائي';

  @override
  String get scaledByAi => '(يحسبها الذكاء الاصطناعي)';

  @override
  String get aiNotAvailable => 'الذكاء الاصطناعي غير متاح';

  @override
  String get aiPausedBudget =>
      'تم إيقاف الذكاء الاصطناعي مؤقتاً لأن ميزانية هذا الشهر استُهلكت.';

  @override
  String get aiKeyRejectedOwner =>
      'تم رفض مفتاح الذكاء الاصطناعي. استبدله من إعدادات الذكاء الاصطناعي.';

  @override
  String get aiKeyRejectedMember =>
      'اطلب من المالك إصلاح مفتاح الذكاء الاصطناعي.';

  @override
  String get aiKeyMissingMealOwner =>
      'أضف مفتاح OpenRouter لتخطيط الوجبات بالذكاء الاصطناعي.';

  @override
  String get aiKeyMissingMember => 'اطلب من المالك إضافة مفتاح ذكاء اصطناعي.';

  @override
  String get mealPlanningOffline => 'تخطيط الوجبات يحتاج إلى اتصال';

  @override
  String get offlineAddStillWorks =>
      'يمكنك إضافة العناصر إلى قائمتك دون اتصال.';

  @override
  String get dailyLimitReached => 'تم بلوغ الحد اليومي';

  @override
  String get dailyLimitBody => 'حاول غداً، أو أضف المكونات يدوياً.';

  @override
  String get device => 'الجهاز';

  @override
  String lastUsedOn(String date) {
    return 'آخر استخدام $date';
  }

  @override
  String get signedIn => 'مسجل الدخول';

  @override
  String get verified => 'موثّق';

  @override
  String get notVerified => 'غير موثّق';

  @override
  String get emailVerifyNote =>
      'يمكنك استخدام كل الميزات دون توثيق بريدك الإلكتروني. التوثيق مطلوب فقط لإعادة تعيين كلمة المرور.';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get changeLocation => 'تغيير الموقع';

  @override
  String get aiRulesNote =>
      'يستخدم الذكاء الاصطناعي هذه القواعد للاقتراحات والأسعار والبدائل. وهي لا تمنع أي عنصر.';

  @override
  String get noDefaultBudget => 'لا توجد ميزانية افتراضية';

  @override
  String get tripBudgetHint =>
      'تُستخدم عند بدء رحلة تسوق. يمكنك تغييرها في كل رحلة.';

  @override
  String get tripBudgetRemoved => 'تمت إزالة ميزانية الرحلة الافتراضية.';

  @override
  String get tripBudgetSaved => 'تم حفظ ميزانية الرحلة الافتراضية.';

  @override
  String get noListsYet => 'لا توجد قوائم بعد. أنشئ قائمة لبدء إضافة العناصر.';

  @override
  String get noStoresYet =>
      'لا توجد متاجر بعد. أضف المتجر الذي تتسوق منه عادة.';

  @override
  String get exportCard => 'تصدير';

  @override
  String get exportJsonDesc =>
      'الملف الشخصي والمنزل والقوائم والعناصر والرحلات والسجل وإجماليات الذكاء الاصطناعي';

  @override
  String get exportCsvDesc =>
      'جداول جاهزة للتصدير إلى برامج الجداول للعناصر والمشتريات';

  @override
  String get dangerZone => 'منطقة الخطر';

  @override
  String get deleteHouse => 'حذف المنزل';

  @override
  String get deleteHouseDesc =>
      'يحذف المنزل وقوائمه وعناصره وسجله وصوره لكل الأعضاء.';

  @override
  String get transferFirst => 'انقل الملكية قبل مغادرة المنزل.';

  @override
  String get deleteHouseBody =>
      'سيؤدي هذا إلى حذف المنزل وقوائمه وعناصره ورحلاته وصوره نهائياً لكل الأعضاء. لا يمكن التراجع.';

  @override
  String typeNameToConfirm(String name) {
    return 'اكتب $name للتأكيد';
  }

  @override
  String get houseUnavailable => 'تفاصيل المنزل غير متاحة على هذا الجهاز بعد.';

  @override
  String get countryLabel => 'البلد';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get citySearchOffline => 'البحث عن مدينة يتطلب اتصالاً.';

  @override
  String get refresh => 'تحديث';

  @override
  String get aiDisclosure =>
      'تُرسل أسماء العناصر وبلد المنزل ومدينته وقواعد النظام الغذائي وبيانات الأسرة إلى OpenRouter وإلى مزوّدي النماذج الذين يوجّه الطلبات إليهم. يُخزَّن المفتاح مشفرًا ولا يُعرض مرة أخرى.';

  @override
  String get aiManagedByOwner => 'الذكاء الاصطناعي يديره المالك';

  @override
  String get aiOwnerOnlyBody =>
      'يمكن لمالك المنزل فقط إضافة مفتاح الذكاء الاصطناعي أو استبداله، أو تغيير الميزانية أو تبديل ميزاته. يمكنك استخدام كل ميزات الذكاء الاصطناعي؛ فهي تعمل على مفتاح المالك.';

  @override
  String get aiStatusUnavailableShort =>
      'حالة الذكاء الاصطناعي غير متاحة الآن.';

  @override
  String get aiKeyProblem => 'مشكلة في مفتاح الذكاء الاصطناعي';

  @override
  String get aiKeyProblemBody =>
      'رفض OpenRouter مفتاح المنزل. استبدله أو أعد التحقق منه، وإلا سيتوقف الذكاء الاصطناعي للجميع.';

  @override
  String get aiBudgetPausedBody =>
      'تظل العناصر تُضاف فوراً باستخدام الكتالوج المحلي. ارفع الميزانية أو انتظر الشهر القادم.';

  @override
  String get aiNoKeyBody =>
      'ألصق مفتاح OpenRouter أدناه. حتى ذلك الحين يعمل كارتوايز كقائمة تسوق عادية.';

  @override
  String get aiNearlyUsed => 'اقتربت ميزانية الذكاء الاصطناعي من النفاد';

  @override
  String get aiNearlyUsedBody =>
      'تم إيقاف الصور واقتراحات القيمة الأفضل والإكمال التلقائي مؤقتاً. يستمر ترتيب العناصر والأسعار.';

  @override
  String get aiLimitsBody =>
      'لا يزال الذكاء الاصطناعي يعمل. عند 90% تتوقف الصور والاقتراحات والإكمال التلقائي؛ وعند 100% يتوقف كل الذكاء الاصطناعي المدفوع.';

  @override
  String get aiIsOn => 'الذكاء الاصطناعي مفعّل';

  @override
  String get aiIsOnBody =>
      'تُرتّب العناصر وتُسعّر وتُصوّر تلقائياً ضمن الميزانية الشهرية.';

  @override
  String get offlineKeyRefresh =>
      'أنت دون اتصال. ستُحدّث حالة المفتاح والإنفاق عند إعادة الاتصال.';

  @override
  String get notReportedByOpenRouter => 'غير معلن من OpenRouter';

  @override
  String keyLow(String credit) {
    return 'رصيد المفتاح منخفض ($credit). أضف رصيداً على OpenRouter ليبقى الذكاء الاصطناعي يعمل.';
  }

  @override
  String get pasteReplacementKey => 'ألصق المفتاح البديل';

  @override
  String get keyStoredNote =>
      'يخزن كارتوايز المفتاح مشفراً ولا يعيده في أي استجابة أو سجل.';

  @override
  String get openRouterHelp =>
      'أنشئ مفتاحاً على openrouter.ai/keys وأضف رصيداً هناك. تُرفض مفاتيح الإدارة والتجهيز.';

  @override
  String get pauseAtCap =>
      'عند بلوغ الحد، يتوقف كل الذكاء الاصطناعي المدفوع حتى الشهر القادم.';

  @override
  String get featuresOffNote =>
      'إيقاف ميزة يوقف إنفاقها فوراً. تبقى حدود الميزانية سارية.';

  @override
  String get feature => 'الميزة';

  @override
  String get calls => 'الاستدعاءات';

  @override
  String get cost => 'التكلفة';

  @override
  String get ownerLeaveNote =>
      'أنت المالك. عيّن عضوًا آخر مالكًا من قائمة الأعضاء قبل مغادرة المنزل.';

  @override
  String get inviteCodeBody =>
      'أنشئ رمزاً ثم شاركه مع أفراد منزلك. تنتهي صلاحية الرموز بعد 7 أيام وتعمل حتى 10 مرات.';

  @override
  String expiresOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get codeAnyone => 'يمكن لأي شخص لديه هذا الرمز الانضمام إلى المنزل.';

  @override
  String get pharmacistNote =>
      'اسأل الصيدلي أو راجع العبوة — نحن لا نقترح تركيبة أو دواءً مختلفاً.';

  @override
  String get less => 'أقل';

  @override
  String get dietHalal => 'حلال';

  @override
  String get dietKosher => 'كوشير';

  @override
  String get dietVegetarian => 'نباتي';

  @override
  String get dietVegan => 'نباتي صرف';

  @override
  String get dietGlutenFree => 'خالٍ من الغلوتين';

  @override
  String get dietLactoseFree => 'خالٍ من اللاكتوز';

  @override
  String get dietNutFree => 'خالٍ من المكسرات';

  @override
  String get nothingMissing => 'لا شيء مفقود — تم العثور على كل عنصر.';

  @override
  String get restoreToList => 'إعادة إلى القائمة';

  @override
  String get enterValidAmount => 'أدخل مبلغاً صالحاً';

  @override
  String get everythingFitsBudget => 'كل شيء ضمن الميزانية بالفعل.';

  @override
  String get nothingToDefer => 'لا يوجد ما يمكن تأجيله.';

  @override
  String get deferredNextTrip =>
      'تبقى العناصر المؤجلة في قائمتك للرحلة القادمة.';

  @override
  String get essentialsOverBudget => 'حتى أساسياتك ≈ ';

  @override
  String get perSection => 'حسب القسم';

  @override
  String get substitutesOffline =>
      'اقتراح البدائل يحتاج إلى اتصال. حاول مجدداً عند الاتصال.';

  @override
  String get noSubstitutes => 'لا توجد بدائل مقترحة لهذا العنصر.';

  @override
  String get noItemsLeft => 'لا توجد عناصر متبقية للتسوق';

  @override
  String get missingTrayHint => 'كل ما لم تجده موجود في سلة المفقودات.';

  @override
  String get sectionDone => 'كل شيء في هذا القسم مكتمل.';

  @override
  String get noListsTitle => 'لا توجد قوائم في منزلك بعد';

  @override
  String get createListBeforeTrip => 'أنشئ قائمة أولاً، ثم عد لبدء رحلة تسوق.';

  @override
  String essentialsOverBudgetAmount(String amount) {
    return 'حتى أساسياتك تتجاوز الميزانية بـ ≈ $amount.';
  }

  @override
  String startItemsSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0 · $total تقديري';
  }

  @override
  String get continueWithGoogle => 'المتابعة مع Google';

  @override
  String get googleOnlyNote =>
      'استخدم حساب Google لتسجيل الدخول أو إنشاء حساب كارتوايز.';

  @override
  String get waitingForGoogle => 'بانتظار تسجيل الدخول عبر Google…';

  @override
  String get googleWindowHint =>
      'أكمل تسجيل الدخول في نافذة المتصفح. ستُحدَّث هذه الشاشة تلقائيًا.';

  @override
  String get googleSignInFailed =>
      'تعذر إكمال تسجيل الدخول عبر Google. حاول مرة أخرى.';

  @override
  String get googleSignInTimeout =>
      'انتهت مهلة تسجيل الدخول عبر Google. حاول مرة أخرى.';

  @override
  String get googleNotConfigured =>
      'لم يتم إعداد تسجيل الدخول عبر Google على هذا النشر بعد.';

  @override
  String get googlePrivacyNote =>
      'يتلقى كارتوايز اسمك وبريدك الإلكتروني من Google. لا يتم إنشاء كلمة مرور أو تخزينها.';

  @override
  String get googleAccount => 'حساب Google';

  @override
  String get googleAccountNote =>
      'تتم إدارة تسجيل الدخول واستعادة الحساب عبر Google. لا يخزن كارتوايز كلمة مرور.';

  @override
  String get scanReceipt => 'تصوير إيصال';

  @override
  String get scanReceiptBody =>
      'صوّر إيصالاً ورقيًا. يقرأ كارتوايز المنتجات والأسعار ويحدّث سجل الأسعار ويعرض التغييرات.';

  @override
  String get fromCamera => 'الكاميرا';

  @override
  String get fromGallery => 'مكتبة الصور';

  @override
  String get receiptScanned => 'تم مسح الإيصال';

  @override
  String get receiptTotal => 'إجمالي الإيصال';

  @override
  String get priceChanges => 'تغيّرات الأسعار';

  @override
  String get noPriceChanges => 'لم يتم العثور على تغييرات كبيرة في الأسعار.';

  @override
  String get receiptNoItems => 'لم يتم العثور على منتجات في هذا الإيصال.';

  @override
  String get storeDetected => 'المتجر المكتشف';

  @override
  String get cookFromFridge => 'اطبخ من ثلاجتي';

  @override
  String get fridgeBody =>
      'التقط حتى ثلاث صور لثلاجتك أو مؤنك. سيقترح الذكاء الاصطناعي وجبات يمكنك طهيها الآن، مرتبة حسب الوقت والصعوبة.';

  @override
  String timeMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get difficulty => 'الصعوبة';

  @override
  String get easy => 'سهل';

  @override
  String get medium => 'متوسط';

  @override
  String get hard => 'صعب';

  @override
  String get ingredientsYouHave => 'لديك';

  @override
  String get ingredientsMissing => 'المكوّنات الناقصة';

  @override
  String get addMissingToList => 'أضف العناصر الناقصة';

  @override
  String get selectPhotos => 'اختر الصور';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'طاب مساؤك';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get aiSorted => 'مرتّب بالذكاء الاصطناعي';

  @override
  String get yourListIsClear => 'قائمتك فارغة';

  @override
  String get yourListIsClearBody =>
      'أضف ما تحتاجه وسيجد الذكاء الاصطناعي القسم والسعر والصورة المناسبين.';

  @override
  String get addFirstItem => 'أضف أول عنصر';

  @override
  String get readyToShop => 'جاهز للتسوق';

  @override
  String get quickAdd => 'إضافة سريعة';

  @override
  String get smartSuggestions => 'اقتراحات ذكية';

  @override
  String get fromYourHistory => 'من سجلك';

  @override
  String get yourKitchenInSync => 'مطبخك، كل شيء متزامن';

  @override
  String get itemsReady => 'جاهز للتسوق';

  @override
  String get yourList => 'قائمتك';

  @override
  String get priceHistory => 'سجل الأسعار';

  @override
  String get priceHistoryBody => 'تنقّل بين الأسعار التي دفعتها';

  @override
  String get latestPurchase => 'آخر عملية شراء';

  @override
  String get noPriceHistory => 'امسح إيصالاً لبدء بناء سجل الأسعار.';

  @override
  String get insightsEmptyBody =>
      'أكمل رحلة تسوق أو امسح إيصالاً لترى أين تذهب أموالك.';

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String readyItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر جاهز للتسوق',
      many: '$count عنصرًا جاهزًا للتسوق',
      few: '$count عناصر جاهزة للتسوق',
      two: 'عنصران جاهزان للتسوق',
      one: 'عنصر واحد جاهز للتسوق',
      zero: 'لا عناصر جاهزة',
    );
    return '$_temp0';
  }

  @override
  String addItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضف $count عنصر',
      many: 'أضف $count عنصرًا',
      few: 'أضف $count عناصر',
      two: 'أضف عنصرين',
      one: 'أضف عنصرًا واحدًا',
      zero: 'أضف عناصر',
    );
    return '$_temp0';
  }

  @override
  String get tripsTab => 'الرحلات';

  @override
  String get itemsTab => 'العناصر';

  @override
  String get couldNotRefresh => 'تعذّر التحديث — تُعرض البيانات المحفوظة.';

  @override
  String get couldNotLoadInsights => 'تعذّر تحميل التحليلات';

  @override
  String get connectionRetry => 'تحقق من اتصالك وحاول مجددًا.';

  @override
  String get estimateAccuracyHint =>
      'أكمل رحلة مع أسعار الرف لمعرفة مدى دقة التقديرات.';

  @override
  String get aiUsageConnection =>
      'يتوفر استخدام الذكاء الاصطناعي عند الاتصال فقط.';

  @override
  String get noAiUse => 'لا يوجد استخدام للذكاء الاصطناعي هذا الشهر.';

  @override
  String get finishedLabel => 'انتهت';

  @override
  String get estimateError => 'خطأ التقدير';

  @override
  String get bySection => 'حسب القسم';

  @override
  String get noTripItemDetails => 'لا توجد تفاصيل محفوظة لهذه الرحلة.';

  @override
  String get liveLabel => 'مباشر';

  @override
  String get aiFeatureEnrichment => 'إثراء العناصر';

  @override
  String get aiFeaturePrices => 'تقديرات الأسعار';

  @override
  String get aiFeatureDecisions => 'القرارات';

  @override
  String get aiFeatureAutocomplete => 'الإكمال التلقائي';

  @override
  String get aiFeaturePhotos => 'صور العناصر';

  @override
  String get aiFeatureMeals => 'خطط الوجبات';

  @override
  String get aiFeatureSubstitutes => 'البدائل';

  @override
  String get aiFeatureAssistant => 'المساعد';

  @override
  String get aiFeatureReceipts => 'مسح الإيصالات';

  @override
  String get aiFeatureFridge => 'وجبات الثلاجة';

  @override
  String get aiFeaturePhotoAdd => 'إضافة بالصور';

  @override
  String get aiFeatureLivePrice => 'فحص السعر المباشر';

  @override
  String get aiFeatureOther => 'أخرى';

  @override
  String get shoppingMissingNote =>
      'تُنقل العناصر المفقودة إلى رحلتك القادمة ما لم تُوقف ذلك عند الإنهاء.';

  @override
  String serves(num count) {
    return 'يكفي $count';
  }

  @override
  String ingredientsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكوّن',
      many: '$count مكوّنًا',
      few: '$count مكوّنات',
      two: 'مكوّنان',
      one: 'مكوّن واحد',
      zero: 'لا مكوّنات',
    );
    return '$_temp0';
  }

  @override
  String get adding => 'جارٍ الإضافة…';

  @override
  String get createListFirstIngredients => 'أنشئ قائمة أولًا لإضافة المكوّنات.';

  @override
  String get signedOutLabel => 'تم تسجيل خروجك.';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي.';

  @override
  String get languageSaved => 'تم حفظ تفضيل اللغة.';

  @override
  String get noActiveSessions => 'لا توجد جلسات نشطة.';

  @override
  String get sessionsLoadFailed => 'تعذّر تحميل الجلسات.';

  @override
  String get sessionsNeedConnection => 'تحتاج الجلسات إلى اتصال للتحديث.';

  @override
  String get deviceSignInAgain => 'سيحتاج ذلك الجهاز إلى تسجيل الدخول مجددًا.';

  @override
  String get sessionSignedOut => 'تم تسجيل الخروج من الجلسة.';

  @override
  String get exportJsonDescription =>
      'نزّل ملفك الشخصي ومنازلك وعناصرك ورحلاتك وسجلك بصيغة JSON';

  @override
  String get shareLabel => 'مشاركة';

  @override
  String get exportEmpty => 'كان التصدير فارغًا. حاول مجددًا.';

  @override
  String get deleteAccountDescription =>
      'يحذف حسابك ويزيلك من كل منزل. يجب نقل ملكية المنازل التي تملكها أو إفراغها أولًا.';

  @override
  String get deleteAccountOwnedHouse =>
      'إذا كنت تملك منزلًا مع أعضاء آخرين، فانقل الملكية أولًا.';

  @override
  String get typeDeleteToConfirm => 'اكتب DELETE للتأكيد';

  @override
  String get accountDeleted => 'تم حذف حسابك.';

  @override
  String get privacyLinkCopied => 'تم نسخ رابط سياسة الخصوصية.';

  @override
  String get privacyEmailSubject => 'سياسة خصوصية كارتوايز';

  @override
  String get myCartwiseDataSubject => 'بياناتي في كارتوايز';

  @override
  String get houseNameUpdated => 'تم تحديث اسم المنزل.';

  @override
  String get languageUpdated => 'تم تحديث اللغة.';

  @override
  String get listCreated => 'تم إنشاء القائمة.';

  @override
  String get listRenamed => 'تمت إعادة تسمية القائمة.';

  @override
  String get keepOneList => 'احتفظ بقائمة واحدة على الأقل في المنزل.';

  @override
  String deleteListQuestion(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteListMessage => 'ستُحذف القائمة وعناصرها المحددة.';

  @override
  String get listDeleted => 'تم حذف القائمة.';

  @override
  String get storeAdded => 'تمت إضافة المتجر.';

  @override
  String get storeRenamed => 'تمت إعادة تسمية المتجر.';

  @override
  String deleteStoreQuestion(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteStoreMessage =>
      'تبقى العناصر في قوائمك، وتحتفظ الرحلات المسجلة بسجلها.';

  @override
  String get storeDeleted => 'تم حذف المتجر.';

  @override
  String get sectionOrderSaved => 'تم حفظ ترتيب الأقسام.';

  @override
  String budgetAmountLabel(String currency) {
    return 'المبلغ بعملة $currency (اتركه فارغًا لعدم التحديد)';
  }

  @override
  String get newInviteCodeCreated => 'تم إنشاء رمز دعوة جديد.';

  @override
  String get regenerateWarning =>
      'يتوقف الرمز الحالي فورًا. شارك الرمز الجديد بدلًا منه.';

  @override
  String removeMemberQuestion(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get removeMemberMessage =>
      'يفقد الوصول إلى المنزل فورًا، ويبقى حسابه وبياناته سليمة.';

  @override
  String transferOwnerQuestion(String name) {
    return 'تعيين $name مالكًا؟';
  }

  @override
  String get transferOwnerMessage =>
      'ستصبح عضوًا عاديًا وتفقد أدوات المالك. لا يمكن عكس ذلك إلا بواسطة المالك الجديد.';

  @override
  String get leaveHouseQuestion => 'مغادرة هذا المنزل؟';

  @override
  String get leaveHouseMessage => 'يبقى حسابك نشطًا.';

  @override
  String get chooseNameCountryCity => 'اختر اسمًا ودولة ومدينة';

  @override
  String get raisedByUsage => 'رفعها استخدامك';

  @override
  String get keyVerifiedSaved => 'تم التحقق من المفتاح وحفظه.';

  @override
  String get pasteKeyFirst => 'ألصق مفتاح OpenRouter أولًا.';

  @override
  String get removeKeyQuestion => 'إزالة مفتاح OpenRouter؟';

  @override
  String get removeKeyMessage =>
      'تتوقف شاشات وميزات الذكاء الاصطناعي للجميع في المنزل حتى يُضاف مفتاح جديد.';

  @override
  String get aiKeyRemoved => 'تمت إزالة مفتاح الذكاء الاصطناعي.';

  @override
  String get spendKeyNeedConnection =>
      'تفاصيل الإنفاق والمفتاح تحتاج إلى اتصال.';

  @override
  String get setExactAmount => 'تعيين مبلغ محدد';

  @override
  String signOutDeviceQuestion(String device) {
    return 'تسجيل الخروج من $device؟';
  }

  @override
  String get thisSession => 'هذه الجلسة';

  @override
  String get signedOutOnDevice => 'تم تسجيل الخروج على هذا الجهاز.';

  @override
  String get profileOffline => 'تغيير ملفك الشخصي يحتاج إلى اتصال.';

  @override
  String get languageOffline => 'تغيير اللغة يحتاج إلى اتصال.';

  @override
  String get exportOffline => 'تصدير بياناتك يحتاج إلى اتصال.';

  @override
  String get signOutOffline => 'تسجيل الخروج من الجلسة يحتاج إلى اتصال.';

  @override
  String privacyShareText(String url) {
    return 'سياسة خصوصية كارتوايز: $url';
  }

  @override
  String get maxLists => 'يمكن أن يحتوي المنزل على 20 قائمة كحد أقصى.';

  @override
  String get maxStores => 'يمكن أن يحتوي المنزل على 10 متاجر كحد أقصى.';

  @override
  String get enterValidAmountExample => 'أدخل مبلغًا صالحًا، مثل 75.';

  @override
  String get leaveOffline => 'مغادرة المنزل تحتاج إلى اتصال.';

  @override
  String keyVerifiedSavedLast4(String last4) {
    return 'تم التحقق من المفتاح وحفظه (•••• $last4).';
  }

  @override
  String leaveHouseBody(String name) {
    return 'مغادرة $name؟ يبقى حسابك ويمكنك الانضمام مجددًا برمز جديد.';
  }

  @override
  String get inviteOffline => 'إنشاء الدعوة يحتاج إلى اتصال.';

  @override
  String get removeMemberOffline => 'إزالة عضو تحتاج إلى اتصال.';

  @override
  String get transferOffline => 'نقل الملكية يحتاج إلى اتصال.';

  @override
  String inviteCopied(String code) {
    return 'تم نسخ رمز الدعوة $code.';
  }

  @override
  String inviteShareText(String name, String link) {
    return 'انضم إلى $name على كارتوايز: $link';
  }

  @override
  String inviteShareSubject(String name) {
    return 'انضم إلى $name على كارتوايز';
  }

  @override
  String get usdPerMonth => 'دولار شهريًا (0–50)';

  @override
  String get enterBudgetRange => 'أدخل ميزانية بين 0 و50.';

  @override
  String monthlyBudgetSet(String amount) {
    return 'تم تعيين ميزانية الذكاء الاصطناعي الشهرية إلى $amount.';
  }

  @override
  String memberRemoved(String name) {
    return 'تمت إزالة $name.';
  }

  @override
  String memberNowOwner(String name) {
    return '$name أصبح المالك الآن.';
  }

  @override
  String get stayOnList => 'تبقى في قائمتك';

  @override
  String get cheaper => 'أرخص';

  @override
  String get pricier => 'أغلى';

  @override
  String get similar => 'مماثل';

  @override
  String get tagline => 'التسوق، بترتيب.';

  @override
  String get mealExample1 => 'لازانيا لـ 6 أشخاص';

  @override
  String get mealExample2 => 'وجبات خفيفة لعيد ميلاد طفل لـ 15';

  @override
  String get mealExample3 => 'شوربة دجاج';

  @override
  String get exampleMilk => 'حليب';

  @override
  String get exampleEggs => '24 بيضة';

  @override
  String get exampleDiapers => 'حفاضات مقاس 3';

  @override
  String get notChecked => 'غير محدد';

  @override
  String get checkedLabel => 'محدد';

  @override
  String itemAdded(String name) {
    return 'تمت إضافة $name';
  }

  @override
  String itemsAdded(num count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count عنصر: $names',
      many: 'تمت إضافة $count عنصرًا: $names',
      few: 'تمت إضافة $count عناصر: $names',
      two: 'تمت إضافة عنصرين: $names',
      one: 'تمت إضافة عنصر واحد: $names',
      zero: 'لم تُضف عناصر',
    );
    return '$_temp0';
  }

  @override
  String addedToList(String name) {
    return 'تمت إضافة $name إلى القائمة';
  }

  @override
  String forItem(String name) {
    return 'لـ $name';
  }

  @override
  String get mealHint => 'لازانيا لـ 6 أشخاص، شوربة دجاج…';

  @override
  String listHasOpenItems(num count) {
    return 'لا تزال هذه القائمة تحتوي على $count عناصر مفتوحة. انقلها أو احذفها أولًا.';
  }

  @override
  String get managementKeyError =>
      'هذا مفتاح إدارة أو تجهيز. يسمح OpenRouter هنا بمفتاح API عادي فقط. أنشئ مفتاحًا على openrouter.ai/keys.';

  @override
  String get verifyKeyOffline => 'التحقق من المفتاح يحتاج إلى اتصال.';

  @override
  String get aiFeatureDecisionsJev => 'القرارات (Jev)';

  @override
  String spendThisMonthOf(String spend, String budget) {
    return 'مصروف هذا الشهر $spend من $budget';
  }

  @override
  String get budgetOffline => 'تغيير ميزانية الذكاء الاصطناعي يحتاج إلى اتصال.';

  @override
  String locationUpdated(String city, String country) {
    return 'تم تحديث الموقع إلى $city، $country. ستُعاد تقديرات الأسعار.';
  }

  @override
  String get locationOffline => 'تغيير الموقع يحتاج إلى اتصال.';

  @override
  String get deleteHouseOffline => 'حذف المنزل يحتاج إلى اتصال.';

  @override
  String get deleteAccountOffline => 'حذف حسابك يحتاج إلى اتصال.';

  @override
  String leaveHouseConfirm(String name) {
    return 'مغادرة $name؟ يبقى حسابك نشطًا ويمكنك تصدير بياناتك أولًا.';
  }

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String budgetUsage(String spend, String budget) {
    return '$spend من ميزانية $budget';
  }

  @override
  String get removingKeyOffline => 'إزالة المفتاح تحتاج إلى اتصال.';

  @override
  String get noUnit => 'بدون وحدة';

  @override
  String get platformWeb => 'الويب';
}
