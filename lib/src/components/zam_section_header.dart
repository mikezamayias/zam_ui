part of '../components.dart';

// cupertino/list_section.dart _kInsetGroupedDefaultHeaderMargin top and
// bottom: the room above and below an inset group's header.
const EdgeInsets _kIosSectionHeaderPadding = EdgeInsets.only(
  top: 16,
  bottom: 6,
);

// No Flutter constant for the Material 3 list subheader. Its 16 above and 8
// below follow the 4 dp grid and the 8 dp vertical padding of an M3 list.
const EdgeInsets _kAndroidSectionHeaderPadding = EdgeInsets.only(
  top: 16,
  bottom: 8,
);

/// The header above a group of content, with an optional subtitle and
/// trailing widget, in the muted color.
///
/// It follows the platform of the theme ([ZamThemeData.platform]):
///
/// * iOS: a grouped-list section header in the footnote role, with the
///   spacing of an inset group's header.
/// * Android: a Material 3 list subheader in the label role, with the
///   spacing of a list subheader.
///
/// It adds no horizontal inset, so it lines up with the content edge its
/// parent sets.
class ZamSectionHeader extends StatelessWidget {
  /// Creates a [ZamSectionHeader].
  const ZamSectionHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.trailing,
  });

  /// Main section title.
  final String title;

  /// Optional section subtitle.
  final String? subtitle;

  /// Optional trailing action widget.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final typography = theme.typography;
    final muted = context.zamPalette.mutedForeground;
    final ios = theme.platform == ZamPlatform.ios;
    return Padding(
      padding: ios ? _kIosSectionHeaderPadding : _kAndroidSectionHeaderPadding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: _ZamWholeWords(
                    child: Text(
                      title,
                      style: ios
                          ? typography.footnote(context, color: muted)
                          : typography.label(context, color: muted),
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: theme.spacing(0.5)),
                  _ZamWholeWords(
                    child: Text(
                      subtitle!,
                      style: ios
                          ? typography.caption(context, color: muted)
                          : typography.footnote(context, color: muted),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: theme.spacing(3)),
            trailing!,
          ],
        ],
      ),
    );
  }
}
