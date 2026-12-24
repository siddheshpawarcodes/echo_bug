import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/processing/processing_queue_controller.dart';
import 'navigation/nav_log.dart';
import 'processing_banner.dart';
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

  /// Back exits only when pressed twice within [_exitWindow].
  static const _exitWindow = Duration(seconds: 2);
  DateTime? _backAt;

  void _handleBack() {
    final shell = widget.navigationShell;
    // Not on Home: return to Home first.
    if (shell.currentIndex != 0) {
      NavLog.event(NavEvent.backButtonPressed, 'shell/tab-${shell.currentIndex}');
      shell.goBranch(0);
      _backAt = null;
      return;
    }
    NavLog.event(NavEvent.backButtonPressed, 'shell/home');
    final now = DateTime.now();
    if (_backAt != null && now.difference(_backAt!) < _exitWindow) {
      NavLog.event(NavEvent.appExitRequested);
      SystemNavigator.pop(); // Android exits; no-op on iOS.
      return;
    }
    _backAt = now;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Press back again to exit'), duration: _exitWindow),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    if (currentIndex < _destinations.length) {
      _lastTabIndex = currentIndex;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      body: Consumer(
        builder: (context, ref, _) {
          final busy = ref.watch(processingQueueProvider).isNotEmpty;
          return Column(
            children: [
              const ProcessingBanner(),
              Expanded(
                // The banner takes the status-bar inset when it is showing.
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: busy,
                  child: widget.navigationShell,
                ),
              ),
            ],
          );
        },
      ),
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
