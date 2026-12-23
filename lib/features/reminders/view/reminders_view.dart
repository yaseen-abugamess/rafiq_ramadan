import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/reminder_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/state/prayer_controller.dart';

void openReminders(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RemindersView()));
}

class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  Future<void> _setEnabled(BuildContext context, bool value) async {
    final scope = AppScope.read(context);
    if (value) {
      final granted = await scope.notifications.requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.allowNotifications)));
        }
        return;
      }
    }
    scope.reminders.setEnabled(value);
  }

  Future<void> _pickWirdTime(BuildContext context, ReminderSettings reminders) async {
    final picked = await showTimePicker(context: context, initialTime: reminders.wirdTime);
    if (picked != null) reminders.setWirdTime(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final reminders = scope.reminders;
    final theme = Theme.of(context);
    final t = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(t.reminders)),
      body: ListenableBuilder(
        listenable: reminders,
        builder: (context, _) {
          final on = reminders.enabled;
          final wird = reminders.wirdTime;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.gold),
                  title: Text(t.enableRemindersSwitch, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(t.remindersOnDevice),
                  value: on,
                  onChanged: (v) => _setEnabled(context, v),
                ),
              ),
              if (on && Platform.isAndroid && !reminders.exactAllowed) ...[
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.timer_outlined, color: AppColors.gold),
                    title: Text(t.exactLateTitle),
                    subtitle: Text(t.exactLateHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: scope.notifications.requestExact,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _Section(t.sectionAdhan),
              _ReminderTile(
                enabled: on,
                icon: Icons.mosque_outlined,
                title: t.adhanAlert,
                subtitle: t.adhanAlertHint,
                value: reminders.isOn(Reminder.adhan),
                onChanged: (v) => reminders.toggle(Reminder.adhan, v),
              ),
              if (on && reminders.isOn(Reminder.adhan)) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (var i = 0; i < Prayer.obligatory.length; i++)
                        FilterChip(
                          label: Text(Prayer.obligatory[i].label),
                          selected: reminders.isAdhanOn(i),
                          onSelected: (v) => reminders.toggleAdhan(i, v),
                        ),
                    ],
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: Text(t.adhanSound),
                  subtitle: Text(reminders.adhanSound ? t.adhanSoundOn : t.adhanSoundOff),
                  value: reminders.adhanSound,
                  onChanged: reminders.setAdhanSound,
                ),
              ],
              const SizedBox(height: 16),
              _Section(t.sectionRamadan),
              _ReminderTile(
                enabled: on,
                icon: Icons.nightlight_outlined,
                title: t.suhoorReminder,
                subtitle: t.suhoorReminderHint(arNum(reminders.suhoorMinutes)),
                value: reminders.isOn(Reminder.suhoor),
                onChanged: (v) => reminders.toggle(Reminder.suhoor, v),
              ),
              if (on && reminders.isOn(Reminder.suhoor))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final m in ReminderSettings.suhoorOptions)
                        ChoiceChip(
                          label: Text(t.minutesShort(arNum(m))),
                          selected: reminders.suhoorMinutes == m,
                          onSelected: (_) => reminders.setSuhoorMinutes(m),
                        ),
                    ],
                  ),
                ),
              _ReminderTile(
                enabled: on,
                icon: Icons.restaurant_outlined,
                title: t.iftarReminder,
                subtitle: t.iftarReminderHint,
                value: reminders.isOn(Reminder.iftar),
                onChanged: (v) => reminders.toggle(Reminder.iftar, v),
              ),
              _ReminderTile(
                enabled: on,
                icon: Icons.auto_awesome_outlined,
                title: t.lastTenReminder,
                subtitle: t.lastTenReminderHint,
                value: reminders.isOn(Reminder.lastTen),
                onChanged: (v) => reminders.toggle(Reminder.lastTen, v),
              ),
              const SizedBox(height: 16),
              _Section(t.sectionQuranAdhkar),
              _ReminderTile(
                enabled: on,
                icon: Icons.menu_book_outlined,
                title: t.wirdReminder,
                subtitle: t.wirdReminderHint(formatTime(DateTime(2000, 1, 1, wird.hour, wird.minute))),
                value: reminders.isOn(Reminder.wird),
                onChanged: (v) => reminders.toggle(Reminder.wird, v),
                onTap: on ? () => _pickWirdTime(context, reminders) : null,
              ),
              _ReminderTile(
                enabled: on,
                icon: Icons.wb_sunny_outlined,
                title: t.catMorning,
                subtitle: t.morningAdhkarHint(arNum(20)),
                value: reminders.isOn(Reminder.morning),
                onChanged: (v) => reminders.toggle(Reminder.morning, v),
              ),
              _ReminderTile(
                enabled: on,
                icon: Icons.nights_stay_outlined,
                title: t.catEvening,
                subtitle: t.eveningAdhkarHint(arNum(30)),
                value: reminders.isOn(Reminder.evening),
                onChanged: (v) => reminders.toggle(Reminder.evening, v),
              ),
              const SizedBox(height: 16),
              Text(
                t.remindersFooter,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.enabled,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.onTap,
  });

  final bool enabled;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: ListTile(
        enabled: enabled,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
        trailing: Switch(value: value, onChanged: enabled ? onChanged : null),
      ),
    );
  }
}
