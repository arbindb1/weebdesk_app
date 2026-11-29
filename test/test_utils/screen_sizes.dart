import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Logical screen sizes every screen must handle.
const Size kDesignSize = Size(390, 844);
const Size kSmallSize = Size(320, 568);

void setScreen(WidgetTester tester, Size logical, {double textScale = 1.0}) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = logical;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
