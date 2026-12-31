import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop, largeDesktop }

abstract final class AppBreakpoints {
  static const double mobileMax = 767;
  static const double tabletMax = 1023;
  static const double desktopMax = 1599;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= mobileMax) return ScreenSize.mobile;
    if (width <= tabletMax) return ScreenSize.tablet;
    if (width <= desktopMax) return ScreenSize.desktop;
    return ScreenSize.largeDesktop;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenSize.mobile;

  static bool isTablet(BuildContext context) =>
      of(context) == ScreenSize.tablet;

  static bool isDesktop(BuildContext context) {
    final size = of(context);
    return size == ScreenSize.desktop || size == ScreenSize.largeDesktop;
  }

  /// Ancho máximo del contenido. `null` / infinito = ocupar todo el viewport
  /// (con padding lateral). Antes había tope 960–1400 que dejaba bandas vacías.
  static double maxContentWidth(BuildContext context) => double.infinity;

  static EdgeInsets horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= mobileMax) {
      return const EdgeInsets.symmetric(horizontal: 16);
    }
    if (width <= tabletMax) {
      return const EdgeInsets.symmetric(horizontal: 24);
    }
    if (width <= 1280) {
      return const EdgeInsets.symmetric(horizontal: 32);
    }
    if (width <= desktopMax) {
      return const EdgeInsets.symmetric(horizontal: 40);
    }
    return const EdgeInsets.symmetric(horizontal: 48);
  }

  static double sectionVerticalPadding(BuildContext context) {
    final size = of(context);
    return switch (size) {
      ScreenSize.mobile => 64,
      ScreenSize.tablet => 80,
      _ => 96,
    };
  }
}
