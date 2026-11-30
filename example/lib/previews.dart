// Widget previews are development preview markers for IDE tooling.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';
import 'package:zam_ui/zam_ui.dart';
import 'package:zam_ui_example/presets.dart';

Widget _themed(Widget child) {
  return ZamApp(
    theme: wellnessPreset.light,
    darkTheme: wellnessPreset.dark,
    home: ZamScaffold(body: Center(child: child)),
  );
}

// -- Buttons --

@Preview(name: 'Primary', group: 'Buttons')
Widget primaryButtonPreview() =>
    _themed(ZamButton(label: 'Label', onPressed: () {}));

@Preview(name: 'Secondary', group: 'Buttons')
Widget secondaryButtonPreview() => _themed(
  ZamButton(
    label: 'Label',
    variant: ZamButtonVariant.secondary,
    onPressed: () {},
  ),
);

@Preview(name: 'Outline', group: 'Buttons')
Widget outlineButtonPreview() => _themed(
  ZamButton(
    label: 'Label',
    variant: ZamButtonVariant.outline,
    onPressed: () {},
  ),
);

@Preview(name: 'Ghost', group: 'Buttons')
Widget ghostButtonPreview() => _themed(
  ZamButton(label: 'Label', variant: ZamButtonVariant.ghost, onPressed: () {}),
);

@Preview(name: 'Link', group: 'Buttons')
Widget linkButtonPreview() => _themed(
  ZamButton(label: 'Label', variant: ZamButtonVariant.link, onPressed: () {}),
);

@Preview(name: 'Icon Button', group: 'Buttons')
Widget iconButtonPreview() => _themed(
  ZamIconButton(
    icon: const Icon(infoIcon),
    semanticLabel: 'Add',
    onPressed: () {},
  ),
);

// -- Containers --

@Preview(name: 'Surface (Flat)', group: 'Containers')
Widget surfaceFlatPreview() =>
    _themed(const ZamSurface(child: Text('Surface content')));

@Preview(name: 'Surface (Elevated)', group: 'Containers')
Widget surfaceElevatedPreview() => _themed(
  const ZamSurface(withShadow: true, child: Text('Elevated surface')),
);

// -- Layout --

@Preview(name: 'Screen Header', group: 'Layout')
Widget screenHeaderPreview() => _themed(
  const ZamScreenHeader(title: 'Screen Title', subtitle: 'Optional subtitle'),
);

@Preview(name: 'Section Header', group: 'Layout')
Widget sectionHeaderPreview() =>
    _themed(const ZamSectionHeader(title: 'Section', subtitle: 'Description'));

// -- Data --

@Preview(name: 'Stat Tile', group: 'Data')
Widget statTilePreview() =>
    _themed(const ZamStatTile(label: 'USERS', value: '1,234'));

// -- Inputs --

@Preview(name: 'Filter Pill (Selected)', group: 'Inputs')
Widget filterPillSelectedPreview() =>
    _themed(ZamFilterPill(label: 'Active', selected: true, onTap: () {}));

@Preview(name: 'Filter Pill (Unselected)', group: 'Inputs')
Widget filterPillUnselectedPreview() =>
    _themed(ZamFilterPill(label: 'Active', selected: false, onTap: () {}));

// -- Feedback --

@Preview(name: 'Empty State', group: 'Feedback')
Widget emptyStatePreview() => _themed(
  const ZamEmptyState(
    icon: infoIcon,
    title: 'No items',
    message: 'There are no items to display.',
  ),
);

@Preview(name: 'Skeleton', group: 'Feedback', size: Size(300, 100))
Widget skeletonPreview() =>
    _themed(const ZamSkeleton(child: SizedBox.expand()));

@Preview(name: 'Toast Content', group: 'Feedback')
Widget toastContentPreview() => _themed(
  ZamToastContent(
    style: wellnessPreset.light.toastStyle(
      Brightness.light,
      ZamToastVariant.success,
    ),
    title: 'Success',
    description: const Text('Operation completed.'),
  ),
);

// -- Dividers --

@Preview(name: 'Horizontal Divider', group: 'Layout')
Widget dividerPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [Text('Above'), ZamDivider(), Text('Below')],
    ),
  ),
);

// -- List Tiles --

@Preview(name: 'List Tile', group: 'Data')
Widget listTilePreview() => _themed(
  const ZamListTile(
    title: 'Account Settings',
    subtitle: 'Manage your preferences',
    leading: Icon(infoIcon),
  ),
);

@Preview(name: 'List Tile (Tappable)', group: 'Data')
Widget listTileTappablePreview() => _themed(
  ZamListTile(
    title: 'Notifications',
    subtitle: 'Push and email alerts',
    leading: const Icon(warningIcon),
    semanticLabel: 'Notifications',
    onTap: () {},
  ),
);

@Preview(name: 'List Tile (With Divider)', group: 'Data')
Widget listTileDividerPreview() => _themed(
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ZamListTile(
        title: 'Privacy',
        leading: const Icon(successIcon),
        showDivider: true,
        semanticLabel: 'Privacy',
        onTap: () {},
      ),
      ZamListTile(
        title: 'Security',
        leading: const Icon(errorIcon),
        semanticLabel: 'Security',
        onTap: () {},
      ),
    ],
  ),
);

@Preview(name: 'List Group', group: 'Data')
Widget listGroupPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: ZamListGroup(
      children: [
        ZamListTile(
          title: 'Privacy',
          leading: const Icon(successIcon),
          semanticLabel: 'Privacy',
          onTap: () {},
        ),
        const ZamListTile(
          title: 'Language',
          leading: Icon(infoIcon),
          trailing: Text('English'),
        ),
        ZamListTile(
          title: 'Notifications',
          subtitle: 'Push and email alerts',
          semanticLabel: 'Notifications',
          onTap: () {},
        ),
      ],
    ),
  ),
);

// -- Search --

@Preview(name: 'Search Field', group: 'Inputs')
Widget searchFieldPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: const ZamSearchField(
      semanticsLabel: 'Search',
      clearSemanticsLabel: 'Clear search',
      placeholderText: 'Search tokens',
    ),
  ),
);

// -- Form Fields --

@Preview(name: 'Form Field', group: 'Inputs')
Widget formFieldPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: const ZamFormField(
      label: 'Email',
      description: 'We will never share your email.',
      child: ZamTextField(framed: true),
    ),
  ),
);

@Preview(name: 'Form Field (Required)', group: 'Inputs')
Widget formFieldRequiredPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: const ZamFormField(
      label: 'Password',
      isRequired: true,
      child: ZamTextField(framed: true),
    ),
  ),
);

@Preview(name: 'Form Field (Error)', group: 'Inputs')
Widget formFieldErrorPreview() => _themed(
  Padding(
    padding: wellnessPreset.light.insets.card,
    child: const ZamFormField(
      label: 'Email',
      isRequired: true,
      error: 'Please enter a valid email address.',
      child: ZamTextField(framed: true),
    ),
  ),
);
