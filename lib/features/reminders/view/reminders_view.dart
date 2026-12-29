import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/reminder_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/state/prayer_controller.dart';
import '../../../core/state/prayer_stage.dart';
import '../../../l10n/app_localizations.dart';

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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32).safeBottom(context),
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
              if (on && reminders.isOn(Reminder.adhan))
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: Text(t.adhanSound),
                  subtitle: Text(reminders.adhanSound ? t.adhanSoundOn : t.adhanSoundOff),
                  value: reminders.adhanSound,
                  onChanged: reminders.setAdhanSound,
                ),
              for (final (r, icon, title) in [
                (Reminder.beforeAdhan, Icons.notification_important_outlined, t.beforeAdhan),
                (Reminder.beforeIqama, Icons.groups_outlined, t.beforeIqama),
              ]) ...[
                _ReminderTile(
                  enabled: on,
                  icon: icon,
                  title: title,
                  subtitle: t.minutesBefore(reminders.minutesBefore(r), arNum(reminders.minutesBefore(r))),
                  value: reminders.isOn(r),
                  onChanged: (v) => reminders.toggle(r, v),
                ),
                if (on && reminders.isOn(r))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _MinuteStepper(
                        label: title,
                        minutes: reminders.minutesBefore(r),
                        max: ReminderSettings.maxBefore,
                        onChanged: (m) => reminders.setMinutesBefore(r, m),
                      ),
                    ),
                  ),
              ],
              // Also used by the Today card and the widget, so shown whether or not reminders are on.
              const SizedBox(height: 8),
              _IqamaTimes(reminders: reminders, prayer: scope.prayer),
              const SizedBox(height: 8),
              _FridayTime(reminders: reminders, prayer: scope.prayer),
              if (on && [Reminder.adhan, Reminder.beforeAdhan, Reminder.beforeIqama].any(reminders.isOn)) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(t.prayersToAlert, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
              ],
              if (on &&
                  Platform.isIOS &&
                  (reminders.isOn(Reminder.beforeAdhan) || reminders.isOn(Reminder.beforeIqama)))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(
                    t.alertsIosNote,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7),
                  ),
                ),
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

/// How long after each adhan the iqama is, with today's result under it.
class _IqamaTimes extends StatelessWidget {
  const _IqamaTimes({required this.reminders, required this.prayer});

  final ReminderSettings reminders;
  final PrayerController prayer;

  String _result(AppLocalizations t, int i, DateTime adhan) {
    final iqama = formatTime(adhan.add(Duration(minutes: reminders.iqamaDelay(i))));
    if (!reminders.enabled || !reminders.isOn(Reminder.beforeIqama) || !reminders.isAdhanOn(i)) return t.iqamaAt(iqama);
    final alert = reminders.iqamaAlertAt(i, adhan);
    return alert == null ? t.iqamaTooClose : t.iqamaToday(iqama, formatTime(alert));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6);
    final times = prayer.today().where((p) => p.prayer != Prayer.sunrise).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.iqamaTimes, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(t.iqamaTimesHint, style: small),
            for (var i = 0; i < times.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(times[i].name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(_result(t, i, times[i].time), style: small),
                        ],
                      ),
                    ),
                    _MinuteStepper(
                      label: times[i].name,
                      minutes: reminders.iqamaDelay(i),
                      max: ReminderSettings.maxIqama,
                      onChanged: (m) => reminders.setIqamaDelay(i, m),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The time of the Friday adhan in the user's mosque, which no location can tell.
class _FridayTime extends StatelessWidget {
  const _FridayTime({required this.reminders, required this.prayer});

  final ReminderSettings reminders;
  final PrayerController prayer;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final set = reminders.fridayTime;
    final now = DateTime.now();
    final friday = DateTime(now.year, now.month, now.day + (DateTime.friday - now.weekday) % 7);
    final dhuhr = prayer.timesFor(friday).firstWhere((p) => p.prayer == Prayer.dhuhr).time;
    final time = set == null ? '' : formatTime(DateTime(friday.year, friday.month, friday.day, set.hour, set.minute));

    Future<void> pick() async {
      final picked = await showTimePicker(context: context, initialTime: set ?? TimeOfDay.fromDateTime(dhuhr));
      if (picked != null) reminders.setFridayTime(picked);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
        leading: const Icon(Icons.mosque_outlined, color: AppColors.gold),
        title: Text(t.fridayTime, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          set == null
              ? t.fridayTimeUnset(formatTime(dhuhr))
              : mosqueFridayTime(friday, prayer, reminders) == null
              ? t.fridayTimeOutside(time, formatTime(dhuhr), formatTime(prayer.asr(friday)))
              : t.fridayTimeSet(time),
        ),
        trailing: set == null
            ? const Icon(Icons.chevron_right)
            : IconButton(
                tooltip: t.fridayTimeClear,
                icon: const Icon(Icons.close),
                onPressed: () => reminders.setFridayTime(null),
              ),
        onTap: pick,
      ),
    );
  }
}

class _MinuteStepper extends StatelessWidget {
  const _MinuteStepper({required this.label, required this.minutes, required this.max, required this.onChanged});

  final String label;
  final int minutes;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: '$label: ${t.lessMinutes}',
          onPressed: minutes > 1 ? () => onChanged(minutes - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Text(
            t.minutesShort(arNum(minutes)),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: '$label: ${t.moreMinutes}',
          onPressed: minutes < max ? () => onChanged(minutes + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
