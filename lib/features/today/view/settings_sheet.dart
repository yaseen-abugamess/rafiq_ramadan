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

    return ListenableBuilder(
      listenable: Listenable.merge([settings, prayer, recitation]),
      builder: (context, _) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('المظهر', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
                  ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('ليلي')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => settings.setThemeMode(s.first),
              ),
              const SizedBox(height: 20),
              Text('تعديل التاريخ الهجري', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                'إن اختلف التاريخ عن إعلان بلدك لبداية الشهر',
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error ?? 'تم تحديث الموقع')),
                          );
                        }
                      },
                icon: const Icon(Icons.my_location),
                label: Text(prayer.hasLocation ? 'تحديث الموقع' : 'تحديد الموقع'),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.record_voice_over_outlined),
                title: const Text('القارئ'),
                subtitle: Text(recitation.reciter.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showReciterPicker(context, recitation),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_for_offline_outlined),
                title: const Text('التلاوات المحمّلة'),
                subtitle: const Text('استمع بدون إنترنت'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openDownloads(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('التذكيرات'),
                subtitle: const Text('السحور، الإفطار، الورد، والأذكار'),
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
                child: const Text(
                  'رفيق رمضان — صدقة جارية\nمجاني بالكامل، بلا إعلانات، ولا يجمع أي بيانات.\nلا تنسونا من صالح دعائكم.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.8, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
