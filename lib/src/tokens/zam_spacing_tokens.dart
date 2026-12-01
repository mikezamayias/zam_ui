part of '../tokens.dart';

// The numeric names stay for one release as deprecated getters, which is
// deliberate even in a breaking version, so apps can migrate one call at a time.

/// Spacing scale, the same scale as shad's [ShadSpacing].
///
/// [ZamThemeData] passes it to shad, so one [step] size drives both.
/// Every padding, gap and size in zam_ui is a number of steps.
@immutable
class ZamSpacingTokens {
  /// Creates a scale whose unit step is [step] logical pixels.
  const ZamSpacingTokens({this.step = 4});

  /// The size of one step on the scale.
  final double step;

  /// [steps] steps, in logical pixels. `spacing(6)` is 24 by default.
  double call(double steps) => step * steps;

  /// One step, 4px by default.
  double get xs => call(1);

  /// Two steps, 8px by default.
  double get sm => call(2);

  /// Four steps, 16px by default.
  double get md => call(4);

  /// Six steps, 24px by default.
  double get lg => call(6);

  /// Eight steps, 32px by default.
  double get xl => call(8);

  /// This scale as shad's [ShadSpacing].
  ShadSpacing toShadSpacing() => ShadSpacing(step: step);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ZamSpacingTokens && other.step == step);

  @override
  int get hashCode => step.hashCode;
}
