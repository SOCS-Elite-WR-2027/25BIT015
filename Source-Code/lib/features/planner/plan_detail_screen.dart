import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class PlanDetailScreen extends ConsumerStatefulWidget {
  const PlanDetailScreen({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _shopController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    _shopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final List<FestivalPlan> plans = ref.watch(plannerProvider);
    final FestivalPlan? plan =
        plans.where((p) => p.id == widget.planId).firstOrNull;
    final ThemeData theme = Theme.of(context);

    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateView(
          icon: Icons.assignment_late_outlined,
          title: s.noPlans,
          message: 'This plan may have been deleted.',
          actionLabel: s.back,
          onAction: () => context.pop(),
        ),
      );
    }

    final int pct = (plan.completion * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(plan.title),
        actions: <Widget>[
          IconButton(
            onPressed: () async {
              final bool? confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(s.delete),
                  content: Text(s.deletePlanConfirm),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(s.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(s.delete),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(plannerProvider.notifier).deletePlan(plan.id);
                if (context.mounted) context.pop();
              }
            },
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: s.delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: <Widget>[
          FestivoCard(
            color: theme.colorScheme.primary.withValues(alpha: 0.06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${plan.completedTasks} of ${plan.totalTasks} tasks completed',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: plan.completion,
                    minHeight: 8,
                  ),
                ),
                if (plan.notes.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(plan.notes, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Tasks Section
          Text(
            s.customChecklist,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _taskController,
                  decoration: InputDecoration(hintText: s.taskHint),
                  onSubmitted: (_) => _addTask(plan.id),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _addTask(plan.id),
                icon: const Icon(Icons.add_rounded),
                tooltip: s.addTask,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (plan.tasks.isEmpty)
            FestivoCard(
              child: Text(s.noTasks, style: theme.textTheme.bodySmall),
            )
          else
            ...plan.tasks.map((task) {
              return FestivoCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: task.isDone,
                  onChanged: (_) => ref
                      .read(plannerProvider.notifier)
                      .toggleTask(plan.id, task.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    task.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration:
                          task.isDone ? TextDecoration.lineThrough : null,
                      color: task.isDone
                          ? theme.textTheme.bodySmall?.color
                          : null,
                    ),
                  ),
                  secondary: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => _editTaskDialog(plan.id, task),
                        tooltip: s.edit,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => ref
                            .read(plannerProvider.notifier)
                            .deleteTask(plan.id, task.id),
                        tooltip: s.delete,
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 20),

          // Shopping List Section
          Text(
            s.shoppingList,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _shopController,
                  decoration: InputDecoration(hintText: s.addShoppingItem),
                  onSubmitted: (_) => _addShopping(plan.id),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => _addShopping(plan.id),
                icon: const Icon(Icons.add_shopping_cart_rounded),
                tooltip: s.addShoppingItem,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (plan.shopping.isEmpty)
            FestivoCard(
              child: Text(
                'No shopping items yet. Add rice, jaggery, flowers or sweets above.',
                style: theme.textTheme.bodySmall,
              ),
            )
          else
            ...plan.shopping.map((item) {
              return FestivoCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: item.isDone,
                  onChanged: (_) => ref
                      .read(plannerProvider.notifier)
                      .toggleShoppingItem(plan.id, item.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    item.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration:
                          item.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  secondary: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => ref
                        .read(plannerProvider.notifier)
                        .deleteShoppingItem(plan.id, item.id),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _addTask(String planId) async {
    final String text = _taskController.text.trim();
    if (text.isEmpty) return;
    _taskController.clear();
    await ref.read(plannerProvider.notifier).addTask(planId, text);
  }

  Future<void> _addShopping(String planId) async {
    final String text = _shopController.text.trim();
    if (text.isEmpty) return;
    _shopController.clear();
    await ref.read(plannerProvider.notifier).addShoppingItem(planId, text);
  }

  Future<void> _editTaskDialog(String planId, PlannerTask task) async {
    final s = ref.read(stringsProvider);
    final TextEditingController editCtrl =
        TextEditingController(text: task.title);
    final String? updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.edit),
        content: TextField(
          controller: editCtrl,
          autofocus: true,
          decoration: InputDecoration(hintText: s.taskHint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, editCtrl.text.trim()),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (updated != null && updated.isNotEmpty) {
      await ref.read(plannerProvider.notifier).editTask(planId, task.id, updated);
    }
  }
}
