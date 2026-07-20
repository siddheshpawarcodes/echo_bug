import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated waveform/level-meter bars — the EchoBug Signature audio motif
/// used on hero cards, backdrop tiles and export cards. Bars idle at a low
/// scale and animate like a live equalizer while [active] is true.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({
    super.key,
    this.active = false,
    this.barCount = 26,
    this.height = 38,
    this.barWidth = 3,
    this.gap = 3,
    this.color,
  });

  final bool active;
  final int barCount;
  final double height;
  final double barWidth;
  final double gap;
  final Color? color;

  // Deterministic bar-height seed so every instance looks like the same
  // "waveform" rather than fully random noise.
  static const _seed = [
    38, 72, 55, 90, 48, 66, 30, 84, 60, 44, 78, 52, 96, 40, 70, 58, 88, 46, 64, 34, 82, 50, 74, 42, 68, 56, //
  ];

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: widget.height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < widget.barCount; i++) ...[
            if (i > 0) SizedBox(width: widget.gap),
            _bar(i, color),
          ],
        ],
      ),
    );
  }

  Widget _bar(int i, Color color) {
    final pct = EqualizerBars._seed[i % EqualizerBars._seed.length] / 100;
    final delay = (i % 7) / 7;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double scale = 0.32;
        if (widget.active) {
          final phase = (_controller.value + delay) % 1.0;
          final wave = 0.5 + 0.5 * math.sin(2 * math.pi * phase);
          scale = 0.32 + 0.68 * wave;
        }
        final h = (widget.height * pct * scale).clamp(widget.height * 0.08, widget.height);
        return Container(
          width: widget.barWidth,
          height: h,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        );
      },
    );
  }
}
