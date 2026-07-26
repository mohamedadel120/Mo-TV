// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'البحث';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get doubleTapExit => 'اضغط مرة أخرى للخروج من التطبيق';

  @override
  String get appName => 'Mo TV';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get continueWatching => 'استمر في المشاهدة';

  @override
  String get railForYou => 'مقترح لك';

  @override
  String get railTrendingNow => 'الأكثر رواجاً';

  @override
  String get railPopular => 'الأكثر شعبية';

  @override
  String get railTopRated => 'الأعلى تقييماً';

  @override
  String get railArabicMovies => 'أفلام عربية';

  @override
  String get railArabicSeries => 'مسلسلات عربية';

  @override
  String get railAnimationMovies => 'أفلام كرتون';

  @override
  String get railAnimationSeries => 'مسلسلات كرتون';

  @override
  String get railArabicAnimation => 'كرتون عربي';

  @override
  String get railNewReleases => 'أحدث الإصدارات';

  @override
  String railBecauseYouWatched(String title) {
    return 'لأنك شاهدت $title';
  }

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get play => 'تشغيل';

  @override
  String get watchTrailer => 'شاهد الإعلان';

  @override
  String playEpisode(int season, int episode) {
    return 'تشغيل م$season:ح$episode';
  }

  @override
  String get overview => 'نظرة عامة';

  @override
  String get castAndCrew => 'طاقم العمل';

  @override
  String get episodes => 'الحلقات';

  @override
  String get moreLikeThis => 'أعمال مشابهة';

  @override
  String get myList => 'قائمتي';

  @override
  String get rate => 'تقييم';

  @override
  String get share => 'مشاركة';

  @override
  String get removedFromMyList => 'تمت الإزالة من قائمتي';

  @override
  String get addedToMyList => 'تمت الإضافة إلى قائمتي';

  @override
  String get thanksForRating => 'شكراً لتقييمك!';

  @override
  String get linkCopied => 'تم نسخ الرابط!';

  @override
  String get noEpisodesForSeason => 'لا توجد حلقات لهذا الموسم.';

  @override
  String get noOverviewAvailable => 'لا تتوفر نظرة عامة.';

  @override
  String get endedBadge => 'منتهي';

  @override
  String get role => 'الدور';

  @override
  String get born => 'تاريخ الميلاد';

  @override
  String get placeOfBirth => 'مكان الميلاد';

  @override
  String get died => 'تاريخ الوفاة';

  @override
  String get biography => 'السيرة الذاتية';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get readMore => 'قراءة المزيد';

  @override
  String get tabMovies => 'أفلام';

  @override
  String get tabTvSeries => 'مسلسلات';

  @override
  String get noContentForCategory => 'لا يوجد محتوى لهذا القسم.';

  @override
  String get searchTitle => 'البحث';

  @override
  String get searchHint => 'ابحث عن فيلم أو مسلسل...';

  @override
  String get noResultsFound => 'لا توجد نتائج.';

  @override
  String get findNextFavorite => 'اعثر على فيلمك أو مسلسلك المفضل التالي';

  @override
  String get searchForMoviesOrShows => 'ابحث عن أفلام أو مسلسلات';

  @override
  String get recentSearches => 'البحث الأخير';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get yourListIsEmpty => 'قائمتك فارغة';

  @override
  String get addMoviesToFindLater =>
      'أضف الأفلام والمسلسلات لتجدها بسهولة لاحقاً.';

  @override
  String get watchHistory => 'سجل المشاهدة';

  @override
  String get clearHistory => 'مسح السجل';

  @override
  String get clearHistoryConfirm => 'هل أنت متأكد من مسح سجل المشاهدة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get clear => 'مسح';

  @override
  String get watchHistoryCleared => 'تم مسح سجل المشاهدة';

  @override
  String get noWatchHistory => 'لا يوجد سجل مشاهدة';

  @override
  String get watchHistoryEmptyHint =>
      'ستظهر هنا الأفلام والمسلسلات التي تشاهدها.';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String get userProfile => 'ملف المستخدم';

  @override
  String get appSettings => 'إعدادات التطبيق';

  @override
  String get about => 'حول التطبيق';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signInWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get orDivider => 'أو';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ إنشاء حساب';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get signInToSyncTitle => 'سجّل الدخول للمزامنة';

  @override
  String get signInToSyncHint => 'زامن قائمتك وسجل مشاهدتك وتقدمك عبر أجهزتك.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirm =>
      'هل أنت متأكد من تسجيل الخروج؟ بياناتك محفوظة في حسابك.';

  @override
  String get authErrorGeneric => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get aboutBody =>
      'تطبيق Mo TV هو تطبيق شخصي لاستكشاف الأفلام والمسلسلات. تصفح وابحث وتابع ما تريد مشاهدته - العناوين والصور والوصف مصدرها The Movie Database (TMDB). يتم تشغيل المحتوى من خلال مشغلات مدمجة من جهات خارجية؛ Mo TV لا يستضيف أو يخزن أو يبث أي محتوى فيديو بنفسه.';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get privacyPolicyBody =>
      'لا يتطلب Mo TV حسابًا ولا يجمع أو ينقل بيانات شخصية إلى أي خادم نديره. يتم تخزين قائمتك وسجل المشاهدة وسجل البحث والإعدادات على هذا الجهاز فقط. تُرسل طلبات الاستكشاف والبحث إلى The Movie Database (TMDB) لجلب العناوين والصور. تُحمّل شاشات التشغيل مواقع جهات خارجية داخل عرض متصفح مدمج؛ قد تضع هذه المواقع ملفات تعريف ارتباط خاصة بها أو تجمع بيانات وفق سياسات خصوصيتها الخاصة، وهو أمر خارج عن سيطرتنا.';

  @override
  String get termsTitle => 'شروط الاستخدام';

  @override
  String get termsBody =>
      'يُقدَّم تطبيق Mo TV كما هو للاستخدام الشخصي. بيانات الأفلام والمسلسلات مقدَّمة من TMDB وهذا التطبيق غير معتمد أو مصدَّق من TMDB. يتم تقديم التشغيل عبر مشغلات مدمجة من جهات خارجية لا نملكها أو نديرها أو نتحكم بها؛ ولا نتحمل مسؤولية محتواها أو توفرها أو دقتها. استخدام تلك الخدمات الخارجية يخضع لشروطها الخاصة. لا تستخدم هذا التطبيق بأي طريقة تخالف القوانين المعمول بها.';

  @override
  String get contentLanguage => 'لغة المحتوى';

  @override
  String get contentLanguageHint =>
      'يعكس تخطيط التطبيق من اليمين إلى اليسار ويطلب العناوين والوصف بالعربية من TMDB عند توفرها.';

  @override
  String get favoriteGenres => 'الأنواع المفضلة';

  @override
  String get favoriteGenresHint =>
      'اختر الأنواع التي تفضلها لتخصيص قسم \"مقترح لك\" في الرئيسية. اتركه فارغًا ليعتمد على سجل مشاهدتك بدلاً من ذلك.';

  @override
  String get subtitleLanguage => 'الترجمة';

  @override
  String get subtitleLanguageHint =>
      'خوادم قليلة فقط تدعم طلب لغة ترجمة افتراضية — البقية تتجاهل هذا الخيار وتستخدم قائمة الترجمة الخاصة بمشغلها.';

  @override
  String get subtitleAuto => 'تلقائي (حسب لغة التطبيق)';

  @override
  String get subtitleArabic => 'عربي دائمًا';

  @override
  String get subtitleOff => 'إيقاف';

  @override
  String get kidsMode => 'وضع الأطفال';

  @override
  String get kidsModeHint =>
      'يقصر تصفح الرئيسية والأقسام على المحتوى المناسب للعائلة (G/PG). البحث النصي لا يتأثر بهذا الخيار.';

  @override
  String get productionStudios => 'استوديوهات الإنتاج';

  @override
  String get noMoviesForPlatform => 'لا توجد أفلام لهذه المنصة.';

  @override
  String get youAreOffline => 'أنت غير متصل بالإنترنت';

  @override
  String get connectToInternetToWatch =>
      'يرجى الاتصال بالإنترنت لمشاهدة هذا العمل.';

  @override
  String get goBack => 'رجوع';

  @override
  String get selectStreamingServer => 'اختر خادم البث';

  @override
  String get switchServer => 'تغيير الخادم';

  @override
  String get lockOrientation => 'قفل اتجاه الشاشة';

  @override
  String get unlockOrientation => 'إلغاء قفل اتجاه الشاشة';

  @override
  String seasonEpisodeLabel(int season, int episode) {
    return 'الموسم $season، الحلقة $episode';
  }

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingTitle1 => 'اكتشف الأفلام والمسلسلات';

  @override
  String get onboardingBody1 =>
      'تصفح الأكثر رواجاً والأعلى تقييماً، بالإضافة لمحتوى عربي وكرتون مخصص.';

  @override
  String get onboardingTitle2 => 'شاهد بلغتك';

  @override
  String get onboardingBody2 =>
      'بدّل بين الإنجليزية والعربية من الإعدادات - شكل التطبيق ولغة المحتوى يتكيفان تلقائيًا.';

  @override
  String get onboardingTitle3 => 'تابع كل ما تشاهده';

  @override
  String get onboardingBody3 =>
      'أضف العناوين لقائمتي واستمر من حيث توقفت مع استمر في المشاهدة.';
}
