import '../../core/utils/app_time.dart';
import '../models/models.dart';
import 'festivals_part1.dart';
import 'festivals_part2.dart';

export 'festivals_part1.dart' show kFestivalCategories;

/// Combined list of all 14 bundled Tamil festivals.
final List<Festival> kAllFestivals = <Festival>[
  ...kFestivalsPart1,
  ...kFestivalsPart2,
];

/// Pongal 4-day detailed breakdown for the cultural encyclopedia screen.
class PongalDayInfo {
  const PongalDayInfo({
    required this.dayNumber,
    required this.titleEn,
    required this.titleTa,
    required this.summary,
  });

  final int dayNumber;
  final String titleEn;
  final String titleTa;
  final String summary;
}

const List<PongalDayInfo> kPongalDays = <PongalDayInfo>[
  PongalDayInfo(
    dayNumber: 1,
    titleEn: 'Bhogi Pongal',
    titleTa: 'போகிப் பொங்கல்',
    summary:
        'Homes are thoroughly cleaned, painted and refreshed. Unused belongings are cleared out to welcome new beginnings on the last day of Margazhi.',
  ),
  PongalDayInfo(
    dayNumber: 2,
    titleEn: 'Thai Pongal',
    titleTa: 'தைப் பொங்கல்',
    summary:
        'The main harvest day. Freshly harvested rice is boiled in milk and jaggery in a decorated pot tied with turmeric leaves until it overflows with cries of "Pongalo Pongal!"',
  ),
  PongalDayInfo(
    dayNumber: 3,
    titleEn: 'Mattu Pongal',
    titleTa: 'மாட்டுப் பொங்கல்',
    summary:
        'A day of gratitude for cattle that plough the fields and give milk. Cows and bulls are bathed, decorated with painted horns, bells and flower garlands, and fed sweet pongal.',
  ),
  PongalDayInfo(
    dayNumber: 4,
    titleEn: 'Kaanum Pongal',
    titleTa: 'காணும் பொங்கல்',
    summary:
        'A day for visiting family, honouring elders and siblings, outing by rivers or parks, and placing leftover food on turmeric leaves for birds (Kakkai pidi).',
  ),
];

/// Extra Pongal cultural highlights (traditional cooking, sugarcane, kolam).
const List<Map<String, String>> kPongalHighlights = <Map<String, String>>[
  <String, String>{
    'title': 'Traditional Cooking',
    'body':
        'Newly harvested rice is cooked in an earthen or bronze pot (paanai) with milk, jaggery, cardamom, ghee and roasted cashews. A fresh turmeric plant is tied around the neck of the pot as a sign of auspiciousness.',
  },
  <String, String>{
    'title': 'Sugarcane Traditions',
    'body':
        'Whole stalks of fresh sugarcane (karumbu) stand beside the cooking pot and front doorway. Sharing sweet sugarcane symbolises wishing everyone a joyful and harmonious year ahead.',
  },
  <String, String>{
    'title': 'Kolam (Pulli & Sikku)',
    'body':
        'At dawn on Thai Pongal, intricate geometric kolams are drawn using rice flour on freshly washed entrances — often portraying a boiling pongal pot, radiant sun rays and sugarcane stalks. Rice flour also feeds ants and birds.',
  },
];

/// Default preparation checklists required by the Festivo planner.
const Map<String, List<String>> kDefaultChecklists = <String, List<String>>{
  'pong': <String>[
    'Clean the house',
    'Purchase rice',
    'Purchase jaggery',
    'Arrange sugarcane',
    'Prepare cooking area',
    'Prepare Pongal',
    'Draw Kolam',
    'Organize celebrations',
  ],
  'deepavali': <String>[
    'Clean the house',
    'Purchase clothes',
    'Prepare sweets',
    'Prepare snacks',
    'Arrange decorations',
    'Organize celebrations',
  ],
  'karthigai': <String>[
    'Soak and dry clay agal lamps',
    'Buy sesame oil and cotton wicks',
    'Draw rice-flour kolam at entrance',
    'Prepare pori urundai and appam',
    'Arrange lamps along threshold',
    'Light lamps together at sunset',
  ],
  'navaratri': <String>[
    'Clean and arrange Golu steps',
    'Unpack and place traditional dolls',
    'Prepare thamboolam bags for guests',
    'Plan daily sundal menu',
    'Invite neighbours and family',
  ],
  'tamilnewyear': <String>[
    'Clean the home and entrance',
    'Prepare mango and neem-flower pachadi',
    'Arrange auspicious morning tray (mirror, fruit, flowers)',
    'Buy new clothes for family',
    'Plan temple visit and elder greetings',
  ],
};

/// Default shopping list templates per festival.
const Map<String, List<String>> kDefaultShoppingItems = <String, List<String>>{
  'pong': <String>[
    'Raw harvest rice',
    'Jaggery (vellam)',
    'Fresh milk & ghee',
    'Sugarcane stalks',
    'Fresh turmeric plant',
    'Cashews, raisins & cardamom',
    'Kolam powder / rice flour',
  ],
  'deepavali': <String>[
    'New clothes for family',
    'Sesame oil (nallennai)',
    'Besan, sugar & ghee for sweets',
    'Rice flour for murukku',
    'Clay agal lamps & wicks',
    'Fresh flowers & mango leaves',
  ],
};

