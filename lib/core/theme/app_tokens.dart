import 'package:flutter/material.dart';

/// Spacing tokens aligned to the 4px Kaizen Auto base grid.
abstract final class AppSpacing {
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 20;
  static const double section = 24;
  static const double pageMargin = 16;
}

/// Corner radius tokens matching Material 3 industrial geometry.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;

  static final BorderRadius cardSm = BorderRadius.circular(sm);
  static final BorderRadius cardMd = BorderRadius.circular(md);
  static final BorderRadius cardLg = BorderRadius.circular(lg);
  static final BorderRadius cardXl = BorderRadius.circular(xl);
  static final BorderRadius pill = BorderRadius.circular(full);
}

/// Motion duration and easing curve tokens.
abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 100);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 150);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
