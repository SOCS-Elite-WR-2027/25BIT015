import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../data/seed/festival_seed.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialCategory != null && mounted) {
        ref.read(discoveryFilterProvider.notifier).state =
            ref.read(discoveryFilterProvider).copyWith(
                  categoryId: widget.initialCategory,
                );
      }
      _searchController.text = ref.read(discoveryFilterProvider).query;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final List<FestivalCategory> categories = ref.watch(categoriesProvider);
    final DiscoveryFilter filter = ref.watch(discoveryFilterProvider);
    final List<Festival> filtered = ref.watch(filteredFestivalsProvider);
    final Set<String> favorites = ref.watch(favoritesProvider);
    final ThemeData theme = Theme.of(context);

    final List<Festival> visible = filtered.take(filter.visibleCount).toList();
    final bool hasMore = filtered.length > visible.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.exploreTitle),
        actions: <Widget>[
          PopupMenuButton<FestivalSortMode>(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort',
            onSelected: (mode) {
              ref.read(discoveryFilterProvider.notifier).state =
                  filter.copyWith(sortMode: mode);
            },
            itemBuilder: (context) => <PopupMenuEntry<FestivalSortMode>>[
              CheckedPopupMenuItem<FestivalSortMode>(
                value: FestivalSortMode.upcoming,
                checked: filter.sortMode == FestivalSortMode.upcoming,
                child: Text(s.upcoming),
              ),
              CheckedPopupMenuItem<FestivalSortMode>(
                value: FestivalSortMode.popular,
                checked: filter.sortMode == FestivalSortMode.popular,
                child: Text(s.popularFestivals),
              ),
              CheckedPopupMenuItem<FestivalSortMode>(
                value: FestivalSortMode.alphabetical,
                checked: filter.sortMode == FestivalSortMode.alphabetical,
                child: const Text('A–Z'),
              ),
            ],
          ),
          IconButton(
            onPressed: () => _openFilterSheet(context, filter),
            icon: Icon(
              filter.hasActiveFilters
                  ? Icons.filter_alt_rounded
                  : Icons.filter_alt_outlined,
              color: filter.hasActiveFilters ? theme.colorScheme.primary : null,
            ),
            tooltip: s.filterBy,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: FestivoSearchBar(
              controller: _searchController,
              hint: s.searchHint,
              onChanged: (value) {
                ref.read(discoveryFilterProvider.notifier).state =
                    filter.copyWith(query: value, visibleCount: 10);
                setState(() {});
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s.all),
                    selected: filter.categoryId == null,
                    onSelected: (_) {
                      ref.read(discoveryFilterProvider.notifier).state =
                          filter.copyWith(clearCategory: true, visibleCount: 10);
                    },
                  ),
                ),
                ...categories.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.localised(lang)),
                      selected: filter.categoryId == c.id,
                      onSelected: (_) {
                        ref.read(discoveryFilterProvider.notifier).state =
                            filter.copyWith(categoryId: c.id, visibleCount: 10);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: <Widget>[
                Text(
                  filtered.length == 1 && lang == 'en'
                      ? '1 festival'
                      : '${filtered.length} ${s.festivalsFound}',
                  style: theme.textTheme.labelMedium,
                ),
                const Spacer(),
                if (filter.month != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InputChip(
                      label: Text(kMonthNames[filter.month! - 1]),
                      onDeleted: () {
                        ref.read(discoveryFilterProvider.notifier).state =
                            filter.copyWith(clearMonth: true);
                      },
                    ),
                  ),
                if (filter.hasActiveFilters)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      ref.read(discoveryFilterProvider.notifier).state =
                          const DiscoveryFilter();
                      setState(() {});
                    },
                    child: Text(s.clearFilters),
                  ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: s.noResults,
                    message: s.noResultsBody,
                    actionLabel: s.clearFilters,
                    onAction: () {
                      _searchController.clear();
                      ref.read(discoveryFilterProvider.notifier).state =
                          const DiscoveryFilter();
                      setState(() {});
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: visible.length + (hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == visible.length) {
                        return OutlinedButton(
                          onPressed: () {
                            ref.read(discoveryFilterProvider.notifier).state =
                                filter.copyWith(
                                    visibleCount: filter.visibleCount + 10);
                          },
                          child: const Text('Load more festivals'),
                        );
                      }
                      final Festival f = visible[index];
                      return FestivalCard(
                        festival: f,
                        lang: lang,
                        isFavorite: favorites.contains(f.id),
                        onTap: () => context.push('/festival/${f.id}'),
                        onToggleFavorite: () => ref
                            .read(favoritesProvider.notifier)
                            .toggle(f.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet(BuildContext context, DiscoveryFilter current) {
    final s = ref.read(stringsProvider);
    int? selectedMonth = current.month;
    String selectedRegion = current.region;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(s.filterBy,
                        style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Text(s.month, style: Theme.of(ctx).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int?>(
                      initialValue: selectedMonth,
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: <DropdownMenuItem<int?>>[
                        DropdownMenuItem<int?>(value: null, child: Text(s.all)),
                        ...List<DropdownMenuItem<int?>>.generate(
                          12,
                          (i) => DropdownMenuItem<int?>(
                            value: i + 1,
                            child: Text(kMonthNames[i]),
                          ),
                        ),
                      ],
                      onChanged: (v) => setSheetState(() => selectedMonth = v),
                    ),
                    const SizedBox(height: 16),
                    Text(s.region, style: Theme.of(ctx).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kFestivalRegions.map((region) {
                        return ChoiceChip(
                          label: Text(region),
                          selected: selectedRegion == region,
                          onSelected: (_) =>
                              setSheetState(() => selectedRegion = region),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    FestivoButton(
                      label: s.done,
                      onPressed: () {
                        ref.read(discoveryFilterProvider.notifier).state =
                            current.copyWith(
                          month: selectedMonth,
                          clearMonth: selectedMonth == null,
                          region: selectedRegion,
                          visibleCount: 10,
                        );
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
