import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zam_ui/zam_ui.dart';

void main() {
  group('ZamPlatformMetrics', () {
    test('of returns the set for each platform', () {
      for (final platform in ZamPlatform.values) {
        expect(ZamPlatformMetrics.of(platform).platform, platform);
      }
    });

    test('iOS follows the Human Interface Guidelines', () {
      const m = ZamPlatformMetrics.ios;
      expect(m.minTapTarget, 44);
      expect(m.listRowHeight, 44);
      expect(m.listRowWithSubtitleHeight, 48);
      expect(m.topBarHeight, 44);
      expect(m.largeTitleTopBarHeight, 96);
      expect(m.topBarIconSize, 32);
      expect(m.navigationBarHeight, 50);
      expect(m.navigationBarIconSize, 30);
      expect(m.buttonHeight, 44);
      expect(m.compactButtonHeight, 28);
      expect(m.fieldHeight, 44);
      expect(m.searchFieldHeight, 36);
      expect(m.dialogMinWidth, 270);
      expect(m.dialogMaxWidth, 270);
      expect(m.dialogRadius, 14);
      expect(m.dialogPadding, 20);
      expect(m.dialogActionHeight, 45);
      expect(m.sheetTopRadius, 12);
      expect(m.sheetHandleSize, const Size(36, 5));
      expect(m.sheetMaxWidth, double.infinity);
      expect(m.toastAlignment, Alignment.topCenter);
      expect(m.pageTransitionDuration, const Duration(milliseconds: 500));
      expect(m.pressedContentOpacity, 0.4);
      expect(m.pressedLayerOpacity, 0);
      expect(
        m.listRowPadding,
        const EdgeInsetsDirectional.only(start: 14, end: 14),
      );
      expect(m.compactButtonPadding, 12);
      expect(
        m.fieldPadding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
      expect(m.stateLayerSize, 0);
    });

    test('Android follows Material Design 3', () {
      const m = ZamPlatformMetrics.android;
      expect(m.minTapTarget, 48);
      expect(m.listRowHeight, 56);
      expect(m.listRowWithSubtitleHeight, 72);
      expect(m.topBarHeight, 64);
      expect(m.largeTitleTopBarHeight, 152);
      expect(m.topBarIconSize, 24);
      expect(m.navigationBarHeight, 80);
      expect(m.navigationBarIconSize, 24);
      expect(m.buttonHeight, 40);
      expect(m.compactButtonHeight, 32);
      expect(m.fieldHeight, 56);
      expect(m.searchFieldHeight, 56);
      expect(m.dialogMinWidth, 280);
      expect(m.dialogMaxWidth, 560);
      expect(m.dialogRadius, 28);
      expect(m.dialogPadding, 24);
      expect(m.dialogActionHeight, 40);
      expect(m.sheetTopRadius, 28);
      expect(m.sheetHandleSize, const Size(32, 4));
      expect(m.sheetMaxWidth, 640);
      expect(m.toastAlignment, Alignment.bottomCenter);
      expect(m.pageTransitionDuration, const Duration(milliseconds: 450));
      expect(m.pressedContentOpacity, 1);
      expect(m.pressedLayerOpacity, 0.1);
      expect(
        m.listRowPadding,
        const EdgeInsetsDirectional.only(start: 16, end: 24),
      );
      expect(m.compactButtonPadding, 16);
      expect(m.fieldPadding, const EdgeInsets.all(16));
      expect(m.stateLayerSize, 40);
    });
  });
}
