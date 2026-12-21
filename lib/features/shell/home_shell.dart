import 'package:flutter/material.dart';

import '../../core/state/app_scope.dart';
import '../adhkar/view/adhkar_view.dart';
import '../khatma/view/khatma_view.dart';
import '../mushaf/view/recitation_widgets.dart';
import '../mushaf/view/surah_list_view.dart';
import '../today/view/today_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final recitation = AppScope.of(context).recitation;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayView(onOpenKhatma: () => _goTo(3)),
          const SurahListView(),
          const AdhkarView(),
          const KhatmaView(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListenableBuilder(
            listenable: recitation,
            builder: (context, _) => recitation.isActive
                ? RecitationPlayerBar(controller: recitation)
                : const SizedBox.shrink(),
          ),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.wb_twilight_outlined),
                selectedIcon: Icon(Icons.wb_twilight),
                label: 'اليوم',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'المصحف',
              ),
              NavigationDestination(
                icon: Icon(Icons.volunteer_activism_outlined),
                selectedIcon: Icon(Icons.volunteer_activism),
                label: 'الأذكار',
              ),
              NavigationDestination(
                icon: Icon(Icons.track_changes_outlined),
                selectedIcon: Icon(Icons.track_changes),
                label: 'ختمتي',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
