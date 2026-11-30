part of '../components.dart';

// No SDK constant: the room between the iOS 26 floating tab bar's edge and
// the highlight behind the active tab, as Healpen's tab bar capsule draws it.
const double _kIosCapsuleInset = 4;

// No SDK constant: the blur behind the iOS 26 floating tab bar, from
// Healpen's tab bar capsule.
const double _kIosCapsuleBlur = 20;

// cupertino/bottom_tab_bar.dart puts the label right under the icon. The gap
// follows Healpen's tab bar.
const double _kIosLabelGap = 2;

// material/navigation_bar.dart _kIndicatorWidth and _kIndicatorHeight.
const Size _kAndroidIndicatorSize = Size(64, 32);

// material/navigation_bar.dart _NavigationBarDefaultsM3 labelPadding top.
const double _kAndroidLabelGap = 4;

// The horizontal scale the Android indicator grows from as it appears.
const double _kAndroidIndicatorStartScale = 0.5;

// The largest text scale of the labels, Material 3's cap for navigation
// labels, as Healpen's tab bar clamps them.
const double _kLabelMaxTextScale = 1.3;

/// The bottom navigation of an app: two or more destinations in equal slots.
///
/// It follows the platform of the theme ([ZamThemeData.platform]):
///
/// * iOS: a translucent, blurred capsule that floats inset from the screen
///   edges above the home indicator, as iOS 26 tab bars do. A faint rounded
///   highlight slides behind the active tab.
/// * Android: a full-width Material 3 navigation bar
///   ([ZamPlatformMetrics.navigationBarHeight] tall) with a pill indicator in
///   a soft tint of the accent behind the active icon.
///
/// The active destination shows in the accent and in SemiBold on both, at
/// 4.5:1 on the iOS capsule and its highlight and on the Android bar, so
/// the selection never rests on the highlight or the indicator alone. The
/// highlight and the indicator move in under 300 ms, and at once when the
/// platform asks to reduce motion.
///
/// Labels stay on one line. They follow the system text size up to 1.3, and
/// only as far as the label still fits its slot, never below the default
/// size, where a label that still does not fit ends in an ellipsis. A long
/// press or a hover shows the full label at the full text size.
///
/// Place it in [ZamScaffold.bottomBar], which hands it the bottom padding.
class ZamNavigationBar extends StatelessWidget {
  /// Creates a [ZamNavigationBar].
  const ZamNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  }) : assert(
         destinations.length >= 2,
         'ZamNavigationBar needs at least two destinations.',
       ),
       assert(
         selectedIndex >= 0 && selectedIndex < destinations.length,
         'selectedIndex must point at one of the destinations.',
       );

  /// The destinations, in display order.
  final List<ZamNavigationDestination> destinations;

  /// The index of the active destination.
  final int selectedIndex;

  /// Called with the index of a destination the user selects, including the
  /// active one.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final duration = MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? Duration.zero
        : ZamDurationToken.medium1.duration;
    final row = Row(
      children: [
        for (var index = 0; index < destinations.length; index++)
          Expanded(
            child: _ZamNavigationItem(
              destination: destinations[index],
              selected: index == selectedIndex,
              onTap: () => onSelected(index),
              duration: duration,
            ),
          ),
      ],
    );
    return switch (theme.platform) {
      ZamPlatform.ios => _capsule(context, row, duration),
      ZamPlatform.android => _bar(context, row),
    };
  }

  Widget _capsule(BuildContext context, Widget row, Duration duration) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final safeArea = MediaQuery.paddingOf(context);
    final margin = theme.spacing.md;
    final shape = theme.radius.pill;
    final count = destinations.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        math.max(safeArea.left, margin),
        0,
        math.max(safeArea.right, margin),
        margin,
      ),
      // The shadow is drawn only outside the capsule, as iOS draws its tab
      // bar's, so it never shows through the translucent fill and darkens
      // what the labels sit on.
      child: CustomPaint(
        painter: _ZamOuterShadowPainter(
          shadows: theme.shadows.nav(palette.brightness),
          borderRadius: shape,
          textDirection: Directionality.of(context),
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _kIosCapsuleBlur,
              sigmaY: _kIosCapsuleBlur,
            ),
            child: DecoratedBox(
              key: const ValueKey<String>('zam-navigation-surface'),
              decoration: BoxDecoration(
                // Translucent enough for the blurred page to show through,
                // opaque enough to keep the labels readable over it.
                color: theme.opacities.apply(
                  palette.card,
                  theme.opacities.high,
                ),
                borderRadius: shape,
                border: Border.all(
                  color: palette.border,
                  width: theme.strokes.hairline,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_kIosCapsuleInset),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedAlign(
                        alignment: AlignmentDirectional(
                          -1 + 2 * selectedIndex / (count - 1),
                          0,
                        ),
                        duration: duration,
                        curve: ZamCurveToken.emphasizedDecelerated.curve,
                        child: FractionallySizedBox(
                          widthFactor: 1 / count,
                          heightFactor: 1,
                          child: DecoratedBox(
                            key: const ValueKey<String>(
                              'zam-navigation-highlight',
                            ),
                            decoration: BoxDecoration(
                              color: theme.opacities.apply(
                                palette.foreground,
                                theme.opacities.pressed,
                              ),
                              borderRadius: shape,
                            ),
                          ),
                        ),
                      ),
                    ),
                    row,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, Widget row) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final safeArea = MediaQuery.paddingOf(context);
    return DecoratedBox(
      key: const ValueKey<String>('zam-navigation-surface'),
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(
          top: BorderSide(color: palette.border, width: theme.strokes.hairline),
        ),
      ),
      // The surface runs under the system navigation, and the destinations
      // sit above it.
      child: Padding(
        padding: EdgeInsets.only(
          left: safeArea.left,
          right: safeArea.right,
          bottom: safeArea.bottom,
        ),
        child: row,
      ),
    );
  }
}

