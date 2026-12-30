import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'nav_icons.dart';

/// Gradient square holding an icon: back buttons, the selected tab, avatars.
class GradientTile extends StatelessWidget {
  const GradientTile(this.icon, {super.key, this.size = 36});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: context.appColors.gradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: AppColors.ink, size: size * .6),
    );
  }
}

/// A card whose edges rise to the right, rounded at the corners.
class SlantedBorder extends ShapeBorder {
  const SlantedBorder({
    this.rise = 12,
    this.radius = 18,
    this.flatBottom = false,
    this.side = BorderSide.none,
  });

  final double rise;
  final double radius;
  final bool flatBottom;
  final BorderSide side;

  Path _path(Rect r) {
    final points = [
      Offset(r.left, r.top + rise),
      r.topRight,
      Offset(r.right, r.bottom - (flatBottom ? 0 : rise)),
      r.bottomLeft,
    ];
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final p = points[i];
      final toPrev = points[(i + 3) % 4] - p;
      final toNext = points[(i + 1) % 4] - p;
      final a = p + toPrev / toPrev.distance * radius;
      final b = p + toNext / toNext.distance * radius;
      i == 0 ? path.moveTo(a.dx, a.dy) : path.lineTo(a.dx, a.dy);
      path.quadraticBezierTo(p.dx, p.dy, b.dx, b.dy);
    }
    return path..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.solid) canvas.drawPath(_path(rect), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => SlantedBorder(
        rise: rise * t,
        radius: radius * t,
        flatBottom: flatBottom,
        side: side.scale(t),
      );
}

/// Diagonal teal band behind a screen. [points] are fractions of its size.
class SlashBackground extends StatelessWidget {
  const SlashBackground({super.key, required this.child, this.points = home});

  static const home = [Offset(.84, .18), Offset(1, .24), Offset(1, 1), Offset(.06, 1)];
  static const player = [Offset(.94, 0), Offset(1, 0), Offset(1, .72), Offset(.24, .72)];

  final Widget child;
  final List<Offset> points;

  @override
  Widget build(BuildContext context) {
    // Faint in light mode so the dark text on top of it stays readable.
    final alpha = Theme.of(context).brightness == Brightness.dark ? .7 : .14;
    return CustomPaint(painter: _SlashPainter(points, alpha), child: child);
  }
}

class _SlashPainter extends CustomPainter {
  const _SlashPainter(this.points, this.alpha);

  final List<Offset> points;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon([for (final p in points) Offset(p.dx * size.width, p.dy * size.height)], true);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3A8992).withValues(alpha: alpha),
            const Color(0xFF2E4169).withValues(alpha: alpha),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) => old.alpha != alpha || old.points != points;
}

LinearGradient _glassFill(bool dark) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: dark
          ? [const Color(0xFF7378C8).withValues(alpha: .28), const Color(0xFF2A2857).withValues(alpha: .55)]
          : [Colors.white.withValues(alpha: .82), Colors.white.withValues(alpha: .55)],
    );

Color _glassEdge(bool dark) =>
    dark ? Colors.white.withValues(alpha: .18) : AppColors.ink.withValues(alpha: .12);

final _frost = ImageFilter.blur(sigmaX: 16, sigmaY: 16);

/// Frosted card with tilted edges. Blurs whatever is behind it.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = EdgeInsets.zero,
    this.margin = const EdgeInsets.all(4),
    this.tint,
    this.rise = 8,
    this.bleed = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// Washes the glass with a color (selected, warning, error).
  final Color? tint;

  /// How far the right side sits above the left.
  final double rise;

  /// Lets the child run into the tilted edges instead of being inset from them.
  final bool bleed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = SlantedBorder(rise: rise, side: BorderSide(color: tint?.withValues(alpha: .6) ?? _glassEdge(dark)));
    Widget content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // Keeps the content clear of the tilted top and bottom edges.
        child: Padding(padding: padding.add(EdgeInsets.symmetric(vertical: bleed ? 0 : rise)), child: child),
      ),
    );
    if (tint != null) content = ColoredBox(color: tint!.withValues(alpha: .14), child: content);
    return Padding(
      padding: margin,
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter.grouped(
          filter: _frost,
          child: DecoratedBox(
            decoration: ShapeDecoration(gradient: _glassFill(dark), shape: shape),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Background painted behind every page, giving the glass something to blur.
class PageBackdrop extends StatelessWidget {
  const PageBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropGroup(
        child: ColoredBox(
          color: Theme.of(context).canvasColor,
          child: SlashBackground(child: child),
        ),
      );
}

/// A floating, slanted glass strip. Each button sits at the strip's height
/// at that point, and the selected one lifts out as a gradient tile.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({super.key, required this.items, required this.selected, required this.onTap});

  final List<({NavIcon icon, String label, Color? color})> items;
  final int selected;
  final ValueChanged<int> onTap;

  static const _height = 66.0;
  static const _rise = 20.0;
  static const _lift = 14.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final dark = theme.brightness == Brightness.dark;
    final shape = SlantedBorder(rise: _rise, radius: 24, side: BorderSide(color: _glassEdge(dark)));

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(
          height: _lift + _height + _rise,
          child: Stack(
            children: [
              Positioned.fill(
                top: _lift,
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: shape),
                  child: BackdropFilter(
                    filter: _frost,
                    child: DecoratedBox(decoration: ShapeDecoration(gradient: _glassFill(dark), shape: shape)),
                  ),
                ),
              ),
              Positioned.fill(
                top: _lift,
                child: Material(
                  type: MaterialType.transparency,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.1,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < items.length; i++) Expanded(child: _button(theme, colors, i)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glyph(NavIcon icon, Color color, {bool active = false}) => Center(
        child: CustomPaint(size: const Size.square(26), painter: NavIconPainter(icon, color, active: active)),
      );

  Widget _button(ThemeData theme, AppColors colors, int i) {
    final item = items[i];
    final active = i == selected;
    // A pale highlight color (Record's blush) is deepened on the light bar.
    final idle = item.color == null
        ? colors.textSecondary
        : theme.brightness == Brightness.dark
            ? item.color!
            : Color.lerp(item.color, const Color(0xFF7A2410), .45)!;
    // How far along the strip this button is, 0 (left) to 1 (right).
    final t = (i + .5) / items.length;
    return Padding(
      padding: EdgeInsets.only(top: _rise * (1 - t), bottom: _rise * t),
      child: Semantics(
        button: true,
        selected: active,
        child: InkResponse(
          onTap: () => onTap(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 28,
                child: OverflowBox(
                  maxHeight: 48,
                  maxWidth: 48,
                  child: active
                      ? Transform.translate(
                          offset: const Offset(0, -_lift),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: ShapeDecoration(
                              gradient: colors.gradient,
                              shape: const SlantedBorder(rise: 4, radius: 12),
                              shadows: [BoxShadow(color: colors.gradientEnd.withValues(alpha: .45), blurRadius: 14)],
                            ),
                            alignment: Alignment.center,
                            child: _glyph(item.icon, AppColors.ink, active: true),
                          ),
                        )
                      : _glyph(item.icon, idle),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    color: active ? colors.primary : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
