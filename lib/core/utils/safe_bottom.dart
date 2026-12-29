import 'package:flutter/widgets.dart';

extension SafeBottom on EdgeInsets {
  /// Adds the height of the system's navigation bar, which Android draws over
  /// the app: a scroll view given its own padding does not leave room for it.
  EdgeInsets safeBottom(BuildContext context) => copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
