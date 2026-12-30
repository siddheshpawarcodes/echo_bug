import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_widgets.dart';
import '../../core/theme/nav_icons.dart';
import '../features/processing/processing_queue_controller.dart';
import 'navigation/nav_log.dart';
import 'processing_banner.dart';

/// Bottom-navigation scaffold hosting the top-level destinations
/// (Home, Backdrops, Record, Library, Settings) — SRS §12. Mobile-only layout.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Router branch shown at each nav position; Record (branch 4) sits in the middle.
  static const _branches = [0, 1, 4, 2, 3];

  static const _destinations = [
    (icon: NavIcon.home, label: 'Home', color: null),
    (icon: NavIcon.backdrops, label: 'Backdrops', color: null),
    (icon: NavIcon.record, label: 'Record', color: AppColors.blush),
    (icon: NavIcon.library, label: 'Library', color: null),
    (icon: NavIcon.settings, label: 'Settings', color: null),
  ];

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
      // Content scrolls behind the glass bar.
      extendBody: true,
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
      bottomNavigationBar: GlassNavBar(
        items: _destinations,
        selected: _branches.indexOf(widget.navigationShell.currentIndex),
        onTap: (index) => widget.navigationShell.goBranch(
          _branches[index],
          initialLocation: _branches[index] == widget.navigationShell.currentIndex,
        ),
      ),
    );
  }
}
