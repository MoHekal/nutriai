import 'package:flutter/material.dart';

abstract class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: sm);

  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  static const double borderRadius = 12;
  static const double borderRadiusLarge = 16;
  static const double borderRadiusSmall = 8;
}
