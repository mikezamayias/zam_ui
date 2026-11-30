part of '../shell.dart';

/// Marks a [ZamScaffold.bottomBar], so a bottom toast can stay above it.
///
/// A toast is shown by the toaster above the navigator, so it cannot see the
/// screen under it. Each mounted region registers itself, and
/// [zamBottomBarClearance] measures the highest one on screen.
class _ZamBottomBarRegion extends StatefulWidget {
  const _ZamBottomBarRegion({required this.child});

  final Widget child;

  static final Set<_ZamBottomBarRegionState> _mounted = {};

  @override
  State<_ZamBottomBarRegion> createState() => _ZamBottomBarRegionState();
}

class _ZamBottomBarRegionState extends State<_ZamBottomBarRegion> {
  // False while the route is covered by an opaque route, because the
  // navigator turns tickers off below it and the bar is not drawn.
  bool _onstage = true;

  @override
  void initState() {
    super.initState();
    _ZamBottomBarRegion._mounted.add(this);
  }

  @override
  void dispose() {
    _ZamBottomBarRegion._mounted.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _onstage = TickerMode.valuesOf(context).enabled;
    return widget.child;
  }
}

/// How far the top of the highest on-screen [ZamScaffold.bottomBar] sits
/// above the bottom of [area], or zero without one.
///
/// This is internal to zam_ui. `ZamToast` uses it to place a bottom toast.
double zamBottomBarClearance(RenderBox area) {
  if (!area.attached || !area.hasSize) return 0;
  final areaTop = area.localToGlobal(Offset.zero).dy;
  final areaBottom = areaTop + area.size.height;
  var clearance = 0.0;
  for (final region in _ZamBottomBarRegion._mounted) {
    if (!region._onstage) continue;
    final box = region.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) continue;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < areaTop || top > areaBottom) continue;
    clearance = math.max(clearance, areaBottom - top);
  }
  return clearance;
}
