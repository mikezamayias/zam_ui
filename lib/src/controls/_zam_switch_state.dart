part of '../controls.dart';

// The switch geometry per platform. Thumb centres sit half the track height
// in from each end. Sources, in the Flutter 3.50 SDK at
// packages/flutter/lib/src:
// * iOS: cupertino/switch.dart _kTrackWidth 51, _kTrackHeight 31 and
//   _kThumbExtensionFactor 7. The thumb sizes follow Healpen's switch: 27
//   on and 4 smaller off, inside a 1.5 edge.
// * Android: material/switch.dart _SwitchConfigM3 switchWidth 52, track
//   height 32, activeThumbRadius 12, inactiveThumbRadius 8,
//   pressedThumbRadius 14 and trackOutlineWidth 2.
// The state layer is ZamPlatformMetrics.stateLayerSize. The rest only the
// switch uses, so it stays here.
typedef _ZamSwitchGeometry = ({
  Size track,
  double edge,
  double onThumb,
  double offThumb,
  double pressedThumbGrowth,
});

_ZamSwitchGeometry _zamSwitchGeometry(ZamPlatform platform) =>
    switch (platform) {
      ZamPlatform.ios => (
        track: const Size(51, 31),
        edge: 1.5,
        onThumb: 27,
        offThumb: 23,
        pressedThumbGrowth: 7,
      ),
      ZamPlatform.android => (
        track: const Size(52, 32),
        edge: 2,
        onThumb: 24,
        offThumb: 16,
        pressedThumbGrowth: 4,
      ),
    };

class _ZamSwitchState extends State<ZamSwitch> with TickerProviderStateMixin {
  // 0 is off and 1 is on. A drag moves it directly.
  late final AnimationController _position = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  // 0 at rest and 1 while pressed.
  late final AnimationController _press = AnimationController(vsync: this);
  bool _focused = false;
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  Duration get _duration =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : ZamDurationToken.short4.duration;

  @override
  void didUpdateWidget(ZamSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_dragging) _settle();
    if (!_enabled) {
      _focused = false;
      _press.value = 0;
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _press.dispose();
    super.dispose();
  }

  void _settle() => _animate(_position, widget.value ? 1 : 0);

  void _setPressed(bool pressed) {
    if (_enabled) _animate(_press, pressed ? 1 : 0);
  }

  // Runs toward target over the share of the duration the distance left
  // takes, so a repeated request does not restart the full duration.
  void _animate(AnimationController controller, double target) {
    controller
      ..duration = _duration
      ..animateTo(target, curve: ZamCurveToken.standard.curve);
  }

  void _toggle() => widget.onChanged?.call(!widget.value);

  double _travel(_ZamSwitchGeometry geometry) =>
      geometry.track.width - geometry.track.height;

  void _onDragStart(DragStartDetails details) {
    _dragging = true;
    _setPressed(true);
  }

