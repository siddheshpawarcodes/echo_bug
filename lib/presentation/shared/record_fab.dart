import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// EchoBug's center-docked record button — the app's primary action,
/// styled after creator-app record buttons (Adobe Podcast, Riverside,
/// Spotify for Creators) rather than a stock Material FAB. Positioned by
/// [RecordFabLocation] in [MainShell] so it overlaps the bottom nav bar.
class RecordFab extends StatefulWidget {
  const RecordFab({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Button diameter — sized to read as the primary action without
  /// dominating the 68dp nav bar it sits above, or crowding the
  /// destinations on either side of it.
  static const double diameter = 56;

  /// Halo diameter, incl. the [diameter] button itself.
  static const double haloDiameter = diameter + 6;

  @override
  State<RecordFab> createState() => _RecordFabState();
}

class _RecordFabState extends State<RecordFab> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: 'Record',
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Container(
            // Halo matches the nav bar surface so the button reads as
            // docked into it, like a cutout, without a real physical notch.
            width: RecordFab.haloDiameter,
            height: RecordFab.haloDiameter,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: colors.navBackground),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: RecordFab.diameter,
              height: RecordFab.diameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.gradientStart, colors.gradientEnd],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: _pressed ? 0.16 : 0.28),
                    blurRadius: _pressed ? 8 : 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(Icons.mic_rounded, color: colors.onPrimary, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}

/// Docks [RecordFab] centered over the bottom nav bar. Most of the button
/// floats above the bar's top edge, with a modest overlap anchoring it in —
/// tuned so it clears the nav destinations on either side rather than
/// crowding them, unlike the ~50/50 split of
/// [FloatingActionButtonLocation.centerDocked].
class RecordFabLocation extends FloatingActionButtonLocation {
  const RecordFabLocation();

  static const double _protrusionAboveBar = 40;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final fabWidth = scaffoldGeometry.floatingActionButtonSize.width;
    final fabX = (scaffoldGeometry.scaffoldSize.width - fabWidth) / 2.0;
    final fabY = scaffoldGeometry.contentBottom - _protrusionAboveBar;
    return Offset(fabX, fabY);
  }
}
