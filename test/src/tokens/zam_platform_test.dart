import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

void main() {
  group('ZamPlatform', () {
    test('maps iOS and macOS to the iOS rules, the rest to Android', () {
      for (final platform in TargetPlatform.values) {
        expect(
          ZamPlatform.fromTargetPlatform(platform),
          switch (platform) {
            TargetPlatform.iOS || TargetPlatform.macOS => ZamPlatform.ios,
            _ => ZamPlatform.android,
          },
          reason: '$platform',
        );
      }
    });

    testWidgets(
      'current follows the target platform',
      (tester) async {
        expect(
          ZamPlatform.current,
          ZamPlatform.fromTargetPlatform(defaultTargetPlatform),
        );
      },
      variant: TargetPlatformVariant.all(),
    );
  });

  group('ZamThemeData.platform', () {
    testWidgets(
      'defaults to the current platform',
      (tester) async {
        late ZamPlatform scoped;
        await tester.pumpApp(
          Builder(
            builder: (context) {
              scoped = context.zam.platform;
              return const SizedBox();
            },
          ),
        );

        expect(testTheme.platformOverride, isNull);
        expect(scoped, ZamPlatform.current);
        expect(testTheme.metrics, ZamPlatformMetrics.of(ZamPlatform.current));
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    testWidgets(
      'an override wins over the target platform',
      (tester) async {
        for (final platform in ZamPlatform.values) {
          late ZamThemeData scoped;
          await tester.pumpApp(
            Builder(
              builder: (context) {
                scoped = context.zam;
                return const SizedBox();
              },
            ),
            theme: testTheme.copyWith(platform: platform),
          );

          expect(scoped.platform, platform);
          expect(scoped.metrics, ZamPlatformMetrics.of(platform));
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    test('takes part in copyWith and equality', () {
      final ios = testTheme.copyWith(platform: ZamPlatform.ios);

      expect(ios.platformOverride, ZamPlatform.ios);
      expect(ios.copyWith().platformOverride, ZamPlatform.ios);
      expect(ios, testTheme.copyWith(platform: ZamPlatform.ios));
      expect(
        ios.hashCode,
        testTheme.copyWith(platform: ZamPlatform.ios).hashCode,
      );
      expect(ios, isNot(testTheme));
      expect(ios, isNot(testTheme.copyWith(platform: ZamPlatform.android)));
    });

    test('binds the typography to the platform', () {
      final ios = testTheme.copyWith(platform: ZamPlatform.ios);
      final android = testTheme.copyWith(platform: ZamPlatform.android);

      expect(
        ios.typography,
        testTheme.typography.forPlatform(ZamPlatform.ios),
      );
      expect(
        ios.toShadThemeData(Brightness.light).textTheme.p.fontSize,
        17,
      );
      expect(
        android.toShadThemeData(Brightness.light).textTheme.p.fontSize,
        16,
      );
    });
  });
}