  void _onDragUpdate(DragUpdateDetails details, _ZamSwitchGeometry geometry) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final delta = details.primaryDelta! / _travel(geometry);
    _position.value += rtl ? -delta : delta;
  }

  void _onDragEnd() {
    _dragging = false;
    _setPressed(false);
    final on = _position.value >= 0.5;
    if (on != widget.value) {
      widget.onChanged?.call(on);
    }
    // The parent may keep the old value, so the thumb returns to it unless
    // a new value arrives this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dragging) _settle();
    });
  }

  // A cancelled drag commits nothing and returns the thumb to the value.
  void _onDragCancel() {
    _dragging = false;
    _setPressed(false);
    _settle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final metrics = theme.metrics;
    final geometry = _zamSwitchGeometry(theme.platform);
    final enabled = _enabled;
    final ios = theme.platform == ZamPlatform.ios;
    // iOS: the thumb is always white with a soft shadow, a platform trait
    // (cupertino/switch.dart thumbColor CupertinoColors.white).
    // Android: black or white, whichever reads best on the track, at least
    // 4.5:1, and the off thumb in the control neutral.
    final onTrack = ios ? _iosOnTrack(theme, palette) : palette.primaryControl;
    final onThumb = ios
        ? theme.colors.white
        : ZamColorUtils.readableOn(palette.primaryControl);
    final offThumb = ios ? theme.colors.white : palette.mutedControl;

    final painted = CustomPaint(
      size: geometry.track,
      painter: _ZamSwitchPainter(
        position: _position,
        press: _press,
        geometry: geometry,
        stateLayerSize: metrics.stateLayerSize,
        textDirection: Directionality.of(context),
        offTrack: palette.muted,
        offEdge: palette.mutedControl,
        onTrack: onTrack,
        onThumb: onThumb,
        offThumb: offThumb,
        thumbShadows: ios ? theme.shadows.switchThumb : const <BoxShadow>[],
        stateLayer: theme.opacities.apply(
          palette.foreground,
          metrics.pressedLayerOpacity,
        ),
        focusRing: _focused ? palette.ring : null,
        focusRingWidth: theme.strokes.focusRing,
      ),
    );

    return Semantics(
      toggled: widget.value,
      label: widget.semanticLabel,
      enabled: enabled,
      focusable: enabled,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: widget.focusNode,
          mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _toggle();
                return null;
              },
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) {
                _toggle();
                return null;
              },
            ),
          },
          child: ZamTapTarget(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? _toggle : null,
              onTapDown: enabled ? (_) => _setPressed(true) : null,
              onTapUp: enabled ? (_) => _setPressed(false) : null,
              onTapCancel: enabled && !_dragging
                  ? () => _setPressed(false)
                  : null,
              onHorizontalDragStart: enabled ? _onDragStart : null,
              onHorizontalDragUpdate: enabled
                  ? (details) => _onDragUpdate(details, geometry)
                  : null,
              onHorizontalDragEnd: enabled ? (_) => _onDragEnd() : null,
              onHorizontalDragCancel: enabled ? _onDragCancel : null,
              child: Opacity(
                opacity: enabled ? 1 : theme.opacities.disabled,
                child: painted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZamSwitchPainter extends CustomPainter {
  _ZamSwitchPainter({
    required this.position,
    required this.press,
    required this.geometry,
    required this.stateLayerSize,
    required this.textDirection,
    required this.offTrack,
    required this.offEdge,
    required this.onTrack,
    required this.onThumb,
    required this.offThumb,
    required this.thumbShadows,
    required this.stateLayer,
    required this.focusRing,
    required this.focusRingWidth,
  }) : super(repaint: Listenable.merge([position, press]));

  final Animation<double> position;
  final Animation<double> press;
  final _ZamSwitchGeometry geometry;
  final double stateLayerSize;
  final TextDirection textDirection;
  final Color offTrack;
  final Color offEdge;
  final Color onTrack;
  final Color onThumb;
  final Color offThumb;
  final List<BoxShadow> thumbShadows;
  final Color stateLayer;
  final Color? focusRing;
  final double focusRingWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final t = position.value.clamp(0.0, 1.0);
    final p = press.value;
    final track = Offset.zero & geometry.track;
    final radius = Radius.circular(track.height / 2);
    final trackShape = RRect.fromRectAndRadius(track, radius);

    canvas.drawRRect(
      trackShape,
      Paint()..color = Color.lerp(offTrack, onTrack, t)!,
    );
    final edge = geometry.edge;
    canvas.drawRRect(
      trackShape.deflate(edge / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edge
        ..color = Color.lerp(offEdge, onTrack, t)!,
    );

    // The thumb travels between centres half the track height in from each
    // end, and grows from the off size to the on size on the way.
    final start = track.height / 2;
    final end = track.width - track.height / 2;
    final along = textDirection == TextDirection.rtl ? 1 - t : t;
    final centre = Offset(start + (end - start) * along, track.height / 2);
    final diameter =
        geometry.offThumb + (geometry.onThumb - geometry.offThumb) * t;

    if (stateLayerSize > 0 && p > 0) {
      canvas.drawCircle(
        centre,
        stateLayerSize / 2,
        Paint()..color = stateLayer.withValues(alpha: stateLayer.a * p),
      );
    }

    // iOS stretches the thumb toward the middle while pressed. Android grows
    // it evenly.
    final growth = geometry.pressedThumbGrowth * p;
    final stretches = stateLayerSize == 0;
    final thumbWidth = diameter + growth;
    final thumbHeight = stretches ? diameter : diameter + growth;
    final shift = stretches ? growth / 2 * (1 - 2 * along) : 0.0;
    final thumb = Rect.fromCenter(
      center: centre.translate(shift, 0),
      width: thumbWidth,
      height: thumbHeight,
    );
    final thumbShape = RRect.fromRectAndRadius(
      thumb,
      Radius.circular(thumbHeight / 2),
    );
    for (final shadow in thumbShadows) {
      canvas.drawRRect(
        thumbShape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.drawRRect(
      thumbShape,
      Paint()..color = Color.lerp(offThumb, onThumb, t)!,
    );

    final ring = focusRing;
    if (ring != null) {
      // The ring floats a gap off the track, so on a checked track of the
      // same hue it still reads.
      final gap = focusRingWidth / 2 + 2;
      canvas.drawRRect(
        trackShape.inflate(gap),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = focusRingWidth
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_ZamSwitchPainter old) =>
      old.geometry != geometry ||
      old.stateLayerSize != stateLayerSize ||
      old.textDirection != textDirection ||
      old.offTrack != offTrack ||
      old.offEdge != offEdge ||
      old.onTrack != onTrack ||
      old.onThumb != onThumb ||
      old.offThumb != offThumb ||
      !listEquals(old.thumbShadows, thumbShadows) ||
      old.stateLayer != stateLayer ||
      old.focusRing != focusRing ||
      old.focusRingWidth != focusRingWidth ||
      old.position != position ||
      old.press != press;
}

/// The iOS on-track: the accent control color moved to reach 3:1 on the page
/// and the off-track, then darkened, where needed, until the white thumb
/// reaches 3:1 on it. A pale accent in a dark theme takes the second step,
/// which stays far enough from the dark surfaces to keep the first.
Color _iosOnTrack(ZamThemeData theme, ZamPalette palette) {
  final onSurfaces = ZamOklchColor.withContrast(
    palette.primaryControl,
    surfaces: [palette.background, palette.muted],
    minContrast: 3,
  );
  return ZamOklchColor.withContrast(
    onSurfaces,
    surfaces: [theme.colors.white],
    minContrast: 3,
  );
}
