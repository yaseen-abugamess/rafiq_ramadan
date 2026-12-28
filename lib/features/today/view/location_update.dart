import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/services/location_service.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

String _message(BuildContext context, LocationProblem? problem) {
  final t = context.l10n;
  final prayer = AppScope.read(context).prayer;
  return switch (problem) {
    null => prayer.hasCity ? '${t.locationUpdated}: ${prayer.placeName}' : t.locationUpdated,
    LocationProblem.serviceOff => t.locationServiceOff,
    LocationProblem.denied || LocationProblem.blocked => t.locationDenied,
    LocationProblem.failed => t.locationFailed,
  };
}

/// What opens the settings page that solves [problem], if one does.
VoidCallback? _fix(LocationProblem? problem) => switch (problem) {
  LocationProblem.serviceOff => Geolocator.openLocationSettings,
  LocationProblem.blocked => Geolocator.openAppSettings,
  _ => null,
};

/// Updates the location and tells the result at the bottom of the page.
Future<void> updateLocation(BuildContext context) async {
  final problem = await AppScope.read(context).prayer.locate();
  if (!context.mounted) return;
  final fix = _fix(problem);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(_message(context, problem)),
        // With an action it would otherwise stay until dismissed.
        persist: false,
        duration: Duration(seconds: fix == null ? 4 : 8),
        action: fix == null ? null : SnackBarAction(label: context.l10n.openSettings, onPressed: fix),
      ),
    );
}

/// The location button of the settings sheet. The result is written under the
/// button, because a message at the bottom of the page is hidden by the sheet.
class LocationButton extends StatefulWidget {
  const LocationButton({super.key});

  @override
  State<LocationButton> createState() => _LocationButtonState();
}

class _LocationButtonState extends State<LocationButton> {
  bool _asked = false;
  LocationProblem? _problem;

  Future<void> _update() async {
    setState(() => _asked = false);
    final problem = await AppScope.read(context).prayer.locate();
    if (!mounted) return;
    setState(() {
      _asked = true;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prayer = AppScope.of(context).prayer;
    final theme = Theme.of(context);
    final t = context.l10n;
    final fix = _fix(_problem);
    return ListenableBuilder(
      listenable: prayer,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: prayer.locating ? null : _update,
            icon: prayer.locating ? const LocatingSpinner() : const Icon(Icons.my_location),
            label: Text(
              prayer.locating
                  ? t.locating
                  : prayer.hasLocation
                  ? t.updateLocation
                  : t.setLocation,
            ),
          ),
          if (_asked && !prayer.locating)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(
                      _problem == null ? Icons.check_circle : Icons.info_outline,
                      size: 20,
                      color: _problem == null ? AppColors.gold : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_message(context, _problem), style: theme.textTheme.bodyMedium)),
                    if (fix != null) TextButton(onPressed: fix, child: Text(t.openSettings)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LocatingSpinner extends StatelessWidget {
  const LocatingSpinner({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
  );
}
