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
  String get railDubbedAnimation => 'كرتون مدبلج';

  @override
  String get dubbedBadge => 'مدبلج';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get play => 'تشغيل';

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
  String get contentLanguage => 'لغة المحتوى';

  @override
  String get contentLanguageHint =>
      'يعكس تخطيط التطبيق من اليمين إلى اليسار ويطلب العناوين والوصف بالعربية من TMDB عند توفرها.';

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
  String seasonEpisodeLabel(int season, int episode) {
    return 'الموسم $season، الحلقة $episode';
  }
}
