import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shad/shad.dart';
import 'package:zam_ui/zam_ui.dart';

import '../../helpers/helpers.dart';

void main() {
  group('ZamSpacingTokens', () {
    for (final step in [4.0, 5.0, 2.5]) {
      test('named steps equal shad at step $step', () {
        final zam = ZamSpacingTokens(step: step);
        final shad = ShadSpacing(step: step);

        expect(zam.xs, shad.xs);
        expect(zam.sm, shad.sm);
        expect(zam.md, shad.md);
        expect(zam.lg, shad.lg);
        expect(zam.xl, shad.xl);
        expect(zam(3), shad(3));
        expect(zam(0.5), shad(0.5));
      });
    }

    test('toShadThemeData passes the step to shad', () {
      final theme = testTheme.copyWith(
        spacing: const ZamSpacingTokens(step: 5),
      );

      expect(theme.toShadThemeData(Brightness.light).spacing.step, 5);
    });

    test('changing the step scales insets and sizes', () {
      const base = ZamSpacingTokens();
      const doubled = ZamSpacingTokens(step: 8);

      expect(const ZamInsetsTokens(doubled).screen.left, 32);
      expect(const ZamInsetsTokens(base).screen.left, 16);
      expect(const ZamSizeTokens(doubled).iconSm, 32);
      expect(const ZamSizeTokens(base).iconSm, 16);
    });

    test('keeps the tap target at 44 at any step', () {
      for (final step in [2.0, 4.0, 8.0]) {
        final sizes = ZamSizeTokens(ZamSpacingTokens(step: step));
        expect(sizes.minTapTarget, 44);
        expect(sizes.buttonSmallHeight, 44);
      }
    });

    test('compares by step', () {
      final four = ZamSpacingTokens(step: [4.0].first);
      expect(const ZamSpacingTokens(), four);
      expect(const ZamSpacingTokens().hashCode, four.hashCode);
      expect(const ZamSpacingTokens(), isNot(const ZamSpacingTokens(step: 5)));
    });
  });
}
