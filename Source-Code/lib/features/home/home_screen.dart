import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_time.dart';
import '../../data/models/models.dart';
import '../../data/seed/festival_seed.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppStringsLike s) {
    final int hour = AppTime.now().hour;
    if (hour < 12) return s.morning;
    if (hour < 17) return s.afternoon;
    return s.evening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final List<Festival> all = ref.watch(festivalsProvider);
    final List<FestivalCategory> categories = ref.watch(categoriesProvider);
    final Set<String> favorites = ref.watch(favoritesProvider);
    final ThemeData theme = Theme.of(context);

    // One clock for the whole screen: Asia/Kolkata (see [AppTime]).
    final DateTime now = AppTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final List<Festival> upcoming = upcomingFestivalsFrom(now, source: all);
    final Festival featured = upcoming.firstWhere(
      (f) => f.isFeatured,
      orElse: () => all.first,
    );
    final DateTime featuredDate = nextOccurrenceOf(featured, now);
    // Never negative: a festival happening today reports 0 days away.
    final int daysAway = daysBetween(today, featuredDate);

    final List<Festival> popular = List<Festival>.from(all)
      ..sort((a, b) => b.popularity.compareTo(a.popularity));

    final String fact = kCulturalFacts[now.day % kCulturalFacts.length];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Top Branding Bar
                    Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Text('🪔', style: TextStyle(fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Festivo',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _greeting(AppStringsLike(
                                    s.greetingMorning,
                                    s.greetingAfternoon,
                                    s.greetingEvening)),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => context.go('/explore'),
                          icon: const Icon(Icons.search_rounded),
                          tooltip: s.searchFestivals,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Search festivals shortcut
                    FestivoCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      onTap: () => context.go('/explore'),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.search_rounded,
                              color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.searchHint,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withValues(alpha: 0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded,
                              size: 18, color: theme.colorScheme.primary),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Featured Festival Banner
                    GestureDetector(
                      onTap: () => context.push('/festival/${featured.id}'),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              featured.gradientStart,
                              featured.gradientEnd,
                            ],
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: featured.gradientStart.withValues(alpha: 0.25),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: <Widget>[
                            Positioned(
                              right: -8,
                              bottom: -14,
                              child: Text(
                                featured.emoji,
                                style: const TextStyle(fontSize: 92),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 76),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.28),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      daysAway == 0
                                          ? '${s.featuredFestival} • ${s.today}'
                                          : '${s.featuredFestival} • $daysAway ${s.daysAway}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    featured.name(lang),
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lang == 'ta'
                                        ? featured.nameEn
                                        : featured.nameTa,
                                    style: TextStyle(
                                      color: AppColors.secondaryLight,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    featured.shortDescription,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.92),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    featured.dateLabelForYear(
                                        featuredDate.year),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Quick Actions
                    Text(
                      s.quickActions,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.search_rounded,
                            label: s.searchFestivals,
                            onTap: () => context.go('/explore'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.checklist_rounded,
                            label: s.myPlans,
                            onTap: () => context.go('/planner'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionChip(
                            icon: Icons.calendar_month_rounded,
                            label: s.navCalendar,
                            onTap: () => context.go('/calendar'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Categories
                    SectionHeader(
                      title: s.categories,
                      actionLabel: s.seeAll,
                      onAction: () => context.go('/explore'),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 88,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final FestivalCategory cat = categories[index];
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              ref.read(discoveryFilterProvider.notifier).state =
                                  DiscoveryFilter(categoryId: cat.id);
                              context.go('/explore?category=${cat.id}');
                            },
                            child: Container(
                              width: 96,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.cardTheme.color,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: theme.colorScheme.outline),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(cat.icon,
                                      color: theme.colorScheme.primary,
                                      size: 26),
                                  const SizedBox(height: 6),
                                  Text(
                                    cat.localised(lang),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.textTheme.bodyMedium?.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Upcoming Festivals
                    SectionHeader(
                      title: s.upcomingFestivals,
                      actionLabel: s.seeAll,
                      onAction: () => context.go('/calendar'),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 186,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: upcoming.take(6).length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final Festival f = upcoming[index];
                          return SizedBox(
                            width: 210,
                            child: FestivalCard(
                              festival: f,
                              lang: lang,
                              compact: true,
                              isFavorite: favorites.contains(f.id),
                              onTap: () => context.push('/festival/${f.id}'),
                              onToggleFavorite: () => ref
                                  .read(favoritesProvider.notifier)
                                  .toggle(f.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Cultural Fact Highlight
                    FestivoCard(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondary.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.lightbulb_outline_rounded,
                                color: theme.colorScheme.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  s.culturalFacts,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(fact, style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Popular Festivals
                    SectionHeader(
                      title: s.popularFestivals,
                      actionLabel: s.seeAll,
                      onAction: () => context.go('/explore'),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              sliver: SliverList.separated(
                itemCount: popular.take(5).length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final Festival f = popular[index];
                  return FestivalCard(
                    festival: f,
                    lang: lang,
                    isFavorite: favorites.contains(f.id),
                    onTap: () => context.push('/festival/${f.id}'),
                    onToggleFavorite: () =>
                        ref.read(favoritesProvider.notifier).toggle(f.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppStringsLike {
  const AppStringsLike(this.morning, this.afternoon, this.evening);
  final String morning;
  final String afternoon;
  final String evening;
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FestivoCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Icon(icon, color: theme.colorScheme.primary, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
