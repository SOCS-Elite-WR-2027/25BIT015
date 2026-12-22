import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/app_time.dart';
import '../../data/models/models.dart';
import '../../data/seed/festival_seed.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  /// Calendar opens on "today" in Asia/Kolkata — the same clock every
  /// countdown in the app uses — so the highlighted day, the header and the
  /// festival list can never disagree about the current date/year.
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  bool _weekView = false;

  @override
  void initState() {
    super.initState();
    _syncToToday();
  }

  void _syncToToday() {
    final DateTime now = AppTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Adds [delta] months to a month anchor, normalising December ↔ January.
  DateTime _shiftMonthAnchor(DateTime month, int delta) {
    final int total = month.year * 12 + (month.month - 1) + delta;
    return DateTime(total ~/ 12, total % 12 + 1);
  }

  /// Keeps the selected date inside the newly displayed month (clamping the
  /// day for shorter months) so the highlighted cell always matches the
  /// header and the grid the user is looking at.
  DateTime _dateInMonth(DateTime month, int day) {
    final int daysInMonth =
        DateUtils.getDaysInMonth(month.year, month.month);
    return DateTime(
      month.year,
      month.month,
      day <= daysInMonth ? day : daysInMonth,
    );
  }

  List<Festival> _festivalsOn(DateTime date, List<Festival> all) {
    return all
        .where((f) => f.approxMonth == date.month && f.approxDay == date.day)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final List<Festival> all = ref.watch(festivalsProvider);
    final List<PersonalActivity> activities = ref.watch(activitiesProvider);
    final ThemeData theme = Theme.of(context);

    // Single date source shared with every festival countdown in the app.
    final DateTime now = AppTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final List<Festival> selectedFestivals = _festivalsOn(_selectedDate, all);
    final List<PersonalActivity> selectedActivities =
        activities.where((a) => _sameDay(a.date, _selectedDate)).toList();

    final List<Festival> upcoming = upcomingFestivalsFrom(now, source: all);
    final int noteYear = upcoming.isEmpty
        ? now.year
        : nextOccurrenceOf(upcoming.first, now).year;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.calendarTitle),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () => setState(() => _weekView = !_weekView),
            icon: Icon(
              _weekView
                  ? Icons.calendar_view_month_rounded
                  : Icons.calendar_view_week_rounded,
              size: 18,
            ),
            label: Text(_weekView ? 'Month' : 'Week'),
          ),
        ],
      ),
      // Keep the Add Activity button clear of the 5-tab navigation bar and
      // of device safe areas: the Scaffold already sits above the bar, and the
      // body is padded so the final list item can always scroll fully above it.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addActivityDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Activity'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 144),
          children: <Widget>[
          // Month / Week Card
          FestivoCard(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (_weekView) {
                            _selectedDate =
                                _selectedDate.subtract(const Duration(days: 7));
                            _focusedMonth = DateTime(
                                _selectedDate.year, _selectedDate.month);
                          } else {
                            _focusedMonth = _shiftMonthAnchor(_focusedMonth, -1);
                            _selectedDate =
                                _dateInMonth(_focusedMonth, _selectedDate.day);
                          }
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        '${kMonthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (_weekView) {
                            _selectedDate =
                                _selectedDate.add(const Duration(days: 7));
                            _focusedMonth = DateTime(
                                _selectedDate.year, _selectedDate.month);
                          } else {
                            _focusedMonth = _shiftMonthAnchor(_focusedMonth, 1);
                            _selectedDate =
                                _dateInMonth(_focusedMonth, _selectedDate.day);
                          }
                        });
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map((d) => SizedBox(
                            width: 36,
                            child: Text(
                              d,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                if (_weekView)
                  _buildWeekGrid(all, activities, theme)
                else
                  _buildMonthGrid(all, activities, theme),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Date info header
          Text(
            '${_selectedDate.day} ${kMonthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),

          if (selectedFestivals.isEmpty && selectedActivities.isEmpty)
            FestivoCard(
              child: Text(
                s.noFestivalsOnDate,
                style: theme.textTheme.bodySmall,
              ),
            )
          else ...<Widget>[
            ...selectedFestivals.map((f) => FestivoCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  onTap: () => context.push('/festival/${f.id}'),
                  child: Row(
                    children: <Widget>[
                      Text(f.emoji, style: const TextStyle(fontSize: 30)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(f.name(lang),
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            Text(f.dateLabelForYear(_selectedDate.year),
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final int count = await ref
                              .read(reminderPrefsProvider.notifier)
                              .scheduleForFestival(f, lang: lang);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                count == -1
                                    ? 'Notification permission denied.'
                                    : count == 0
                                        ? 'No future reminders scheduled (date passed or reminders off).'
                                        : 'Scheduled $count reminder(s) for ${f.name(lang)}.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.notifications_active_outlined),
                        tooltip: s.setReminder,
                      ),
                    ],
                  ),
                )),
            ...selectedActivities.map((a) => FestivoCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.event_available_rounded,
                        color: theme.colorScheme.secondary),
                    title: Text(a.title),
                    subtitle: a.notes.isNotEmpty ? Text(a.notes) : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () =>
                          ref.read(activitiesProvider.notifier).remove(a.id),
                    ),
                  ),
                )),
          ],

          const SizedBox(height: 18),
          Text(
            s.upcomingFestivals,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Timezone: Asia/Kolkata • ${s.approximateDateNoteForYear(noteYear)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          ...upcoming.take(8).map((f) {
            final DateTime next = nextOccurrenceOf(f, now);
            final int days = daysBetween(today, next);
            return FestivoCard(
              margin: const EdgeInsets.only(bottom: 10),
              onTap: () => context.push('/festival/${f.id}'),
              child: Row(
                children: <Widget>[
                  Text(f.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(f.name(lang),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Text(f.dateLabelForYear(next.year),
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      days == 0 ? s.today : '${days}d',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekGrid(
    List<Festival> all,
    List<PersonalActivity> activities,
    ThemeData theme,
  ) {
    final DateTime startOfWeek = _selectedDate
        .subtract(Duration(days: _selectedDate.weekday - 1));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List<Widget>.generate(7, (i) {
        final DateTime day = startOfWeek.add(Duration(days: i));
        return _dayCell(day, all, activities, theme);
      }),
    );
  }

  Widget _buildMonthGrid(
    List<Festival> all,
    List<PersonalActivity> activities,
    ThemeData theme,
  ) {
    final DateTime firstDay =
        DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final int offset = firstDay.weekday - 1;
    final int daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final int totalCells = offset + daysInMonth;
    final int rows = (totalCells / 7).ceil();

    return Column(
      children: List<Widget>.generate(rows, (row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List<Widget>.generate(7, (col) {
              final int index = row * 7 + col - offset + 1;
              if (index < 1 || index > daysInMonth) {
                return const SizedBox(width: 36, height: 42);
              }
              final DateTime day =
                  DateTime(_focusedMonth.year, _focusedMonth.month, index);
              return _dayCell(day, all, activities, theme);
            }),
          ),
        );
      }),
    );
  }

  Widget _dayCell(
    DateTime day,
    List<Festival> all,
    List<PersonalActivity> activities,
    ThemeData theme,
  ) {
    final bool selected = _sameDay(day, _selectedDate);
    final bool hasFestival = _festivalsOn(day, all).isNotEmpty;
    final bool hasActivity = activities.any((a) => _sameDay(a.date, day));

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selectedDate = day),
      child: Container(
        width: 36,
        height: 42,
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              '${day.day}',
              style: TextStyle(
                color: selected ? Colors.white : theme.colorScheme.onSurface,
                fontWeight:
                    selected || hasFestival ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (hasFestival)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFFFD670)
                          : theme.colorScheme.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (hasActivity) ...<Widget>[
                  if (hasFestival) const SizedBox(width: 2),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white
                          : theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addActivityDialog(BuildContext context) async {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController notesCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add personal activity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Activity title',
                hintText: 'e.g. Visit Madurai temple',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isNotEmpty) {
                await ref.read(activitiesProvider.notifier).add(
                      titleCtrl.text,
                      _selectedDate,
                      notes: notesCtrl.text,
                    );
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
