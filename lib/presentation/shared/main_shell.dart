import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'record_fab.dart';

/// Bottom-navigation scaffold hosting the top-level destinations
/// (Home, Backdrops, Library, Settings, Record) — SRS §12. Mobile-only layout.
///
/// Record is branch index [_recordBranchIndex] but isn't a NavigationDestination
/// — it's reached via the center-docked [RecordFab], EchoBug's primary action.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _recordBranchIndex = 4;

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.equalizer_outlined),
      selectedIcon: Icon(Icons.equalizer_rounded),
      label: 'Backdrops',
    ),
    NavigationDestination(
      icon: Icon(Icons.library_music_outlined),
      selectedIcon: Icon(Icons.library_music_rounded),
      label: 'Library',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings_rounded),
      label: 'Settings',
    ),
  ];

  // The nav bar has no destination for the Record branch, so while it's
  // active this holds the last real tab shown, keeping that tab highlighted
  // underneath instead of forcing an out-of-range selectedIndex.
  int _lastTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    if (currentIndex < _destinations.length) {
      _lastTabIndex = currentIndex;
    }

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _lastTabIndex,
        destinations: _destinations,
        onDestinationSelected: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
      ),
      floatingActionButton: RecordFab(
        onTap: () => widget.navigationShell.goBranch(
          _recordBranchIndex,
          initialLocation: _recordBranchIndex == widget.navigationShell.currentIndex,
        ),
      ),
      floatingActionButtonLocation: const RecordFabLocation(),
    );
  }
}
