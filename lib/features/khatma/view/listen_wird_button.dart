import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/khatma_controller.dart';
import '../../../core/state/wird_listening.dart';
import '../../../core/utils/arabic.dart';

/// Continues today's wird by listening, and shows how much was heard so far.
class ListenWirdButton extends StatelessWidget {
  const ListenWirdButton({super.key, required this.khatma});

  final KhatmaController khatma;

  @override
  Widget build(BuildContext context) {
    final recitation = AppScope.of(context).recitation;
    final t = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return ListenableBuilder(
      listenable: recitation,
      builder: (context, _) {
        final wird = WirdListening(khatma);
        final heard = khatma.listenedToday;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wird.isDone && recitation.wird == null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => recitation.playWird(khatma),
                icon: const Icon(Icons.headphones),
                label: Text(t.listenWird),
              ),
              const SizedBox(height: 6),
              Text(t.listenWirdHint(arNum(wird.start.page)), textAlign: TextAlign.center, style: small),
            ],
            if (heard > 0) ...[
              const SizedBox(height: 8),
              Text(
                t.wirdReadAndHeard(arNum(khatma.todayDone - heard), arNum(heard)),
                textAlign: TextAlign.center,
                style: small,
              ),
            ],
          ],
        );
      },
    );
  }
}
