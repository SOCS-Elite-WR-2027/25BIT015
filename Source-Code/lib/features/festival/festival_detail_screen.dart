import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_time.dart';
import '../../data/models/models.dart';
import '../../data/seed/festival_seed.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class FestivalDetailScreen extends ConsumerWidget {
  const FestivalDetailScreen({super.key, required this.festivalId});

  final String festivalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final Festival? festival = ref.watch(festivalByIdProvider(festivalId));
    final List<Festival> all = ref.watch(festivalsProvider);
    final Set<String> favorites = ref.watch(favoritesProvider);
    final ThemeData theme = Theme.of(context);

    if (festival == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateView(
          icon: Icons.event_busy_rounded,
          title: s.noResults,
          message: 'This festival entry could not be found.',
          actionLabel: s.back,
          onAction: () => context.pop(),
        ),
      );
    }

    final bool isFav = favorites.contains(festival.id);

    // Year-accurate date strings: always the festival's *next* occurrence.
    final DateTime occurrence = nextOccurrenceOf(festival, AppTime.now());
    final String dateLabel = festival.dateLabelForYear(occurrence.year);
    final String dateNote = festival.dateNoteForYear(occurrence.year);

    final List<Festival> related = festival.relatedIds
        .map((id) => findFestivalById(all, id))
        .whereType<Festival>()
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 248,
            pinned: true,
            backgroundColor: festival.gradientStart,
            foregroundColor: Colors.white,
            actions: <Widget>[
              IconButton(
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(festival.id),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFFFD670) : Colors.white,
                ),
                tooltip: isFav ? s.removeFromFavorites : s.addToFavorites,
              ),
              IconButton(
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(
                          text:
                              '${festival.nameEn} (${festival.nameTa}) — $dateLabel\n\n'
                          '${festival.shortDescription}\n\n'
                          'Shared via Festivo: Explore Tamil Culture. Celebrate Every Tradition.',
                    ),
                  );
                },
                icon: const Icon(Icons.share_rounded),
                tooltip: s.share,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      festival.gradientStart,
                      festival.gradientEnd,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      dateLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    festival.name(lang),
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    lang == 'ta'
                                        ? festival.nameEn
                                        : festival.nameTa,
                                    style: const TextStyle(
                                      color: AppColors.secondaryLight,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              festival.emoji,
                              style: const TextStyle(fontSize: 70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // Action Buttons Row
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FestivoButton(
                        label: s.addToPlanner,
                        icon: Icons.playlist_add_check_rounded,
                        onPressed: () async {
                          final FestivalPlan plan = await ref
                              .read(plannerProvider.notifier)
                              .createPlan(
                                title: '${festival.nameEn} ${occurrence.year}',
                                festival: festival,
                              );
                          if (!context.mounted) return;
                          context.push('/plan/${plan.id}');
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FestivoButton(
                        label: s.setReminder,
                        outlined: true,
                        icon: Icons.notifications_active_outlined,
                        onPressed: () => _scheduleReminder(context, ref, festival, lang),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Date note warning
                FestivoCard(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.event_note_rounded,
                          color: theme.colorScheme.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${s.festivalDate}: $dateLabel • ${festival.region}',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateNote,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const KolamDivider(),

                _EncyclopediaSection(
                  icon: Icons.menu_book_rounded,
                  title: s.introduction,
                  body: festival.introduction,
                ),
                _EncyclopediaSection(
                  icon: Icons.auto_awesome_rounded,
                  title: s.significance,
                  body: festival.significance,
                ),
                _EncyclopediaSection(
                  icon: Icons.history_edu_rounded,
                  title: s.history,
                  body: festival.historicalBackground,
                ),

                // Special 4-day breakdown for Pongal
                if (festival.id == 'pong') ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    'The Four Days of Pongal',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...kPongalDays.map(
                    (day) => FestivoCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            child: Text('${day.dayNumber}'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${day.titleEn} • ${day.titleTa}',
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(day.summary,
                                    style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ...kPongalHighlights.map(
                    (item) => _EncyclopediaSection(
                      icon: Icons.spa_outlined,
                      title: item['title'] ?? '',
                      body: item['body'] ?? '',
                    ),
                  ),
                ],

                _EncyclopediaSection(
                  icon: Icons.diversity_3_rounded,
                  title: s.customs,
                  body: festival.customs,
                ),
                _EncyclopediaSection(
                  icon: Icons.local_fire_department_outlined,
                  title: s.rituals,
                  body: festival.rituals,
                ),
                _EncyclopediaSection(
                  icon: Icons.restaurant_rounded,
                  title: s.foods,
                  body: festival.foods,
                ),
                _EncyclopediaSection(
                  icon: Icons.map_outlined,
                  title: s.regionalVariations,
                  body: festival.regionalVariations,
                ),
                _EncyclopediaSection(
                  icon: Icons.flag_outlined,
                  title: s.celebrationGuide,
                  body: festival.celebrationGuide,
                ),

                if (festival.facts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    s.interestingFacts,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  FestivoCard(
                    child: Column(
                      children: festival.facts.map((fact) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(Icons.star_rounded,
                                  size: 18, color: theme.colorScheme.secondary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(fact,
                                    style: theme.textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                if (related.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 22),
                  Text(
                    s.relatedFestivals,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 184,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final Festival rel = related[index];
                        return SizedBox(
                          width: 204,
                          child: FestivalCard(
                            festival: rel,
                            lang: lang,
                            compact: true,
                            isFavorite: favorites.contains(rel.id),
                            onTap: () => context.push('/festival/${rel.id}'),
                            onToggleFavorite: () => ref
                                .read(favoritesProvider.notifier)
                                .toggle(rel.id),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _scheduleReminder(
    BuildContext context,
    WidgetRef ref,
    Festival festival,
    String lang,
  ) async {
    final int count = await ref
        .read(reminderPrefsProvider.notifier)
        .scheduleForFestival(festival, lang: lang);
    if (!context.mounted) return;

    final String msg = count == -1
        ? 'Notification permission denied. Enable it in Android Settings.'
        : (count == 0
            ? 'No future reminder dates available (festival date passed or reminders disabled).'
            : 'Scheduled $count reminder(s) for ${festival.name(lang)} (Asia/Kolkata).');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _EncyclopediaSection extends StatelessWidget {
  const _EncyclopediaSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FestivoCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
