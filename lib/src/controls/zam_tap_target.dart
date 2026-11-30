part of '../controls.dart';

/// Gives [child] a hit area at least the platform's minimum tap target in
/// both directions, without changing how big [child] draws.
///
/// The minimum is [ZamPlatformMetrics.minTapTarget], 44 on iOS and 48 on
/// Android. [child] sits centred in the extra room, the way a Material
/// button pads a 40 tall button to a 48 hit area. A pointer anywhere in the
/// room lands on the nearest point of [child], so taps and drags that start
/// there both reach it. A child already larger than the minimum keeps its
/// own size.
///
/// It adds no semantics, so the child's node keeps the child's own rect.
class ZamTapTarget extends SingleChildRenderObjectWidget {
  /// Creates a [ZamTapTarget].
  const ZamTapTarget({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _ZamRenderTapTarget(context.zam.metrics.minTapTarget);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _ZamRenderTapTarget).minExtent =
        context.zam.metrics.minTapTarget;
  }
}

// After material/button_style_button.dart _RenderInputPadding.
class _ZamRenderTapTarget extends RenderShiftedBox {
  _ZamRenderTapTarget(this._minExtent) : super(null);

  double get minExtent => _minExtent;
  double _minExtent;
  set minExtent(double value) {
    if (_minExtent == value) return;
    _minExtent = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, _minExtent);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, _minExtent);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, _minExtent);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, _minExtent);

  Size _sizeFor(BoxConstraints constraints, Size childSize) =>
      constraints.constrain(
        Size(
          math.max(childSize.width, _minExtent),
          math.max(childSize.height, _minExtent),
        ),
      );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(Size.square(_minExtent));
    return _sizeFor(constraints, child.getDryLayout(constraints));
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final result = child.getDryBaseline(constraints, baseline);
    if (result == null) return null;
    final childSize = child.getDryLayout(constraints);
    final size = _sizeFor(constraints, childSize);
    return result + (size.height - childSize.height) / 2;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size.square(_minExtent));
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    // A pointer in the margin lands on the nearest point of the child. The
    // shift stays fixed for the whole gesture, so drags keep their deltas.
    final offset = (child.parentData! as BoxParentData).offset;
    final local = position - offset;
    final nearest = Offset(
      local.dx.clamp(0, child.size.width - _inside),
      local.dy.clamp(0, child.size.height - _inside),
    );
    return result.addWithPaintOffset(
      offset: position - nearest,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }

  // How far inside the child's far edges a clamped point sits, because a
  // box contains its left and top edges but not its right and bottom ones.
  static const double _inside = 0.01;
}
