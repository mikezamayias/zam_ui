part of '../components.dart';

/// Toast manager utility for displaying token-styled overlay notifications.
abstract final class ZamToast {
  /// Displays a toast notification with specified [variant], [title], and optional [description].
  ///
  /// The toast follows the platform rules of the theme
  /// ([ZamThemeData.platform]): on iOS a capsule slides down below the status
  /// bar, and on Android a snack bar slides up above the bottom safe area and
  /// above a [ZamScaffold.bottomBar].
  /// [alignment] defaults to [ZamPlatformMetrics.toastAlignment]. [action]
  /// sits at the trailing end. [duration] defaults to the theme's toast
  /// duration, four seconds.
  ///
  /// Screen readers hear the [title], followed by the [description] when it is
  /// a [Text].
  static void show(
    BuildContext context, {
    required String title,
    ZamToastVariant variant = ZamToastVariant.info,
    Widget? description,
    Widget? action,
    Duration? duration,
    Alignment? alignment,
  }) {
    final theme = context.zam;
    final effectiveAlignment = alignment ?? theme.metrics.toastAlignment;
    final style = theme.toastStyle(ShadTheme.of(context).brightness, variant);
    final descriptionText = description is Text ? description.data : null;
    _announce(
      context,
      [
        title,
        if (descriptionText != null && descriptionText.isNotEmpty)
          descriptionText,
      ].join('. '),
    );
    final toaster = ShadToaster.of(context);
    toaster.show(
      ShadToast(
        title: ZamToastContent(
          style: style,
          title: title,
          description: description,
          action: action,
        ),
        displayDuration:
            duration ??
            (variant == ZamToastVariant.progress
                ? theme.motion.progressToast
                : theme.motion.toastDefault),
        alignment: effectiveAlignment,
        offset: _bottomBarOffset(toaster, effectiveAlignment),
        animateIn: _effects(context, effectiveAlignment, entering: true),
        animateOut: _effects(context, effectiveAlignment, entering: false),
        closeIcon: const SizedBox.shrink(),
        padding: theme.insets.zero,
        border: ShadBorder.none,
        radius: theme.radius.zero,
        shadows: const [],
        backgroundColor: theme.colors.transparent,
      ),
    );
  }

  /// Displays [content] as a toast, with none of the kit's own toast styling.
  ///
  /// The toast has no padding, border, radius, shadow, background or close
  /// icon, so [content] draws all of it. Unstyled text in [content] uses the
  /// app's default text style.
  ///
  /// [alignment] places the toast and defaults to
  /// [ZamPlatformMetrics.toastAlignment], and [offset] moves it from that
  /// edge. By default it clears the safe area, and a bottom toast also
  /// clears a [ZamScaffold.bottomBar]. [constraints] limit its size.
  /// [duration] defaults to the theme's toast duration.
  ///
  /// Nothing is announced to screen readers unless [semanticLabel] is set, so
  /// pass the words the toast shows.
  static void showCustom(
    BuildContext context, {
    required Widget content,
    Duration? duration,
    Alignment? alignment,
    Offset? offset,
    BoxConstraints? constraints,
    String? semanticLabel,
  }) {
    final theme = context.zam;
    final effectiveAlignment = alignment ?? theme.metrics.toastAlignment;
    if (semanticLabel != null && semanticLabel.isNotEmpty) {
      _announce(context, semanticLabel);
    }
    final toaster = ShadToaster.of(context);
    toaster.show(
      ShadToast.raw(
        variant: ShadToastVariant.primary,
        title: content,
        displayDuration: duration ?? theme.motion.toastDefault,
        alignment: effectiveAlignment,
        animateIn: _effects(context, effectiveAlignment, entering: true),
        animateOut: _effects(context, effectiveAlignment, entering: false),
        offset: offset ?? _bottomBarOffset(toaster, effectiveAlignment),
        constraints: constraints,
        closeIcon: const SizedBox.shrink(),
        showCloseIconOnlyWhenHovered: false,
        padding: theme.insets.zero,
        actionPadding: theme.insets.zero,
        border: ShadBorder.none,
        radius: theme.radius.zero,
        shadows: const [],
        backgroundColor: theme.colors.transparent,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        titleStyle: DefaultTextStyle.of(context).style,
      ),
    );
  }

  /// Hides the toast that is on screen.
  ///
  /// The future completes when the exit animation ends.
  static Future<void> hide(BuildContext context) =>
      ShadToaster.of(context).hide();

  /// The offset that keeps a bottom toast 16 above the highest
  /// [ZamScaffold.bottomBar] on screen, or null for shad's default, 16 from
  /// the safe area.
  static Offset? _bottomBarOffset(ShadToasterState toaster, Alignment align) {
    if (align.y <= 0) return null;
    final area = toaster.context.findRenderObject();
    if (area is! RenderBox) return null;
    final clearance = zamBottomBarClearance(area);
    final safeArea = MediaQuery.paddingOf(toaster.context).bottom;
    if (clearance <= safeArea) return null;
    // shad's own edge gap.
    const gap = 16.0;
    return Offset(gap, clearance + gap);
  }

  /// How far a toast travels as it enters or leaves, as a share of the
  /// toast layer's height, which is the screen.
  static const double _travel = 0.1;

  /// The toast slides in from its edge and fades in, eased out, and leaves
  /// the same way, eased in. Under reduced motion it appears and leaves at
  /// once.
  ///
  /// Both directions take the same 250 milliseconds: the toaster restarts its
  /// controller when the duration changes, which would cancel the exit.
  static List<ShadAnimEffect<dynamic>> _effects(
    BuildContext context,
    Alignment alignment, {
    required bool entering,
  }) {
    final motion = context.zam.motion;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ZamDurationToken.medium1.duration;
    final curve = entering
        ? motion.emphasizedDecelerated.curve
        : motion.emphasizedAccelerated.curve;
    final away = Offset(0, alignment.y.sign * _travel);
    return [
      FadeEffect(
        begin: entering ? 0 : 1,
        end: entering ? 1 : 0,
        duration: duration,
        curve: curve,
      ),
      SlideEffect(
        begin: entering ? away : Offset.zero,
        end: entering ? Offset.zero : away,
        duration: duration,
        curve: curve,
      ),
    ];
  }

  /// Announces [message] to screen readers, which do not read the toast layer
  /// when a toast appears.
  static void _announce(BuildContext context, String message) {
    final view = View.maybeOf(context);
    if (view == null) return;
    SemanticsService.sendAnnouncement(
      view,
      message,
      Directionality.of(context),
    ).ignore();
  }
}
