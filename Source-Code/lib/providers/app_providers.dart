import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/app_time.dart';
import '../data/models/models.dart';
import '../data/seed/festival_seed.dart';
import '../l10n/app_strings.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

// ------------------------------------------------------------------ storage

final Provider<LocalStorageService> localStorageProvider =
    Provider<LocalStorageService>(
  (ref) => throw UnimplementedError('Override localStorageProvider in main()'),
);

// ---------------------------------------------------------- app preferences

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._storage) : super(_parse(_storage.themeMode));

  final LocalStorageService _storage;

  static ThemeMode _parse(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await _storage.setThemeMode(mode.name);
  }
}

final StateNotifierProvider<ThemeModeNotifier, ThemeMode> themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(ref.watch(localStorageProvider)),
);

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._storage) : super(Locale(_storage.localeCode));

  final LocalStorageService _storage;

  Future<void> setLanguage(String code) async {
    final String normalized = code == 'ta' ? 'ta' : 'en';
    state = Locale(normalized);
    await _storage.setLocaleCode(normalized);
  }
}

final StateNotifierProvider<LocaleNotifier, Locale> localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(ref.watch(localStorageProvider)),
);

final Provider<AppStrings> stringsProvider = Provider<AppStrings>(
  (ref) => AppStrings(ref.watch(localeProvider)),
);

// ------------------------------------------------------------------ profile

/// Local-only personal profile (name, date of birth, gender, language).
///
/// No account, no network: everything is read from and written straight to
/// [SharedPreferences] via [LocalStorageService], so the saved details survive
/// closing and reopening the app and editing works fully offline.
class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier(this._storage) : super(_storage.getProfile());

  final LocalStorageService _storage;

  /// Validates and persists [next]; returns `false` when the name is empty.
  Future<bool> save(UserProfile next) async {
    final String name = next.name.trim();
    if (name.isEmpty) return false;
    final UserProfile profile = next.copyWith(name: name);
    state = profile;
    await _storage.saveProfile(profile);
    return true;
  }
}

final StateNotifierProvider<ProfileNotifier, UserProfile> profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile>(
  (ref) => ProfileNotifier(ref.watch(localStorageProvider)),
);

// ---------------------------------------------------------------- festivals

final Provider<List<FestivalCategory>> categoriesProvider =
    Provider<List<FestivalCategory>>((ref) => kFestivalCategories);

final Provider<List<Festival>> festivalsProvider =
    Provider<List<Festival>>((ref) => kAllFestivals);

Festival? findFestivalById(List<Festival> list, String id) {
  for (final Festival f in list) {
    if (f.id == id || f.slug == id) return f;
  }
  return null;
}

final ProviderFamily<Festival?, String> festivalByIdProvider =
    Provider.family<Festival?, String>((ref, id) {
  final List<Festival> all = ref.watch(festivalsProvider);
  return findFestivalById(all, id);
});

enum FestivalSortMode { upcoming, popular, alphabetical }

class DiscoveryFilter {
  const DiscoveryFilter({
    this.query = '',
    this.categoryId,
    this.month,
    this.region = 'All',
    this.sortMode = FestivalSortMode.upcoming,
    this.visibleCount = 10,
  });

  final String query;
  final String? categoryId;
  final int? month;
  final String region;
  final FestivalSortMode sortMode;
  final int visibleCount;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      categoryId != null ||
      month != null ||
      region != 'All';

  DiscoveryFilter copyWith({
    String? query,
    String? categoryId,
    bool clearCategory = false,
    int? month,
    bool clearMonth = false,
    String? region,
    FestivalSortMode? sortMode,
    int? visibleCount,
  }) =>
      DiscoveryFilter(
        query: query ?? this.query,
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        month: clearMonth ? null : (month ?? this.month),
        region: region ?? this.region,
        sortMode: sortMode ?? this.sortMode,
        visibleCount: visibleCount ?? this.visibleCount,
      );
}

final StateProvider<DiscoveryFilter> discoveryFilterProvider =
    StateProvider<DiscoveryFilter>((ref) => const DiscoveryFilter());

