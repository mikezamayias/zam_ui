part of '../controls.dart';

/// An on and off switch, drawn in the palette's colors with the platform's
/// sizes.
///
/// The on and off states differ in shape as well as color, so the state
/// never rests on hue alone:
///
/// * On: a `primaryControl` track with a thumb in the color that reads best
///   on it. The iOS thumb stays white, so under the iOS rules the track
///   moves to reach 3:1 on the page and the off track, and the thumb 3:1 on
///   it.
/// * Off: a `muted` track with a `mutedControl` edge and a smaller thumb of
///   that color. The edge gives the track its 3:1 boundary.
///
/// The sizes follow the theme's platform:
///
/// * iOS: a 51 by 31 track, as a `CupertinoSwitch`, with a 27 thumb when
///   on and a 23 thumb when off. The thumb stretches while pressed.
/// * Android: a 52 by 32 track, as an M3 switch, with a 24 thumb when on
///   and a 16 thumb when off. A 40 state layer circles the thumb while
///   pressed.
///
/// Both sit in a hit area of at least the platform's minimum tap target. A
/// tap, Enter or Space toggles it, and so does a drag across the track past
/// its middle. The thumb slides in 200 ms and jumps when the platform asks
/// to reduce motion. A null [onChanged] disables the switch, which then
/// draws at the theme's `disabled` opacity.
///
/// Screen readers find a toggle with its on state, its enabled state and a
/// tap action. Without a [semanticLabel] those merge into the nearest
/// labelled ancestor, such as a list row.
class ZamSwitch extends StatefulWidget {
  /// Creates a [ZamSwitch].
  const ZamSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticLabel,
    this.focusNode,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when the user toggles the switch.
  ///
  /// A null callback disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Accessible name of the switch.
  final String? semanticLabel;

  /// Focus node for keyboard focus, or null to let the widget own one.
  final FocusNode? focusNode;

  @override
  State<ZamSwitch> createState() => _ZamSwitchState();
}