/// Paints [shadows] around a box with [borderRadius], clipped away from the
/// box itself, so a translucent box above it shows none of them.
class _ZamOuterShadowPainter extends CustomPainter {
  const _ZamOuterShadowPainter({
    required this.shadows,
    required this.borderRadius,
    required this.textDirection,
  });

  final List<BoxShadow> shadows;
  final BorderRadiusGeometry borderRadius;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty) return;
    final rect = Offset.zero & size;
    final radius = borderRadius.resolve(textDirection);
    // As far as any shadow reaches, so the clip keeps all of it.
    final reach = shadows.fold<double>(
      0,
      (reach, shadow) => math.max(
        reach,
        shadow.offset.distance +
            shadow.spreadRadius.abs() +
            shadow.blurRadius * 2,
      ),
    );
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(reach))
          ..addRRect(radius.toRRect(rect)),
      );
    // BoxDecoration's shadow geometry: the box moved by the offset and
    // grown by the spread, on the same radius.
    for (final shadow in shadows) {
      canvas.drawRRect(
        radius.toRRect(
          rect.shift(shadow.offset).inflate(shadow.spreadRadius),
        ),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  // Hits go to the capsule alone, so a tap beside its rounded corners
  // reaches the content under the floating bar.
  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ZamOuterShadowPainter oldDelegate) =>
      !listEquals(oldDelegate.shadows, shadows) ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.textDirection != textDirection;
}

/// The accent on the iOS capsule, moved to keep 4.5:1 both on the capsule
/// and on the highlight, which is lighter than the capsule in dark mode and
/// darker in light mode. The label sits on the bare capsule while the
/// highlight slides. The capsule's translucent card is taken over the page
/// background.
///
/// Each blend is taken as the 8-bit color the screen holds, as the accent
/// already is, so the ratio holds on the drawn pixels and not only on the
/// exact blend, which can sit a fraction of a step lighter or darker.
Color _onCapsule(ZamThemeData theme, ZamPalette palette) {
  final opacities = theme.opacities;
  Color drawn(Color color) => Color(color.toARGB32());
  final capsule = drawn(
    Color.alphaBlend(
      opacities.apply(palette.card, opacities.high),
      palette.background,
    ),
  );
  final highlight = drawn(
    Color.alphaBlend(
      opacities.apply(palette.foreground, opacities.pressed),
      capsule,
    ),
  );
  return ZamOklchColor.withContrast(
    palette.primaryText,
    surfaces: [capsule, highlight],
    minContrast: 4.5,
  );
}

class _ZamNavigationItem extends StatelessWidget {
  const _ZamNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.duration,
  });

  final ZamNavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final metrics = theme.metrics;
    final palette = context.zamPalette;
    final ios = theme.platform == ZamPlatform.ios;
    final color = selected
        ? (ios ? _onCapsule(theme, palette) : palette.primaryText)
        : palette.mutedForeground;

    var icon = IconTheme.merge(
      data: IconThemeData(color: color, size: metrics.navigationBarIconSize),
      child: selected
          ? destination.selectedIcon ?? destination.icon
          : destination.icon,
    );
    if (!ios) {
      icon = SizedBox.fromSize(
        size: _kAndroidIndicatorSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: selected ? 1 : 0),
                duration: duration,
                curve: ZamCurveToken.emphasizedDecelerated.curve,
                builder: (context, t, child) => Opacity(
                  opacity: t.clamp(0, 1),
                  child: Transform.scale(
                    scaleX:
                        _kAndroidIndicatorStartScale +
                        (1 - _kAndroidIndicatorStartScale) * t,
                    scaleY: 1,
                    child: child,
                  ),
                ),
                child: DecoratedBox(
                  key: const ValueKey<String>('zam-navigation-indicator'),
                  decoration: BoxDecoration(
                    color: theme.opacities.apply(
                      palette.primary,
                      theme.opacities.softTint,
                    ),
                    borderRadius: theme.radius.pill,
                  ),
                ),
              ),
            ),
            icon,
          ],
        ),
      );
    }

    // The label shrinks to fit its slot before it ends in an ellipsis. The
    // tooltip shows it at the full text size.
    final label = _ZamWholeWords(
      maxTextScale: _kLabelMaxTextScale,
      child: Text(
        destination.label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: theme.typography
            .caption(context, color: color)
            .copyWith(
              fontWeight: selected
                  ? ZamTypographyTokens.semibold
                  : ZamTypographyTokens.regular,
            ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: ZamTooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: ZamPressable(
          onTap: onTap,
          radius: theme.radius.pill,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: metrics.minTapTarget,
              minHeight: metrics.navigationBarHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  SizedBox(height: ios ? _kIosLabelGap : _kAndroidLabelGap),
                  label,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
