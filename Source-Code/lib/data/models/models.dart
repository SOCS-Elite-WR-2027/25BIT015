import 'package:material_ui/material_ui.dart';

/// Domain models for Festivo.
///
/// Every model is plain, immutable and JSON-mappable (`fromMap`/`toMap`) so the
/// same class can be fed by the bundled seed data, `shared_preferences` or a
/// Supabase table without conversion layers.

/// The Gregorian year the bundled seed dates (`dateLabel`, `dateNote` and the
/// `FestivalDate` rows) were authored for. Display code rewrites these labels
/// for the year a festival actually occurs in, so no hardcoded year can go
/// stale when the app is used in a later year.
const int kSeedFestivalYear = 2026;

/// Replaces every `20xx` year token in [text] with [year].
String reyear(String text, int year) {
  if (text.isEmpty || year == kSeedFestivalYear) return text;
  return text.replaceAll(RegExp(r'\b20\d{2}\b'), '$year');
}


// ------------------------------------------------------------------ content

class FestivalCategory {
  const FestivalCategory({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameTa,
    required this.description,
    required this.icon,
    this.sortOrder = 0,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String nameTa;
  final String description;
  final IconData icon;
  final int sortOrder;

  String localised(String lang) => lang == 'ta' ? nameTa : nameEn;

  factory FestivalCategory.fromMap(Map<String, dynamic> map) =>
      FestivalCategory(
        id: map['id'] as String,
        slug: map['slug'] as String,
        nameEn: map['name_en'] as String,
        nameTa: map['name_ta'] as String,
        description: (map['description'] as String?) ?? '',
        icon: iconFromName(map['icon'] as String?),
        sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      );

  static IconData iconFromName(String? name) {
    switch (name) {
      case 'temple':
        return Icons.temple_hindu_outlined;
      case 'agriculture':
        return Icons.grass_outlined;
      case 'celebration':
        return Icons.celebration_outlined;
      case 'season':
        return Icons.wb_sunny_outlined;
      case 'palette':
        return Icons.palette_outlined;
      case 'map':
        return Icons.map_outlined;
      default:
        return Icons.auto_awesome_outlined;
    }
  }
}

enum TraditionType { ritual, food, custom, story }

class Tradition {
  const Tradition({
    required this.id,
    required this.festivalId,
    required this.title,
    required this.body,
    required this.type,
    this.sortOrder = 0,
  });

  final String id;
  final String festivalId;
  final String title;
  final String body;
  final TraditionType type;
  final int sortOrder;

  factory Tradition.fromMap(Map<String, dynamic> map) => Tradition(
        id: map['id'] as String,
        festivalId: map['festival_id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        type: TraditionType.values.firstWhere(
          (t) => t.name == (map['type'] as String?),
          orElse: () => TraditionType.custom,
        ),
        sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'festival_id': festivalId,
        'title': title,
        'body': body,
        'type': type.name,
        'sort_order': sortOrder,
      };
}

class FestivalDate {
  const FestivalDate({
    required this.festivalId,
    required this.year,
    required this.startDate,
    this.endDate,
    this.tamilMonth,
    this.notes,
  });

  final String festivalId;
  final int year;
  final DateTime startDate;
  final DateTime? endDate;
  final String? tamilMonth;
  final String? notes;

  bool get isMultiDay => endDate != null && !endDate!.isAtSameMomentAs(startDate);

  factory FestivalDate.fromMap(Map<String, dynamic> map) => FestivalDate(
        festivalId: map['festival_id'] as String,
        year: (map['year'] as num).toInt(),
        startDate: DateTime.parse(map['start_date'] as String),
        endDate: map['end_date'] == null
            ? null
            : DateTime.parse(map['end_date'] as String),
        tamilMonth: map['tamil_month'] as String?,
        notes: map['notes'] as String?,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'festival_id': festivalId,
        'year': year,
        'start_date': startDate.toIso8601String().split('T').first,
        if (endDate != null)
          'end_date': endDate!.toIso8601String().split('T').first,
        if (tamilMonth != null) 'tamil_month': tamilMonth,
        if (notes != null) 'notes': notes,
      };
}

class Festival {
  const Festival({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.nameEn,
    required this.nameTa,
    required this.shortDescription,
    required this.introduction,
    required this.significance,
    required this.historicalBackground,
    required this.customs,
    required this.rituals,
    required this.foods,
    required this.regionalVariations,
    required this.celebrationGuide,
    required this.facts,
    required this.region,
    required this.emoji,
    required this.colorA,
    required this.colorB,
    required this.approxMonth,
    required this.approxDay,
    required this.dateLabel,
    required this.dateNote,
    required this.relatedIds,
    this.isFeatured = false,
    this.popularity = 0,
    this.traditions = const <Tradition>[],
    this.dates = const <FestivalDate>[],
  });

  final String id;
  final String categoryId;
  final String slug;
  final String nameEn;
  final String nameTa;
  final String shortDescription;
  final String introduction;
  final String significance;
  final String historicalBackground;
  final String customs;
  final String rituals;
  final String foods;
  final String regionalVariations;
  final String celebrationGuide;
  final List<String> facts;
  final String region;
  final String emoji;
  final int colorA;
  final int colorB;
  final int approxMonth;
  final int approxDay;
  final String dateLabel;
  final String dateNote;
  final List<String> relatedIds;
  final bool isFeatured;
  final int popularity;
  final List<Tradition> traditions;
  final List<FestivalDate> dates;

  String name(String lang) => lang == 'ta' ? nameTa : nameEn;

  Color get gradientStart => Color(colorA);
  Color get gradientEnd => Color(colorB);

  /// Approximate occurrence in the requested [year] (seed data is 2026).
  DateTime dateForYear(int year) => DateTime(year, approxMonth, approxDay);

  /// [dateLabel] rewritten for [year] so displayed festival dates always match
  /// the year the festival actually falls in.
  String dateLabelForYear(int year) => reyear(dateLabel, year);

  /// [dateNote] rewritten for [year] (same rules as [dateLabelForYear]).
  String dateNoteForYear(int year) => reyear(dateNote, year);


  /// The primary display date for the current seed year.
  FestivalDate? get primaryDate {
    if (dates.isEmpty) return null;
    final List<FestivalDate> sorted = List<FestivalDate>.from(dates)
      ..sort((a, b) => a.year.compareTo(b.year));
    return sorted.last;
  }

  factory Festival.fromMap(Map<String, dynamic> map) => Festival(
        id: map['id'] as String,
        categoryId: map['category_id'] as String,
        slug: map['slug'] as String,
        nameEn: map['name_en'] as String,
        nameTa: map['name_ta'] as String,
        shortDescription: (map['short_description'] as String?) ?? '',
        introduction: (map['introduction'] as String?) ?? '',
        significance: (map['significance'] as String?) ?? '',
        historicalBackground: (map['historical_background'] as String?) ?? '',
        customs: (map['customs'] as String?) ?? '',
        rituals: (map['rituals'] as String?) ?? '',
        foods: (map['foods'] as String?) ?? '',
        regionalVariations: (map['regional_variations'] as String?) ?? '',
        celebrationGuide: (map['celebration_guide'] as String?) ?? '',
        facts: (map['facts'] as List<dynamic>? ?? <dynamic>[])
            .cast<String>(),
        region: (map['region'] as String?) ?? 'Tamil Nadu',
        emoji: (map['emoji'] as String?) ?? '🎉',
        colorA: (map['color_a'] as num?)?.toInt() ?? 0xFF701C32,
        colorB: (map['color_b'] as num?)?.toInt() ?? 0xFFD6A64F,
        approxMonth: (map['approx_month'] as num).toInt(),
        approxDay: (map['approx_day'] as num).toInt(),
        dateLabel: (map['date_label'] as String?) ?? '',
        dateNote: (map['date_note'] as String?) ?? '',
        relatedIds:
            (map['related_ids'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
        isFeatured: (map['is_featured'] as bool?) ?? false,
        popularity: (map['popularity'] as num?)?.toInt() ?? 0,
      );
}

// -------------------------------------------------------------- user state

class PlannerTask {
  const PlannerTask({
    required this.id,
    required this.planId,
    required this.title,
    this.isDone = false,
    this.sortOrder = 0,
  });

  final String id;
  final String planId;
  final String title;
  final bool isDone;
  final int sortOrder;

  PlannerTask copyWith({bool? isDone, int? sortOrder, String? title}) =>
      PlannerTask(
        id: id,
        planId: planId,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'plan_id': planId,
        'title': title,
        'is_done': isDone,
        'sort_order': sortOrder,
      };

  factory PlannerTask.fromMap(Map<String, dynamic> map) => PlannerTask(
        id: map['id'] as String,
        planId: map['plan_id'] as String,
        title: map['title'] as String,
        isDone: (map['is_done'] as bool?) ?? false,
        sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      );
}

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.planId,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String planId;
  final String title;
  final bool isDone;

  ShoppingItem copyWith({bool? isDone}) => ShoppingItem(
        id: id,
        planId: planId,
        title: title,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'plan_id': planId,
        'title': title,
        'is_done': isDone,
      };

  factory ShoppingItem.fromMap(Map<String, dynamic> map) => ShoppingItem(
        id: map['id'] as String,
        planId: map['plan_id'] as String,
        title: map['title'] as String,
        isDone: (map['is_done'] as bool?) ?? false,
      );
}

class FestivalPlan {
  const FestivalPlan({
    required this.id,
    required this.title,
    this.festivalId,
    this.planDate,
    this.notes = '',
    this.status = 'active',
    this.tasks = const <PlannerTask>[],
    this.shopping = const <ShoppingItem>[],
    this.reminderDays = const <int>[],
  });

  final String id;
  final String title;
  final String? festivalId;
  final DateTime? planDate;
  final String notes;
  final String status;
  final List<PlannerTask> tasks;
  final List<ShoppingItem> shopping;
  final List<int> reminderDays;

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isDone).length;
  int get pendingTasks => totalTasks - completedTasks;
  double get completion =>
      totalTasks == 0 ? 0 : completedTasks / totalTasks;

  FestivalPlan copyWith({
    String? title,
    String? festivalId,
    DateTime? planDate,
    String? notes,
    String? status,
    List<PlannerTask>? tasks,
    List<ShoppingItem>? shopping,
    List<int>? reminderDays,
  }) =>
      FestivalPlan(
        id: id,
        title: title ?? this.title,
        festivalId: festivalId ?? this.festivalId,
        planDate: planDate ?? this.planDate,
        notes: notes ?? this.notes,
        status: status ?? this.status,
        tasks: tasks ?? this.tasks,
        shopping: shopping ?? this.shopping,
        reminderDays: reminderDays ?? this.reminderDays,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'festival_id': festivalId,
        'plan_date': planDate?.toIso8601String(),
        'notes': notes,
        'status': status,
        'reminder_days': reminderDays,
        'tasks': tasks.map((t) => t.toMap()).toList(),
        'shopping': shopping.map((s) => s.toMap()).toList(),
      };

  factory FestivalPlan.fromMap(Map<String, dynamic> map) => FestivalPlan(
        id: map['id'] as String,
        title: map['title'] as String,
        festivalId: map['festival_id'] as String?,
        planDate: map['plan_date'] == null
            ? null
            : DateTime.tryParse(map['plan_date'] as String),
        notes: (map['notes'] as String?) ?? '',
        status: (map['status'] as String?) ?? 'active',
        reminderDays: (map['reminder_days'] as List<dynamic>? ?? <dynamic>[])
            .map((e) => (e as num).toInt())
            .toList(),
        tasks: (map['tasks'] as List<dynamic>? ?? <dynamic>[])
            .map((e) => PlannerTask.fromMap(e as Map<String, dynamic>))
            .toList(),
        shopping: (map['shopping'] as List<dynamic>? ?? <dynamic>[])
            .map((e) => ShoppingItem.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

// ------------------------------------------------------------ personal/cal

class PersonalActivity {
  const PersonalActivity({
    required this.id,
    required this.title,
    required this.date,
    this.notes = '',
  });

  final String id;
  final String title;
  final DateTime date;
  final String notes;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory PersonalActivity.fromMap(Map<String, dynamic> map) =>
      PersonalActivity(
        id: map['id'] as String,
        title: map['title'] as String,
        date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
        notes: (map['notes'] as String?) ?? '',
      );
}

class ReminderPreferences {
  const ReminderPreferences({
    this.enabled = true,
    this.sevenDaysBefore = true,
    this.threeDaysBefore = true,
    this.oneDayBefore = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.timezone = 'Asia/Kolkata',
  });

  final bool enabled;
  final bool sevenDaysBefore;
  final bool threeDaysBefore;
  final bool oneDayBefore;
  final int reminderHour;
  final int reminderMinute;
  final String timezone;

  List<int> get leadDays => <int>[
        if (sevenDaysBefore) 7,
        if (threeDaysBefore) 3,
        if (oneDayBefore) 1,
      ];

  ReminderPreferences copyWith({
    bool? enabled,
    bool? sevenDaysBefore,
    bool? threeDaysBefore,
    bool? oneDayBefore,
    int? reminderHour,
    int? reminderMinute,
    String? timezone,
  }) =>
      ReminderPreferences(
        enabled: enabled ?? this.enabled,
        sevenDaysBefore: sevenDaysBefore ?? this.sevenDaysBefore,
        threeDaysBefore: threeDaysBefore ?? this.threeDaysBefore,
        oneDayBefore: oneDayBefore ?? this.oneDayBefore,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        timezone: timezone ?? this.timezone,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'enabled': enabled,
        'seven_days_before': sevenDaysBefore,
        'three_days_before': threeDaysBefore,
        'one_day_before': oneDayBefore,
        'reminder_hour': reminderHour,
        'reminder_minute': reminderMinute,
        'timezone': timezone,
      };

  factory ReminderPreferences.fromMap(Map<String, dynamic> map) =>
      ReminderPreferences(
        enabled: (map['enabled'] as bool?) ?? true,
        sevenDaysBefore: (map['seven_days_before'] as bool?) ?? true,
        threeDaysBefore: (map['three_days_before'] as bool?) ?? true,
        oneDayBefore: (map['one_day_before'] as bool?) ?? true,
        reminderHour: (map['reminder_hour'] as num?)?.toInt() ?? 9,
        reminderMinute: (map['reminder_minute'] as num?)?.toInt() ?? 0,
        timezone: (map['timezone'] as String?) ?? 'Asia/Kolkata',
      );
}

// ------------------------------------------------------------------ profile

/// Simple, fully local personal profile.
///
/// Deliberately account-free: nothing here is synced, no email/password is
/// stored and no network access is needed to read or edit it. The profile is
/// persisted to `SharedPreferences` so it survives app restarts.
class UserProfile {
  const UserProfile({
    this.name = '',
    this.dateOfBirth,
    this.gender = '',
    this.language = 'en',
  });

  /// Empty profile used on first launch (before the user saves their details).
  static const UserProfile empty = UserProfile();

  final String name;
  final DateTime? dateOfBirth;

  /// One of `''` (unset), `male`, `female`, `other`.
  final String gender;

  /// Preferred language code: `en` or `ta`.
  final String language;

  bool get hasName => name.trim().isNotEmpty;

  UserProfile copyWith({
    String? name,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    String? gender,
    String? language,
  }) =>
      UserProfile(
        name: name ?? this.name,
        dateOfBirth:
            clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
        gender: gender ?? this.gender,
        language: language ?? this.language,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'date_of_birth': dateOfBirth?.toIso8601String().split('T').first,
        'gender': gender,
        'language': language,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final String? dob = map['date_of_birth'] as String?;
    return UserProfile(
      name: (map['name'] as String?) ?? '',
      dateOfBirth: dob == null || dob.isEmpty ? null : DateTime.tryParse(dob),
      gender: (map['gender'] as String?) ?? '',
      language: (map['language'] as String?) ?? 'en',
    );
  }
}