/// Fallback checklist for festivals without a specific template.
const List<String> kGenericChecklist = <String>[
  'Clean and tidy the home',
  'Prepare traditional food offerings',
  'Gather flowers, lamps and pooja essentials',
  'Invite family and share greetings',
  'Review approximate festival timing',
];

/// Curated, trustworthy Tamil cultural facts shown on the Home dashboard.
const List<String> kCulturalFacts = <String>[
  'Tamil festivals follow both solar months (like Thai Pongal and Puthandu) and lunar stars (like Karthigai Deepam and Thai Poosam).',
  'Drawing a traditional rice-flour kolam at dawn is an art form that welcomes guests while also feeding ants and birds.',
  'The word "Pongal" literally means "to boil over", symbolising hope for abundance and prosperity.',
  'Karthigai Deepam is referenced in ancient Sangam Tamil literature, making it one of Tamil Nadu\'s oldest recorded festivals.',
  'Tamil New Year\'s mango pachadi balances sweet, sour, bitter and tangy flavours to reflect life\'s varied experiences.',
  'In Tamil homes, Deepavali begins before sunrise with a warm sesame-oil bath called Ganga Snanam.',
];

/// Suggested prompts shown in Festivo AI.
const List<String> kSuggestedAiQuestions = <String>[
  'Why do we celebrate Pongal?',
  'What is Mattu Pongal?',
  'Why do people light lamps during Karthigai Deepam?',
  'What are traditional Deepavali sweets?',
  'How is Tamil New Year celebrated?',
];

/// Tamil Nadu regions/states for filtering and profile editing.
const List<String> kFestivalRegions = <String>[
  'All',
  'Tamil Nadu',
  'Madurai',
  'Kaveri basin',
  'Srirangam & Tamil Nadu',
];

const List<String> kMonthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Inclusive date window (start → end) in which a festival is celebrated.
class FestivalWindow {
  const FestivalWindow({required this.start, required this.end});

  /// First day of the festival.
  final DateTime start;

  /// Last day of the festival (equals [start] for single-day festivals).
  final DateTime end;

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);
}

/// Next inclusive occurrence of [festival] on or after [reference].
///
/// Multi-day festivals keep their full window: while today falls inside the
/// window the festival is treated as *ongoing* (start of this year) instead of
/// being rolled over to the following year. Once the window has finished the
/// next year's window is returned, so a finished festival can never surface as
/// "upcoming" and a countdown can never go negative across a year boundary.
FestivalWindow nextOccurrenceWindowOf(Festival festival, DateTime reference) {
  final DateTime today =
      DateTime(reference.year, reference.month, reference.day);
  int year = today.year;
  FestivalWindow window = _windowForYear(festival, year);
  if (today.isAfter(window.end)) {
    year += 1;
    window = _windowForYear(festival, year);
  }
  return window;
}

/// Occurrence window of [festival] inside [year] (month/day anchored, so it
/// works for any year — including December → January transitions).
FestivalWindow _windowForYear(Festival festival, int year) {
  DateTime start = DateTime(year, festival.approxMonth, festival.approxDay);
  DateTime end = start;

  // Seed data carries the authoritative multi-day range (e.g. Pongal
  // 14 – 17 January); reuse its month/day for the requested year.
  for (final FestivalDate d in festival.dates) {
    if (d.endDate != null) {
      start = DateTime(year, d.startDate.month, d.startDate.day);
      end = DateTime(year, d.endDate!.month, d.endDate!.day);
      break;
    }
  }
  if (end.isBefore(start)) end = start;
  return FestivalWindow(start: start, end: end);
}

/// First day of [festival]'s next occurrence, relative to [reference].
///
/// Kept for call sites (planner, notifications) that only need the start date.
DateTime nextOccurrenceOf(Festival festival, DateTime reference) =>
    nextOccurrenceWindowOf(festival, reference).start;

/// Whole days from [reference] to [festival]'s next occurrence — never
/// negative (an ongoing or same-day festival returns `0`).
int daysUntilFestival(Festival festival, DateTime reference) =>
    daysBetween(
      DateTime(reference.year, reference.month, reference.day),
      nextOccurrenceOf(festival, reference),
    );

/// Helper to return upcoming festivals sorted from [referenceDate].
///
/// Festivals that are currently ongoing (their window includes the reference
/// day) sort first; fully finished festivals are pushed to the next year, so
/// nothing already past is ever returned.
List<Festival> upcomingFestivalsFrom(DateTime referenceDate,
    {List<Festival>? source}) {
  final List<Festival> itemsSource = source ?? kAllFestivals;
  final List<_FestivalWithNextDate> items = itemsSource
      .map((f) => _FestivalWithNextDate(
            festival: f,
            nextDate: nextOccurrenceOf(f, referenceDate),
          ))
      .toList()
    ..sort((a, b) {
      final int byDate = a.nextDate.compareTo(b.nextDate);
      if (byDate != 0) return byDate;
      return a.festival.nameEn.compareTo(b.festival.nameEn);
    });
  return items.map((e) => e.festival).toList();
}

/// Date label for [festival]'s next occurrence, always carrying the year the
/// festival actually falls in (never a stale seed year).
String festivalDateLabel(Festival festival, {DateTime? reference}) {
  final DateTime referenceDate = reference ?? AppTime.now();
  return festival
      .dateLabelForYear(nextOccurrenceOf(festival, referenceDate).year);
}

class _FestivalWithNextDate {
  const _FestivalWithNextDate({required this.festival, required this.nextDate});
  final Festival festival;
  final DateTime nextDate;
}
