import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/app_time.dart';
import '../../data/models/models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final List<FestivalPlan> plans = ref.watch(plannerProvider);
    final ThemeData theme = Theme.of(context);

    final int totalAll =
        plans.fold<int>(0, (sum, p) => sum + p.totalTasks);
    final int doneAll =
        plans.fold<int>(0, (sum, p) => sum + p.completedTasks);
    final int pendingAll = totalAll - doneAll;
    final int pct = totalAll == 0 ? 0 : ((doneAll / totalAll) * 100).round();

    return Scaffold(
      appBar: AppBar(title: Text(s.plannerTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreatePlanSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.createPlan),
      ),
      body: plans.isEmpty
          ? EmptyStateView(
              icon: Icons.checklist_rounded,
              title: s.noPlans,
              message: s.noPlansBody,
              actionLabel: s.createPlan,
              onAction: () => _openCreatePlanSheet(context, ref),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: <Widget>[
                // Summary Stats
                FestivoCard(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        s.progress,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          _StatTile(label: s.totalTasks, value: '$totalAll'),
                          _StatTile(label: s.completedTasks, value: '$doneAll'),
                          _StatTile(label: s.pendingTasks, value: '$pendingAll'),
                          _StatTile(label: s.completion, value: '$pct%'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: totalAll == 0 ? 0 : doneAll / totalAll,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ...plans.map((plan) {
                  final Festival? fest = plan.festivalId == null
                      ? null
                      : ref.watch(festivalByIdProvider(plan.festivalId!));
                  final int planPct = (plan.completion * 100).round();
                  return FestivoCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    onTap: () => context.push('/plan/${plan.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              fest?.emoji ?? '📝',
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    plan.title,
                                    style: theme.textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${plan.completedTasks}/${plan.totalTasks} ${s.completedTasks.toLowerCase()} • ${plan.shopping.length} ${s.shoppingList.toLowerCase()}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$planPct%',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: plan.completion,
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }

  void _openCreatePlanSheet(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    final String lang = ref.read(localeProvider).languageCode;
    final List<Festival> all = ref.read(festivalsProvider);
    final int currentYear = AppTime.now().year;
    final TextEditingController titleController = TextEditingController();
    final TextEditingController notesController = TextEditingController();

    Festival? selectedFestival = all.first;
    bool useDefaultChecklist = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(s.createPlan,
                          style: Theme.of(ctx).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<Festival?>(
                        initialValue: selectedFestival,
                        decoration: InputDecoration(labelText: s.selectFestival),
                        items: <DropdownMenuItem<Festival?>>[
                          DropdownMenuItem<Festival?>(
                            value: null,
                            child: Text(s.customChecklist),
                          ),
                          ...all.map(
                            (f) => DropdownMenuItem<Festival?>(
                              value: f,
                              child: Text('${f.emoji}  ${f.name(lang)}'),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setSheetState(() {
                            selectedFestival = v;
                            if (v != null &&
                                titleController.text.trim().isEmpty) {
                              titleController.text = '${v.nameEn} $currentYear';
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: s.planTitle,
                          hintText: s.planTitleHintForYear(currentYear),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.defaultChecklist),
                        subtitle: const Text(
                          'Pre-fill traditional tasks & shopping list',
                        ),
                        value: useDefaultChecklist,
                        onChanged: (v) =>
                            setSheetState(() => useDefaultChecklist = v),
                      ),
                      const SizedBox(height: 14),
                      FestivoButton(
                        label: s.createPlan,
                        onPressed: () async {
                          final String title = titleController.text.trim().isEmpty
                              ? (selectedFestival != null
                                  ? '${selectedFestival!.nameEn} $currentYear'
                                  : 'My Celebration Plan')
                              : titleController.text.trim();
                          final FestivalPlan plan = await ref
                              .read(plannerProvider.notifier)
                              .createPlan(
                                title: title,
                                festival: selectedFestival,
                                useDefaultChecklist: useDefaultChecklist,
                                notes: notesController.text,
                              );
                          if (!sheetCtx.mounted) return;
                          Navigator.pop(sheetCtx);
                          if (!context.mounted) return;
                          context.push('/plan/${plan.id}');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
