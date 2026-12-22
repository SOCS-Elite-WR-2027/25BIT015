import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../providers/app_providers.dart';
import '../../services/notification_service.dart';
import '../../shared/widgets/festivo_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final String lang = ref.watch(localeProvider).languageCode;
    final reminderPrefs = ref.watch(reminderPrefsProvider);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: <Widget>[
          Text(s.language,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FestivoCard(
            child: SegmentedButton<String>(
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(value: 'en', label: Text(s.english)),
                ButtonSegment<String>(value: 'ta', label: Text(s.tamil)),
              ],
              selected: <String>{lang},
              onSelectionChanged: (selection) {
                ref
                    .read(localeProvider.notifier)
                    .setLanguage(selection.first);
              },
            ),
          ),
          const SizedBox(height: 18),

          Text(s.theme,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FestivoCard(
            child: SegmentedButton<ThemeMode>(
              segments: <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text(s.themeLight),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text(s.themeDark),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text(s.themeSystem),
                ),
              ],
              selected: <ThemeMode>{themeMode},
              onSelectionChanged: (selection) {
                ref.read(themeModeProvider.notifier).setMode(selection.first);
              },
            ),
          ),
          const SizedBox(height: 18),

          Text(s.notificationPrefs,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FestivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: Text(s.enableReminders),
                  subtitle: Text('Timezone: ${reminderPrefs.timezone}'),
                  value: reminderPrefs.enabled,
                  onChanged: (v) async {
                    if (v) {
                      await NotificationService.instance.requestPermission();
                    }
                    await ref
                        .read(reminderPrefsProvider.notifier)
                        .update(reminderPrefs.copyWith(enabled: v));
                  },
                ),
                const Divider(height: 1),
                CheckboxListTile(
                  title: const Text('7 days before'),
                  value: reminderPrefs.sevenDaysBefore,
                  onChanged: reminderPrefs.enabled
                      ? (v) => ref.read(reminderPrefsProvider.notifier).update(
                            reminderPrefs.copyWith(sevenDaysBefore: v ?? false),
                          )
                      : null,
                ),
                CheckboxListTile(
                  title: const Text('3 days before'),
                  value: reminderPrefs.threeDaysBefore,
                  onChanged: reminderPrefs.enabled
                      ? (v) => ref.read(reminderPrefsProvider.notifier).update(
                            reminderPrefs.copyWith(threeDaysBefore: v ?? false),
                          )
                      : null,
                ),
                CheckboxListTile(
                  title: const Text('1 day before'),
                  value: reminderPrefs.oneDayBefore,
                  onChanged: reminderPrefs.enabled
                      ? (v) => ref.read(reminderPrefsProvider.notifier).update(
                            reminderPrefs.copyWith(oneDayBefore: v ?? false),
                          )
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          FestivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(s.privacy),
                  subtitle: const Text(
                    'No account required. Local data stays on your device and no API keys are bundled in this app.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(s.aboutFestivo),
                  subtitle: Text(
                    '${AppConfig.appName} v${AppConfig.appVersion}\n${s.tagline}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