final Provider<List<Festival>> filteredFestivalsProvider =
    Provider<List<Festival>>((ref) {
  final List<Festival> all = ref.watch(festivalsProvider);
  final DiscoveryFilter filter = ref.watch(discoveryFilterProvider);
  final String q = filter.query.trim().toLowerCase();

  List<Festival> result = all.where((f) {
    if (filter.categoryId != null && f.categoryId != filter.categoryId) {
      return false;
    }
    if (filter.month != null && f.approxMonth != filter.month) {
      return false;
    }
    if (filter.region != 'All' &&
        !f.region.toLowerCase().contains(filter.region.toLowerCase())) {
      return false;
    }
    if (q.isNotEmpty) {
      final bool hit = f.nameEn.toLowerCase().contains(q) ||
          f.nameTa.toLowerCase().contains(q) ||
          f.shortDescription.toLowerCase().contains(q) ||
          f.foods.toLowerCase().contains(q) ||
          f.region.toLowerCase().contains(q);
      if (!hit) return false;
    }
    return true;
  }).toList();

  switch (filter.sortMode) {
    case FestivalSortMode.upcoming:
      result = upcomingFestivalsFrom(AppTime.now(), source: result);
      break;
    case FestivalSortMode.popular:
      result.sort((a, b) => b.popularity.compareTo(a.popularity));
      break;
    case FestivalSortMode.alphabetical:
      result.sort((a, b) => a.nameEn.compareTo(b.nameEn));
      break;
  }

  return result;
});

// ---------------------------------------------------------------- favorites

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier(this._storage) : super(_storage.getFavorites());

  final LocalStorageService _storage;

  Future<void> toggle(String festivalId) async {
    final Set<String> next = Set<String>.from(state);
    if (next.contains(festivalId)) {
      next.remove(festivalId);
    } else {
      next.add(festivalId);
    }
    state = next;
    await _storage.setFavorites(next);
  }

  bool isFavorite(String festivalId) => state.contains(festivalId);
}

final StateNotifierProvider<FavoritesNotifier, Set<String>> favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) => FavoritesNotifier(ref.watch(localStorageProvider)),
);

// ------------------------------------------------------------------ planner

class PlannerNotifier extends StateNotifier<List<FestivalPlan>> {
  PlannerNotifier(this._storage) : super(_storage.getPlans());

  final LocalStorageService _storage;

  String _id(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  Future<FestivalPlan> createPlan({
    required String title,
    Festival? festival,
    bool useDefaultChecklist = true,
    String notes = '',
  }) async {
    final String planId = _id('plan');
    final List<String> template = useDefaultChecklist
        ? (festival != null
            ? (kDefaultChecklists[festival.id] ?? kGenericChecklist)
            : kGenericChecklist)
        : <String>[];
    final List<String> shoppingTemplate = (useDefaultChecklist && festival != null)
        ? (kDefaultShoppingItems[festival.id] ?? const <String>[])
        : const <String>[];

    final FestivalPlan plan = FestivalPlan(
      id: planId,
      title: title.trim(),
      festivalId: festival?.id,
      planDate:
          festival != null ? nextOccurrenceOf(festival, AppTime.now()) : null,
      notes: notes.trim(),
      tasks: List<PlannerTask>.generate(
        template.length,
        (i) => PlannerTask(
          id: '${planId}_task_$i',
          planId: planId,
          title: template[i],
          sortOrder: i,
        ),
      ),
      shopping: List<ShoppingItem>.generate(
        shoppingTemplate.length,
        (i) => ShoppingItem(
          id: '${planId}_shop_$i',
          planId: planId,
          title: shoppingTemplate[i],
        ),
      ),
    );
    state = <FestivalPlan>[plan, ...state];
    await _storage.savePlans(state);
    return plan;
  }

  Future<void> deletePlan(String planId) async {
    state = state.where((p) => p.id != planId).toList();
    await _storage.savePlans(state);
  }

  Future<void> addTask(String planId, String title) async {
    final String trimmed = title.trim();
    if (trimmed.isEmpty) return;
    await _updatePlan(planId, (plan) {
      final PlannerTask task = PlannerTask(
        id: _id('task'),
        planId: planId,
        title: trimmed,
        sortOrder: plan.tasks.length,
      );
      return plan.copyWith(tasks: <PlannerTask>[...plan.tasks, task]);
    });
  }

  Future<void> editTask(String planId, String taskId, String newTitle) async {
    final String trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        tasks: plan.tasks
            .map((t) => t.id == taskId ? t.copyWith(title: trimmed) : t)
            .toList(),
      );
    });
  }

  Future<void> toggleTask(String planId, String taskId) async {
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        tasks: plan.tasks
            .map((t) => t.id == taskId ? t.copyWith(isDone: !t.isDone) : t)
            .toList(),
      );
    });
  }

  Future<void> deleteTask(String planId, String taskId) async {
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        tasks: plan.tasks.where((t) => t.id != taskId).toList(),
      );
    });
  }

  Future<void> addShoppingItem(String planId, String title) async {
    final String trimmed = title.trim();
    if (trimmed.isEmpty) return;
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        shopping: <ShoppingItem>[
          ...plan.shopping,
          ShoppingItem(id: _id('shop'), planId: planId, title: trimmed),
        ],
      );
    });
  }

  Future<void> toggleShoppingItem(String planId, String itemId) async {
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        shopping: plan.shopping
            .map((s) => s.id == itemId ? s.copyWith(isDone: !s.isDone) : s)
            .toList(),
      );
    });
  }

  Future<void> deleteShoppingItem(String planId, String itemId) async {
    await _updatePlan(planId, (plan) {
      return plan.copyWith(
        shopping: plan.shopping.where((s) => s.id != itemId).toList(),
      );
    });
  }

  Future<void> _updatePlan(
    String planId,
    FestivalPlan Function(FestivalPlan) updater,
  ) async {
    state = state.map((p) => p.id == planId ? updater(p) : p).toList();
    await _storage.savePlans(state);
  }
}

