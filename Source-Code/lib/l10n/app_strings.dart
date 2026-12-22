import 'package:material_ui/material_ui.dart';

/// Simple, dependency-free English/Tamil string table.
///
/// Every user-facing string in Festivo goes through [AppStrings] so the whole
/// app can flip between `en` and `ta`. Lookups fall back to English and then
/// to the key itself, so a missing translation never crashes a screen.
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  String get lang => locale.languageCode == 'ta' ? 'ta' : 'en';

  /// Translate [key]; falls back to English, then to the raw key.
  String t(String key) {
    final Map<String, String>? entry = _table[key];
    if (entry == null) return key;
    return entry[lang] ?? entry['en'] ?? key;
  }

  // ---------------------------------------------------------------- basics
  String get appName => 'Festivo';
  String get tagline => t('tagline');
  String get continueLabel => t('continue');
  String get skip => t('skip');
  String get next => t('next');
  String get back => t('back');
  String get done => t('done');
  String get cancel => t('cancel');
  String get save => t('save');
  String get delete => t('delete');
  String get edit => t('edit');
  String get search => t('search');
  String get retry => t('retry');
  String get loading => t('loading');
  String get error => t('error');
  String get seeAll => t('seeAll');
  String get all => t('all');
  String get ok => t('ok');
  String get close => t('close');
  String get add => t('add');
  String get share => t('share');
  String get comingSoon => t('comingSoon');

  // ------------------------------------------------------------------ nav
  String get navHome => t('navHome');
  String get navExplore => t('navExplore');
  String get navCalendar => t('navCalendar');
  String get navPlanner => t('navPlanner');
  String get navProfile => t('navProfile');

  // ----------------------------------------------------------- onboarding
  String get onboarding1Title => t('onboarding1Title');
  String get onboarding1Body => t('onboarding1Body');
  String get onboarding2Title => t('onboarding2Title');
  String get onboarding2Body => t('onboarding2Body');
  String get onboarding3Title => t('onboarding3Title');
  String get onboarding3Body => t('onboarding3Body');
  String get getStarted => t('getStarted');

  // ----------------------------------------------------------------- home
  String get greetingMorning => t('greetingMorning');
  String get greetingAfternoon => t('greetingAfternoon');
  String get greetingEvening => t('greetingEvening');
  String get featuredFestival => t('featuredFestival');
  String get upcomingFestivals => t('upcomingFestivals');
  String get popularFestivals => t('popularFestivals');
  String get categories => t('categories');
  String get culturalFacts => t('culturalFacts');
  String get quickActions => t('quickActions');
  String get daysAway => t('daysAway');
  String get today => t('today');
  String get searchFestivals => t('searchFestivals');
  String get myPlans => t('myPlans');
  String get viewCalendar => t('viewCalendar');
  String get todaysFocus => t('todaysFocus');

  // -------------------------------------------------------------- explore
  String get exploreTitle => t('exploreTitle');
  String get searchHint => t('searchHint');
  String get filterBy => t('filterBy');
  String get category => t('category');
  String get month => t('month');
  String get region => t('region');
  String get noResults => t('noResults');
  String get noResultsBody => t('noResultsBody');
  String get clearFilters => t('clearFilters');
  String get festivalsFound => t('festivalsFound');

  // --------------------------------------------------------------- detail
  String get introduction => t('introduction');
  String get significance => t('significance');
  String get history => t('history');
  String get customs => t('customs');
  String get rituals => t('rituals');
  String get foods => t('foods');
  String get regionalVariations => t('regionalVariations');
  String get celebrationGuide => t('celebrationGuide');
  String get interestingFacts => t('interestingFacts');
  String get relatedFestivals => t('relatedFestivals');
  String get addToFavorites => t('addToFavorites');
  String get removeFromFavorites => t('removeFromFavorites');
  String get addToPlanner => t('addToPlanner');
  String get setReminder => t('setReminder');
  String get festivalDate => t('festivalDate');
  String get approximateDateNote => t('approximateDateNote');

  /// Approximate-date disclaimer with the `{year}` placeholder resolved to
  /// [year], so the note always matches the year being displayed.
  String approximateDateNoteForYear(int year) =>
      approximateDateNote.replaceAll('{year}', '$year');

  // -------------------------------------------------------------- planner
  String get plannerTitle => t('plannerTitle');
  String get createPlan => t('createPlan');
  String get noPlans => t('noPlans');
  String get noPlansBody => t('noPlansBody');
  String get addTask => t('addTask');
  String get taskHint => t('taskHint');
  String get totalTasks => t('totalTasks');
  String get completedTasks => t('completedTasks');
  String get pendingTasks => t('pendingTasks');
  String get completion => t('completion');
  String get shoppingList => t('shoppingList');
  String get addShoppingItem => t('addShoppingItem');
  String get planTitle => t('planTitle');
  String get planTitleHint => t('planTitleHint');

  /// Plan-title example with the `{year}` placeholder resolved to [year].
  String planTitleHintForYear(int year) =>
      planTitleHint.replaceAll('{year}', '$year');
  String get selectFestival => t('selectFestival');
  String get defaultChecklist => t('defaultChecklist');
  String get customChecklist => t('customChecklist');
  String get deletePlanConfirm => t('deletePlanConfirm');
  String get progress => t('progress');
  String get noTasks => t('noTasks');

  // ------------------------------------------------------------- calendar
  String get calendarTitle => t('calendarTitle');
  String get upcoming => t('upcoming');
  String get noFestivalsOnDate => t('noFestivalsOnDate');
  String get reminders => t('reminders');
  String get leadTime => t('leadTime');
  String get daysBefore => t('daysBefore');
  String get enableReminders => t('enableReminders');
  String get notificationsOff => t('notificationsOff');
  String get permissionNeeded => t('permissionNeeded');
  String get openSettingsCta => t('openSettingsCta');

  // -------------------------------------------------------------- profile
  String get profileTitle => t('profileTitle');
  String get favorites => t('favorites');
  String get savedPlans => t('savedPlans');
  String get settings => t('settings');
  String get language => t('language');
  String get theme => t('theme');
  String get themeLight => t('themeLight');
  String get themeDark => t('themeDark');
  String get themeSystem => t('themeSystem');
  String get notificationPrefs => t('notificationPrefs');
  String get privacy => t('privacy');
  String get aboutFestivo => t('aboutFestivo');
  String get version => t('version');
  String get noFavorites => t('noFavorites');
  String get noFavoritesBody => t('noFavoritesBody');
  String get tamil => t('tamil');
  String get english => t('english');
  String get offlineMode => t('offlineMode');

  // ------------------------------------------------------- edit profile
  String get editProfile => t('editProfile');
  String get name => t('name');
  String get dateOfBirth => t('dateOfBirth');
  String get gender => t('gender');
  String get preferredLanguage => t('preferredLanguage');
  String get nameRequired => t('nameRequired');
  String get profileSaved => t('profileSaved');
  String get profileNotSetUp => t('profileNotSetUp');
  String get profileDetailsHint => t('profileDetailsHint');
  String get clear => t('clear');
  String get genderMale => t('genderMale');
  String get genderFemale => t('genderFemale');
  String get genderOther => t('genderOther');
  String get genderPreferNotToSay => t('genderPreferNotToSay');

  static const Map<String, Map<String, String>> _table =
      <String, Map<String, String>>{
    'tagline': {
      'en': 'Explore Tamil Culture. Celebrate Every Tradition.',
      'ta': 'தமிழ்ப் பண்பாட்டை ஆராயுங்கள். ஒவ்வொரு பாரம்பரியத்தையும் கொண்டாடுங்கள்.',
    },
    'continue': {'en': 'Continue', 'ta': 'தொடரவும்'},
    'skip': {'en': 'Skip', 'ta': 'தவிர்க்க'},
    'next': {'en': 'Next', 'ta': 'அடுத்து'},
    'back': {'en': 'Back', 'ta': 'பின்'},
    'done': {'en': 'Done', 'ta': 'முடிந்தது'},
    'cancel': {'en': 'Cancel', 'ta': 'ரத்து'},
    'save': {'en': 'Save', 'ta': 'சேமி'},
    'delete': {'en': 'Delete', 'ta': 'நீக்கு'},
    'edit': {'en': 'Edit', 'ta': 'திருத்து'},
    'search': {'en': 'Search', 'ta': 'தேடல்'},
    'retry': {'en': 'Retry', 'ta': 'மீண்டும்'},
    'loading': {'en': 'Loading', 'ta': 'ஏற்றுகிறது'},
    'error': {'en': 'Something went wrong', 'ta': 'ஏதோ தவறு நடந்தது'},
    'seeAll': {'en': 'See all', 'ta': 'அனைத்தையும் காண'},
    'all': {'en': 'All', 'ta': 'அனைத்தும்'},
    'ok': {'en': 'OK', 'ta': 'சரி'},
    'close': {'en': 'Close', 'ta': 'மூடு'},
    'add': {'en': 'Add', 'ta': 'சேர்'},
    'share': {'en': 'Share', 'ta': 'பகிர்'},
    'comingSoon': {'en': 'Coming soon', 'ta': 'விரைவில்'},

    'navHome': {'en': 'Home', 'ta': 'முகப்பு'},
    'navExplore': {'en': 'Explore', 'ta': 'ஆராய்வு'},
    'navCalendar': {'en': 'Calendar', 'ta': 'நாட்காட்டி'},
    'navPlanner': {'en': 'Planner', 'ta': 'திட்டம்'},
    'navProfile': {'en': 'Profile', 'ta': 'சுயவிவரம்'},

    'onboarding1Title': {'en': 'Discover Tamil Festivals', 'ta': 'தமிழ்ப் பண்டிகைகளைக் கண்டறியுங்கள்'},
    'onboarding1Body': {
      'en': 'From Pongal to Deepavali, explore fourteen treasured celebrations with dates, meanings and stories.',
      'ta': 'பொங்கல் முதல் தீபாவளி வரை, பதினான்கு விழாக்களை தேதி, பொருள் மற்றும் கதைகளுடன் ஆராயுங்கள்.',
    },
    'onboarding2Title': {'en': 'Understand Every Tradition', 'ta': 'ஒவ்வொரு பாரம்பரியத்தையும் புரிந்துகொள்ளுங்கள்'},
    'onboarding2Body': {
      'en': 'Read about rituals, kolam, traditional foods, regional customs and the history behind each festival.',
      'ta': 'சடங்குகள், கோலம், பாரம்பரிய உணவுகள், பிராந்திய வழக்கங்கள் மற்றும் வரலாற்றைப் படியுங்கள்.',
    },
    'onboarding3Title': {'en': 'Plan and Celebrate', 'ta': 'திட்டமிட்டு கொண்டாடுங்கள்'},
    'onboarding3Body': {
      'en': 'Build checklists, track preparation and get reminders before the day.',
      'ta': 'செக்லிஸ்ட் உருவாக்கி, தயாரிப்பைக் கண்காணித்து, நாளுக்கு முன் நினைவூட்டல்கள் பெறுங்கள்.',
    },
    'getStarted': {'en': 'Get started', 'ta': 'தொடங்குங்கள்'},

    'greetingMorning': {'en': 'Good morning', 'ta': 'காலை வணக்கம்'},
    'greetingAfternoon': {'en': 'Good afternoon', 'ta': 'மதிய வணக்கம்'},
    'greetingEvening': {'en': 'Good evening', 'ta': 'மாலை வணக்கம்'},
    'featuredFestival': {'en': 'Featured festival', 'ta': 'சிறப்பு விழா'},
    'upcomingFestivals': {'en': 'Upcoming festivals', 'ta': 'வரவிருக்கும் விழாக்கள்'},
    'popularFestivals': {'en': 'Popular festivals', 'ta': 'பிரபலமான விழாக்கள்'},
    'categories': {'en': 'Categories', 'ta': 'வகைகள்'},
    'culturalFacts': {'en': 'Cultural facts', 'ta': 'பண்பாட்டு உண்மைகள்'},
    'quickActions': {'en': 'Quick actions', 'ta': 'விரைவு செயல்கள்'},
    'daysAway': {'en': 'days away', 'ta': 'நாட்களில்'},
    'today': {'en': 'Today', 'ta': 'இன்று'},
    'searchFestivals': {'en': 'Search festivals', 'ta': 'விழாக்களைத் தேடுங்கள்'},
    'myPlans': {'en': 'My plans', 'ta': 'என் திட்டங்கள்'},
    'viewCalendar': {'en': 'View calendar', 'ta': 'நாட்காட்டியைக் காண'},
    'todaysFocus': {'en': 'Today in culture', 'ta': 'பண்பாட்டில் இன்று'},

    'exploreTitle': {'en': 'Explore', 'ta': 'ஆராய்வு'},
    'searchHint': {'en': 'Search festivals in Tamil or English', 'ta': 'தமிழில் அல்லது ஆங்கிலத்தில் விழாக்களைத் தேடுங்கள்'},
    'filterBy': {'en': 'Filters', 'ta': 'வடிகட்டிகள்'},
    'category': {'en': 'Category', 'ta': 'வகை'},
    'month': {'en': 'Month', 'ta': 'மாதம்'},
    'region': {'en': 'Region', 'ta': 'பிராந்தியம்'},
    'noResults': {'en': 'No festivals found', 'ta': 'விழாக்கள் எதுவும் இல்லை'},
    'noResultsBody': {'en': 'Try a different keyword or clear the filters.', 'ta': 'வேறு சொல்லை முயற்சிக்கவும் அல்லது வடிகட்டிகளை நீக்கவும்.'},
    'clearFilters': {'en': 'Clear filters', 'ta': 'வடிகட்டிகளை நீக்கு'},
    'festivalsFound': {'en': 'festivals', 'ta': 'விழாக்கள்'},

    'introduction': {'en': 'Introduction', 'ta': 'அறிமுகம்'},
    'significance': {'en': 'Cultural significance', 'ta': 'பண்பாட்டு முக்கியத்துவம்'},
    'history': {'en': 'Historical background', 'ta': 'வரலாற்றுப் பின்னணி'},
    'customs': {'en': 'Traditional customs', 'ta': 'பாரம்பரிய வழக்கங்கள்'},
    'rituals': {'en': 'Rituals', 'ta': 'சடங்குகள்'},
    'foods': {'en': 'Traditional foods', 'ta': 'பாரம்பரிய உணவுகள்'},
    'regionalVariations': {'en': 'Regional variations', 'ta': 'பிராந்திய வேறுபாடுகள்'},
    'celebrationGuide': {'en': 'Celebration guide', 'ta': 'கொண்டாட்ட வழிகாட்டி'},
    'interestingFacts': {'en': 'Interesting facts', 'ta': 'சுவாரஸ்யமான உண்மைகள்'},
    'relatedFestivals': {'en': 'Related festivals', 'ta': 'தொடர்புடைய விழாக்கள்'},
    'addToFavorites': {'en': 'Add to favourites', 'ta': 'பிடித்தவற்றில் சேர்'},
    'removeFromFavorites': {'en': 'Remove from favourites', 'ta': 'பிடித்தவற்றில் இருந்து நீக்கு'},
    'addToPlanner': {'en': 'Add to planner', 'ta': 'திட்டத்தில் சேர்'},
    'setReminder': {'en': 'Set reminder', 'ta': 'நினைவூட்டல் அமை'},
    'festivalDate': {'en': 'Date', 'ta': 'தேதி'},
    'approximateDateNote': {
      'en': 'Dates follow the Tamil/lunar calendar and shift every year. The dates shown are approximate for {year} - confirm with a panchang before making plans.',
      'ta': 'தேதிகள் தமிழ்/சந்திர நாட்காட்டியைப் பின்பற்றுகின்றன, ஆண்டுதோறும் மாறும். காட்டப்படும் தேதிகள் {year}-க்கான ஏறத்தாழ தேதிகள் - திட்டமிடும் முன் பஞ்சாங்கத்தில் உறுதிப்படுத்தவும்.',
    },

    'plannerTitle': {'en': 'Festival planner', 'ta': 'விழாத் திட்டம்'},
    'createPlan': {'en': 'Create plan', 'ta': 'திட்டம் உருவாக்கு'},
    'noPlans': {'en': 'No plans yet', 'ta': 'இதுவரை திட்டங்கள் இல்லை'},
    'noPlansBody': {'en': 'Create a plan for a festival and Festivo will add a ready-made checklist for you.', 'ta': 'ஒரு விழாவுக்கு திட்டம் உருவாக்குங்கள், Festivo தயாரான செக்லிஸ்ட்டைச் சேர்க்கும்.'},
    'addTask': {'en': 'Add task', 'ta': 'பணி சேர்'},
    'taskHint': {'en': 'e.g. Draw kolam at the entrance', 'ta': 'எ.கா.: வாசலில் கோலம் போடு'},
    'totalTasks': {'en': 'Total', 'ta': 'மொத்தம்'},
    'completedTasks': {'en': 'Completed', 'ta': 'முடிந்தது'},
    'pendingTasks': {'en': 'Pending', 'ta': 'நிலுவையில்'},
    'completion': {'en': 'Completion', 'ta': 'நிறைவு'},
    'shoppingList': {'en': 'Shopping list', 'ta': 'வாங்கும் பட்டியல்'},
    'addShoppingItem': {'en': 'Add item', 'ta': 'பொருள் சேர்'},
    'planTitle': {'en': 'Plan title', 'ta': 'திட்டத் தலைப்பு'},
    'planTitleHint': {'en': 'e.g. Pongal {year} at home', 'ta': 'எ.கா.: {year} பொங்கல் வீட்டில்'},
    'selectFestival': {'en': 'Select festival', 'ta': 'விழாவைத் தேர்வுசெய்'},
    'defaultChecklist': {'en': 'Suggested checklist', 'ta': 'பரிந்துரை செக்லிஸ்ட்'},
    'customChecklist': {'en': 'Your tasks', 'ta': 'உங்கள் பணிகள்'},
    'deletePlanConfirm': {'en': 'Delete this plan and all of its tasks?', 'ta': 'இந்தத் திட்டத்தையும் அதன் பணிகளையும் நீக்கவா?'},
    'progress': {'en': 'Progress', 'ta': 'முன்னேற்றம்'},
    'noTasks': {'en': 'No tasks yet', 'ta': 'பணிகள் இல்லை'},

    'calendarTitle': {'en': 'Calendar', 'ta': 'நாட்காட்டி'},
    'upcoming': {'en': 'Upcoming', 'ta': 'வரவிருக்கும்'},
    'noFestivalsOnDate': {'en': 'No festivals on this date', 'ta': 'இந்தத் தேதியில் விழாக்கள் இல்லை'},
    'reminders': {'en': 'Reminders', 'ta': 'நினைவூட்டல்கள்'},
    'leadTime': {'en': 'Remind me', 'ta': 'நினைவூட்டு'},
    'daysBefore': {'en': 'days before', 'ta': 'நாட்களுக்கு முன்'},
    'enableReminders': {'en': 'Festival reminders', 'ta': 'விழா நினைவூட்டல்கள்'},
    'notificationsOff': {'en': 'Notifications are disabled', 'ta': 'அறிவிப்புகள் முடக்கப்பட்டுள்ளன'},
    'permissionNeeded': {'en': 'Allow notification permission to receive festival reminders.', 'ta': 'விழா நினைவூட்டல்கள் பெற அறிவிப்பு அனுமதி வழங்கவும்.'},
    'openSettingsCta': {'en': 'Enable notifications', 'ta': 'அறிவிப்புகளை இயக்கு'},

    'profileTitle': {'en': 'Profile', 'ta': 'சுயவிவரம்'},
    'favorites': {'en': 'Favourites', 'ta': 'பிடித்தவை'},
    'savedPlans': {'en': 'Saved plans', 'ta': 'சேமித்த திட்டங்கள்'},
    'settings': {'en': 'Settings', 'ta': 'அமைப்புகள்'},
    'language': {'en': 'Language', 'ta': 'மொழி'},
    'theme': {'en': 'Appearance', 'ta': 'தோற்றம்'},
    'themeLight': {'en': 'Light', 'ta': 'வெளிச்சம்'},
    'themeDark': {'en': 'Dark', 'ta': 'இருள்'},
    'themeSystem': {'en': 'System', 'ta': 'கணினி'},
    'notificationPrefs': {'en': 'Notifications', 'ta': 'அறிவிப்புகள்'},
    'privacy': {'en': 'Privacy', 'ta': 'தனியுரிமை'},
    'aboutFestivo': {'en': 'About Festivo', 'ta': 'Festivo பற்றி'},
    'version': {'en': 'Version', 'ta': 'பதிப்பு'},
    'noFavorites': {'en': 'No favourites yet', 'ta': 'பிடித்தவை இல்லை'},
    'noFavoritesBody': {'en': 'Tap the heart on any festival to save it here.', 'ta': 'எந்த விழாவிலும் இதயத்தை அழுத்தி இங்கே சேமிக்கவும்.'},
    'editProfile': {'en': 'Edit profile', 'ta': 'சுயவிவரத்தைத் திருத்து'},
    'name': {'en': 'Name', 'ta': 'பெயர்'},
    'dateOfBirth': {'en': 'Date of birth', 'ta': 'பிறந்த தேதி'},
    'gender': {'en': 'Gender', 'ta': 'பாலினம்'},
    'preferredLanguage': {'en': 'Preferred language', 'ta': 'விருப்ப மொழி'},
    'nameRequired': {'en': 'Please enter your name', 'ta': 'உங்கள் பெயரை உள்ளிடவும்'},
    'profileSaved': {'en': 'Profile saved', 'ta': 'சுயவிவரம் சேமிக்கப்பட்டது'},
    'profileNotSetUp': {'en': 'Add your name', 'ta': 'பெயரைச் சேர்க்கவும்'},
    'profileDetailsHint': {
      'en': 'Tap Edit profile to add your date of birth, gender and preferred language.',
      'ta': 'பிறந்த தேதி, பாலினம் மற்றும் விருப்ப மொழியைச் சேர்க்க சுயவிவரத்தைத் திருத்து பொத்தானை அழுத்தவும்.',
    },
    'clear': {'en': 'Clear', 'ta': 'அழிக்க'},
    'genderMale': {'en': 'Male', 'ta': 'ஆண்'},
    'genderFemale': {'en': 'Female', 'ta': 'பெண்'},
    'genderOther': {'en': 'Other', 'ta': 'மற்றவை'},
    'genderPreferNotToSay': {'en': 'Prefer not to say', 'ta': 'கூற விரும்பவில்லை'},
    'tamil': {'en': 'Tamil', 'ta': 'தமிழ்'},
    'english': {'en': 'English', 'ta': 'ஆங்கிலம்'},
    'offlineMode': {'en': 'Offline mode - showing bundled festival content', 'ta': 'ஆஃப்லைன் முறை - சேர்க்கப்பட்ட விழா உள்ளடக்கம்'},
  };
}
