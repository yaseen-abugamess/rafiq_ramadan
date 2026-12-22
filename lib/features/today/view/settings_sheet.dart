import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../downloads/view/downloads_view.dart';
import '../../mushaf/view/recitation_widgets.dart';
import '../../reminders/view/reminders_view.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final settings = scope.settings;
    final prayer = scope.prayer;
    final recitation = scope.recitation;
    final theme = Theme.of(context);
    final t = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([settings, prayer, recitation]),
      builder: (context, _) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.language, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: '', label: Text(t.languageSystem)),
                  ButtonSegment(value: 'ar', label: Text(t.languageArabic)),
                  ButtonSegment(value: 'en', label: Text(t.languageEnglish)),
                  ButtonSegment(value: 'ur', label: Text(t.languageUrdu)),
                ],
                showSelectedIcon: false,
                selected: {settings.language ?? ''},
                onSelectionChanged: (s) => settings.setLanguage(s.first.isEmpty ? null : s.first),
              ),
              const SizedBox(height: 20),
              Text(t.appearance, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(t.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(t.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(t.themeDark)),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => settings.setThemeMode(s.first),
              ),
              const SizedBox(height: 20),
              Text(t.hijriAdjust, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                t.hijriAdjustHint,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => settings.setHijriOffset(settings.hijriOffset - 1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text(
                      settings.hijriOffset > 0 ? '+${arNum(settings.hijriOffset)}' : arNum(settings.hijriOffset),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => settings.setHijriOffset(settings.hijriOffset + 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: prayer.locating
                    ? null
                    : () async {
                        final error = await prayer.locate();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(error ?? t.locationUpdated)));
                        }
                      },
                icon: const Icon(Icons.my_location),
                label: Text(prayer.hasLocation ? t.updateLocation : t.setLocation),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.record_voice_over_outlined),
                title: Text(t.reciter),
                subtitle: Text(recitation.reciter.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showReciterPicker(context, recitation),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_for_offline_outlined),
                title: Text(t.downloadedRecitations),
                subtitle: Text(t.listenOffline),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openDownloads(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_outlined),
                title: Text(t.reminders),
                subtitle: Text(t.remindersSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openReminders(context),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  t.aboutSadaqah,
                  textAlign: TextAlign.center,
                  style: const TextStyle(height: 1.8, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
