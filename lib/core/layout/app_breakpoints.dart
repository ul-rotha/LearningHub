import 'package:flutter/material.dart';

/// Shared responsive layout breakpoints across the application.
///
/// - Mobile: `< 600px` (compact phone screens)
/// - Tablet: `600px .. < 1100px` (tablets & small laptops)
/// - Desktop: `>= 1100px` (desktop monitors & wide windows)
enum DeviceScreenType { mobile, tablet, desktop }

class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1100;

  /// Width threshold at which the POS screen shows a persistent side cart.
  static const double posSplitView = 840;

  static DeviceScreenType fromWidth(double width) {
    if (width >= desktop) return DeviceScreenType.desktop;
    if (width >= tablet) return DeviceScreenType.tablet;
    return DeviceScreenType.mobile;
  }

  static DeviceScreenType of(BuildContext context) {
    return fromWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isMobile(BuildContext context) =>
      of(context) == DeviceScreenType.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == DeviceScreenType.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == DeviceScreenType.desktop;

  /// Returns an appropriate horizontal grid column count for product catalogs.
  static int catalogColumnsForWidth(double availableWidth) {
    if (availableWidth >= 1000) return 6;
    if (availableWidth >= 700) return 3;
    return 2;
  }
}
