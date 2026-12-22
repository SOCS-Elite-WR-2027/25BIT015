import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/app_time.dart';
import '../../data/models/models.dart';
import '../../data/seed/festival_seed.dart';
import '../../l10n/app_strings.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/festivo_widgets.dart';

/// Personal profile hub: a fully local, account-free identity (name, date of
/// birth, gender, preferred language) plus shortcuts into favourites, plans
/// and Settings. Everything is stored on-device with `SharedPreferences`, so
/// editing works offline and survives app restarts — there is no login,
/// signup, password or backend involved.
/// Maps the dialog's sentinel value for "no gender chosen" onto the stored
/// code (an empty string means "prefer not to say" / not set).
const Map<String, String> _genderCodes = <String, String>{
  'unspecified': '',
  'male': 'male',
  'female': 'female',
  'other': 'other',
};

String _genderLabel(String code, AppStrings s) {
  switch (code) {
    case 'male':
      return s.genderMale;
    case 'female':
      return s.genderFemale;
    case 'other':
      return s.genderOther;
    default:
      return s.genderPreferNotToSay;
  }
}

String _formatDate(DateTime date) =>
    '${date.day} ${kMonthNames[date.month - 1]} ${date.year}';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _subtitle(UserProfile profile, AppStrings s) {
    final List<String> parts = <String>[
      if (profile.dateOfBirth != null)
        '${s.dateOfBirth}: ${_formatDate(profile.dateOfBirth!)}',
      if (profile.gender.isNotEmpty) '${s.gender}: ${_genderLabel(profile.gender, s)}',
      '${s.preferredLanguage}: ${profile.language == 'ta' ? s.tamil : s.english}',
    ];
    if (!profile.hasName && profile.dateOfBirth == null && profile.gender.isEmpty) {
      return s.profileDetailsHint;
    }
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final favorites = ref.watch(favoritesProvider);
    final plans = ref.watch(plannerProvider);
    final UserProfile profile = ref.watch(profileProvider);
    final ThemeData theme = Theme.of(context);

    final String name = profile.hasName ? profile.name : s.profileNotSetUp;
    final String subtitle = _subtitle(profile, s);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.profileTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: s.settings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          FestivoCard(
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: Text(
                    profile.hasName
                        ? name.characters.first.toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _openEditProfile(context, ref),
                  icon: const Icon(Icons.tune_rounded),
                  tooltip: s.editProfile,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FestivoButton(
              label: s.editProfile,
              icon: Icons.edit_rounded,
              onPressed: () => _openEditProfile(context, ref),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: <Widget>[
              Expanded(
                child: FestivoCard(
                  onTap: () => context.push('/favorites'),
                  child: Column(
                    children: <Widget>[
                      Icon(Icons.favorite_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(height: 6),
                      Text('${favorites.length}',
                          style: theme.textTheme.titleLarge),
                      Text(s.favorites, style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FestivoCard(
                  onTap: () => context.go('/planner'),
                  child: Column(
                    children: <Widget>[
                      Icon(Icons.checklist_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(height: 6),
                      Text('${plans.length}',
                          style: theme.textTheme.titleLarge),
                      Text(s.savedPlans, style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text(
            s.settings,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          FestivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(s.settings),
                  subtitle: Text(
                    <String>[s.language, s.theme, s.notificationPrefs]
                        .join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.favorite_outline_rounded),
                  title: Text(s.favorites),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/favorites'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.checklist_rounded),
                  title: Text(s.plannerTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/planner'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(s.privacy),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              '${AppConfig.appName} v${AppConfig.appVersion} • ${s.tamil} / ${s.english}',
              style: theme.textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the local-profile editor and, on save, persists the result.
  ///
  /// The dialog itself is a stateful widget so its [TextEditingController] is
  /// disposed with the dialog state instead of while the closing route is
  /// still animating.
  Future<void> _openEditProfile(BuildContext context, WidgetRef ref) async {
    final AppStrings s = ref.read(stringsProvider);
    final UserProfile initial = ref.read(profileProvider);

    final UserProfile? result = await showDialog<UserProfile>(
      context: context,
      builder: (BuildContext ctx) =>
          _EditProfileDialog(initial: initial, strings: s),
    );
    if (result == null || !context.mounted) return;

    final bool saved = await ref.read(profileProvider.notifier).save(result);
    if (!saved || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.profileSaved)),
    );
  }
}

/// Edit-and-save dialog for the local profile. The name is required; date of
/// birth and gender are optional; language is Tamil or English. Saving writes
/// straight to `SharedPreferences` (no network involved).
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.initial, required this.strings});

  final UserProfile initial;
  final AppStrings strings;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.initial.name);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late DateTime? _dateOfBirth = widget.initial.dateOfBirth;
  late String _genderCode =
      widget.initial.gender.isEmpty ? 'unspecified' : widget.initial.gender;
  late String _language =
      widget.initial.language == 'ta' ? 'ta' : 'en';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      widget.initial.copyWith(
        name: _nameCtrl.text,
        dateOfBirth: _dateOfBirth,
        clearDateOfBirth: _dateOfBirth == null,
        gender: _genderCodes[_genderCode] ?? '',
        language: _language,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = widget.strings;
    return AlertDialog(
      title: Text(s.editProfile),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: s.name,
                  hintText: 'e.g. Priya',
                ),
                validator: (String? value) =>
                    (value == null || value.trim().isEmpty)
                        ? s.nameRequired
                        : null,
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final DateTime now = AppTime.now();
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _dateOfBirth ??
                        DateTime(now.year - 18, now.month, now.day),
                    firstDate: DateTime(1900, 1, 1),
                    lastDate: now,
                  );
                  if (picked != null && mounted) {
                    setState(() => _dateOfBirth = picked);
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.dateOfBirth,
                    suffixIcon: _dateOfBirth == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            tooltip: s.clear,
                            onPressed: () =>
                                setState(() => _dateOfBirth = null),
                          ),
                  ),
                  child: Text(
                    _dateOfBirth == null ? '—' : _formatDate(_dateOfBirth!),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(s.gender, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              DropdownButton<String>(
                value: _genderCode,
                isExpanded: true,
                items: <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: 'unspecified',
                    child: Text(s.genderPreferNotToSay),
                  ),
                  DropdownMenuItem<String>(
                    value: 'male',
                    child: Text(s.genderMale),
                  ),
                  DropdownMenuItem<String>(
                    value: 'female',
                    child: Text(s.genderFemale),
                  ),
                  DropdownMenuItem<String>(
                    value: 'other',
                    child: Text(s.genderOther),
                  ),
                ],
                onChanged: (String? value) =>
                    setState(() => _genderCode = value ?? 'unspecified'),
              ),
              const SizedBox(height: 8),
              Text(s.preferredLanguage,
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: <ButtonSegment<String>>[
                  ButtonSegment<String>(value: 'en', label: Text(s.english)),
                  ButtonSegment<String>(value: 'ta', label: Text(s.tamil)),
                ],
                selected: <String>{_language},
                onSelectionChanged: (Set<String> selection) =>
                    setState(() => _language = selection.first),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}