final StateNotifierProvider<PlannerNotifier, List<FestivalPlan>>
    plannerProvider =
    StateNotifierProvider<PlannerNotifier, List<FestivalPlan>>(
  (ref) => PlannerNotifier(ref.watch(localStorageProvider)),
);

// ------------------------------------------------------ calendar activities

class ActivitiesNotifier extends StateNotifier<List<PersonalActivity>> {
  ActivitiesNotifier(this._storage) : super(_storage.getActivities());

  final LocalStorageService _storage;

  Future<void> add(String title, DateTime date, {String notes = ''}) async {
    final PersonalActivity item = PersonalActivity(
      id: 'act_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      date: DateTime(date.year, date.month, date.day),
      notes: notes.trim(),
    );
    state = <PersonalActivity>[item, ...state];
    await _storage.saveActivities(state);
  }

  Future<void> remove(String id) async {
    state = state.where((a) => a.id != id).toList();
    await _storage.saveActivities(state);
  }
}

final StateNotifierProvider<ActivitiesNotifier, List<PersonalActivity>>
    activitiesProvider =
    StateNotifierProvider<ActivitiesNotifier, List<PersonalActivity>>(
  (ref) => ActivitiesNotifier(ref.watch(localStorageProvider)),
);

// ---------------------------------------------------------------- reminders

class ReminderNotifier extends StateNotifier<ReminderPreferences> {
  ReminderNotifier(this._storage) : super(_storage.getReminderPreferences());

  final LocalStorageService _storage;

  Future<void> update(ReminderPreferences next) async {
    state = next;
    await _storage.saveReminderPreferences(next);
    if (!next.enabled) {
      await NotificationService.instance.cancelAll();
      await _storage.saveScheduledReminderKeys(<String>{});
    }
  }

  Future<int> scheduleForFestival(
    Festival festival, {
    List<int>? customLeadDays,
    String lang = 'en',
  }) async {
    if (!state.enabled) return 0;
    final bool granted = await NotificationService.instance.requestPermission();
    if (!granted) return -1;

    final List<int> leads = customLeadDays ?? state.leadDays;
    final int count = await NotificationService.instance
        .scheduleFestivalReminders(
      festival: festival,
      leadDaysList: leads,
      hour: state.reminderHour,
      minute: state.reminderMinute,
      lang: lang,
    );
    final Set<String> keys = Set<String>.from(_storage.getScheduledReminderKeys())
      ..add(festival.id);
    await _storage.saveScheduledReminderKeys(keys);
    return count;
  }

  Future<void> cancelForFestival(String festivalId) async {
    await NotificationService.instance.cancelFestivalReminders(festivalId);
    final Set<String> keys = Set<String>.from(_storage.getScheduledReminderKeys())
      ..remove(festivalId);
    await _storage.saveScheduledReminderKeys(keys);
  }

  Set<String> get scheduledFestivalIds => _storage.getScheduledReminderKeys();
}

final StateNotifierProvider<ReminderNotifier, ReminderPreferences>
    reminderPrefsProvider =
    StateNotifierProvider<ReminderNotifier, ReminderPreferences>(
  (ref) => ReminderNotifier(ref.watch(localStorageProvider)),
);

