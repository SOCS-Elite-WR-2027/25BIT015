import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final Set<String> favIds = ref.watch(favoritesProvider);
    final List<Festival> favs = ref
        .watch(festivalsProvider)
        .where((f) => favIds.contains(f.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.favorites)),
      body: favs.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: s.noFavorites,
              message: s.noFavoritesBody,
              actionLabel: s.exploreTitle,
              onAction: () => context.go('/explore'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final Festival f = favs[index];
                return FestivalCard(
                  festival: f,
                  lang: lang,
                  isFavorite: true,
                  onTap: () => context.push('/festival/${f.id}'),
                  onToggleFavorite: () =>
                      ref.read(favoritesProvider.notifier).toggle(f.id),
                );
              },
            ),
    );
  }
}
