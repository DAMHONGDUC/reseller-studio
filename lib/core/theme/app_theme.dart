import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_palette.dart';

/// The app's two `ThemeData`s, and the one place [AppPalette] is registered.
///
/// **Registering the extension is not optional.** Every kit widget resolves its
/// colours through `context.sdTheme`, which asserts when the extension is
/// missing, so a widget test pumps [light] or [dark], never a bare app.
///
/// The type scale is the kit's `SDTextStyle` under Material's names: a screen
/// reads `context.textTheme` and never names a size.
final class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppPalette.light);

  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  /// Liquid Glass from iOS 26, plain surfaces everywhere else.
  static final SDStyle _style = SDLook.detect(
    isIos: Platform.isIOS,
    osVersion: Platform.operatingSystemVersion,
  );

  /// The status bar style for a resolved theme brightness.
  ///
  /// **The two platform fields are inverted, and both are set every time.**
  /// `statusBarIconBrightness` (Android) describes the *icons*;
  /// `statusBarBrightness` (iOS) describes the *background behind them*. A
  /// style that names one field looks correct on the platform it was tested on
  /// and renders invisible icons on the other.
  ///
  /// Derived from [brightness] rather than written out as two constants that
  /// can disagree with the palette they are meant to match — and therefore not
  /// a `const`, because this app follows the system theme and a device
  /// switching to light mode would otherwise keep light icons on a light bar.
  ///
  /// `statusBarColor` is Android-only and stays transparent: iOS ignores it,
  /// so painting it reads as "fixed on Android, still broken on iOS". The
  /// navigation bar goes with it — the glass tab pill floats over an
  /// edge-to-edge body, so a painted system bar behind it is a band of dead
  /// colour.
  static SystemUiOverlayStyle statusBarStyle(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static ThemeData _build(Brightness brightness, AppPalette palette) =>
      ThemeData(
        brightness: brightness,
        colorScheme: ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          secondaryContainer: palette.accentSoft,
          surface: palette.surface,
          onSurface: palette.ink,
          error: palette.danger,
        ),
        scaffoldBackgroundColor: palette.background,
        appBarTheme: AppBarTheme(
          systemOverlayStyle: statusBarStyle(brightness),
        ),
        fontFamily: palette.fontFamily,
        textTheme: _text(palette),
        // A calm press: a faint wash, no ripple.
        splashFactory: NoSplash.splashFactory,
        highlightColor: palette.pressed,
        hoverColor: Colors.transparent,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        extensions: <ThemeExtension<dynamic>>[palette, SDLook(_style)],
      );

  static TextTheme _text(AppPalette palette) {
    // Material spaces its letters out; whatever inherits from it does not.
    TextStyle plain(TextStyle style) => style.copyWith(letterSpacing: 0);
    final TextStyle title = plain(SDTextStyle.title(palette));
    final TextStyle strong = plain(SDTextStyle.bodyStrong(palette));
    final TextStyle body = plain(SDTextStyle.body(palette));
    final TextStyle caption = plain(SDTextStyle.caption(palette));

    return TextTheme(
      headlineLarge: SDTextStyle.display(palette),
      headlineMedium: SDTextStyle.display(palette),
      headlineSmall: title,
      titleLarge: title,
      titleMedium: strong,
      titleSmall: strong,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: caption,
      labelLarge: strong,
      labelMedium: plain(SDTextStyle.captionStrong(palette))
          .copyWith(color: palette.ink),
      labelSmall: caption,
    );
  }
}
