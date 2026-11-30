part of '../main.dart';

/// Example home page showcasing the shell, presets and component primitives,
/// with a navigation bar between the home and lists tabs.
class ExampleHome extends StatefulWidget {
  /// Creates an [ExampleHome] widget.
  const ExampleHome({
    required this.presetName,
    required this.themeMode,
    required this.onTogglePreset,
    required this.onCycleThemeMode,
    super.key,
  });

  /// Name of the active brand preset.
  final String presetName;

  /// The theme mode the app currently uses.
  final ZamThemeMode themeMode;

  /// Callback executed when toggling preset.
  final VoidCallback onTogglePreset;

  /// Callback executed when cycling the theme mode.
  final VoidCallback onCycleThemeMode;

  @override
  State<ExampleHome> createState() => _ExampleHomeState();
}

class _ExampleHomeState extends State<ExampleHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return ZamScaffold(
      body: switch (_tab) {
        0 => _home(context),
        _ => const _ExampleLists(),
      },
      bottomBar: ZamNavigationBar(
        selectedIndex: _tab,
        onSelected: (index) => setState(() => _tab = index),
        destinations: const [
          ZamNavigationDestination(icon: Icon(infoIcon), label: 'Home'),
          ZamNavigationDestination(icon: Icon(successIcon), label: 'Lists'),
        ],
      ),
    );
  }

  Widget _home(BuildContext context) {
    final theme = context.zam;
    final widget = this.widget;

    return ZamScreen(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZamScreenHeader(
            title: 'zam_ui',
            subtitle: widget.presetName,
            trailing: ZamTooltip(
              message: 'About zam_ui',
              child: ZamIconButton(
                icon: Icon(context.zamIcons.info),
                semanticLabel: 'About zam_ui',
                onPressed: () => ZamToast.show(
                  context,
                  title: 'App-owned identity',
                  description: const Text(
                    'Colors, fonts, and icons come from the app.',
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: theme.insets.screen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZamSurface(
                  withShadow: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _CardTitle(
                        title: 'Shared primitives',
                        subtitle: 'The same widgets adapt to each app preset.',
                      ),
                      SizedBox(height: theme.spacing.md),
                      Row(
                        children: [
                          const Expanded(
                            child: ZamStatTile(label: 'TOKENS', value: '12'),
                          ),
                          SizedBox(width: theme.spacing(3)),
                          const Expanded(
                            child: ZamStatTile(label: 'PRESETS', value: '2'),
                          ),
                        ],
                      ),
                      SizedBox(height: theme.spacing.md),
                      Wrap(
                        spacing: theme.spacing.sm,
                        runSpacing: theme.spacing.sm,
                        children: [
                          ZamFilterPill(
                            label: 'Color',
                            selected: true,
                            onTap: () {},
                          ),
                          ZamFilterPill(
                            label: 'Type',
                            selected: false,
                            onTap: () {},
                          ),
                          ZamFilterPill(
                            label: 'Motion',
                            selected: false,
                            onTap: () {},
                          ),
                        ],
                      ),
                      SizedBox(height: theme.spacing.md),
                      ZamButton(
                        label: 'Switch preset',
                        isExpanded: true,
                        onPressed: widget.onTogglePreset,
                      ),
                      SizedBox(height: theme.spacing.sm),
                      ZamButton(
                        label: 'Theme mode: ${widget.themeMode.name}',
                        variant: ZamButtonVariant.outline,
                        isExpanded: true,
                        onPressed: widget.onCycleThemeMode,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: theme.spacing.md),
                ZamSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _CardTitle(
                        title: 'Overlays',
                        subtitle:
                            'Dialogs, sheets and toasts need no Material.',
                      ),
                      SizedBox(height: theme.spacing.md),
                      ZamButton(
                        label: 'Show dialog',
                        variant: ZamButtonVariant.secondary,
                        isExpanded: true,
                        onPressed: () => _showExampleDialog(context),
                      ),
                      SizedBox(height: theme.spacing.sm),
                      ZamButton(
                        label: 'Show sheet',
                        variant: ZamButtonVariant.secondary,
                        isExpanded: true,
                        onPressed: () => _showExampleSheet(context),
                      ),
                      SizedBox(height: theme.spacing.sm),
                      ZamButton(
                        label: 'Show custom toast',
                        variant: ZamButtonVariant.secondary,
                        isExpanded: true,
                        onPressed: () => _showExampleToast(context),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: theme.spacing.md),
                ZamSurface(
                  child: ZamListTile(
                    title: 'Controls and text',
                    subtitle: 'Opens a page with a platform route.',
                    leading: Icon(context.zamIcons.chevronRight),
                    semanticLabel: 'Open controls and text',
                    onTap: () => Navigator.of(context).push(
                      ZamPageRoute<void>(
                        builder: (_) => const ExampleControls(),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: theme.spacing.md),
                ZamEmptyState(
                  icon: context.zamIcons.success,
                  title: 'Ready for app migration',
                  message:
                      'Start with tokens and low-risk primitives before broader '
                      'UI replacement.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card's title and subtitle, in the headline and subhead roles.
class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final typography = theme.typography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: typography.headline(context)),
        ),
        SizedBox(height: theme.spacing.xs),
        Text(
          subtitle,
          style: typography.subhead(
            context,
            color: context.zamPalette.mutedForeground,
          ),
        ),
      ],
    );
  }
}

/// The lists tab: grouped rows under section headers.
class _ExampleLists extends StatefulWidget {
  const _ExampleLists();

  @override
  State<_ExampleLists> createState() => _ExampleListsState();
}

class _ExampleListsState extends State<_ExampleLists> {
  bool _summary = true;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final icons = context.zamIcons;

    return ZamScreen(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ZamScreenHeader(title: 'Lists'),
          Padding(
            padding: theme.insets.screen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ZamSectionHeader(title: 'Account'),
                ZamListGroup(
                  children: [
                    ZamListTile(
                      title: 'Profile',
                      subtitle: 'Name, photo and email',
                      leading: Icon(icons.info),
                      semanticLabel: 'Open profile',
                      onTap: () {},
                    ),
                    ZamListTile(
                      title: 'Daily summary',
                      leading: Icon(icons.success),
                      trailing: ZamSwitch(
                        value: _summary,
                        semanticLabel: 'Daily summary',
                        onChanged: (value) => setState(() => _summary = value),
                      ),
                    ),
                    ZamListTile(
                      title: 'Language',
                      leading: Icon(icons.warning),
                      trailing: const Text('English'),
                      semanticLabel: 'Change language',
                      onTap: () {},
                    ),
                  ],
                ),
                const ZamSectionHeader(title: 'Rows'),
                ZamListGroup(
                  children: [
                    for (var i = 1; i <= 12; i++)
                      ZamListTile(
                        title: 'Row $i',
                        semanticLabel: 'Open row $i',
                        onTap: () {},
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
