import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:system_design/system_design.dart';

import 'core/bootstrap/app_bootstrap.dart';
import 'core/bootstrap/app_startup_failure.dart';
import 'core/config/app_env.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_screen_util.dart';
import 'core/widgets/splash_screen.dart';
import 'core/widgets/startup_error_screen.dart';
import 'features/app_config/presentation/widgets/error_notice_gate.dart';
import 'features/app_config/presentation/widgets/force_update_gate.dart';
import 'features/app_config/providers.dart';
import 'features/more/presentation/controllers/app_locale_controller.dart';
import 'features/more/presentation/controllers/theme_mode_controller.dart';
import 'features/notifications/providers.dart';
import 'features/workspace/presentation/widgets/guest_drain_gate.dart';
import 'l10n/gen/app_localizations.dart';

/// The app widget.
///
/// **[AppScreenUtil] sits above `MaterialApp` and is not optional.** Every
/// dimension in the design system resolves through `SDSpacingConstant`, whose
/// getters call screenutil at *runtime* — so without it in the tree, the
/// first `SDSpacingConstant.w16` a widget reads throws. It also carries the
/// clamp that stops a tablet scaling every token; that widget's own doc has
/// the rest.
class ResellerStudioApp extends ConsumerWidget {
  const ResellerStudioApp({super.key});

  /// The locales a build offers (hard rule 7), English first so a device in
  /// any other language falls back to it.
  ///
  /// **Written out, not [AppLocalizations.supportedLocales]:** an ARB dropped
  /// into the folder must not ship on its own. A locale is added here, to
  /// `CFBundleLocalizations` in `ios/Runner/Info.plist`, and to the test that
  /// pins both, in the same change.
  static const List<Locale> shippingLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
    Locale('pt'),
    Locale('zh'),
    Locale('vi'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppStartupFailure? failure = AppBootstrap.startupFailure;

    // Read before anything is watched. The router's own providers reach for
    // the SDK that just failed, so building it would trade one screen the
    // seller can read for an exception they cannot.
    if (failure != null) return _StartupErrorApp(failure: failure);

    final GoRouter router = ref.watch(routerProvider);
    final PackageInfo? packageInfo = ref.watch(packageInfoProvider).value;

    // Watched, not read: a controller nothing watches is one Riverpod never
    // builds, and this device would never register for pushes. It rebuilds
    // itself on sign-in and sign-out, which is exactly when registration
    // has to change.
    ref.watch(pushControllerProvider);

    return AppScreenUtil(
      builder: (BuildContext context) {
        return SDDevWrapper(
          envName: AppEnv.flavor.name,
          buildName: packageInfo?.version ?? '',
          buildNumber: packageInfo?.buildNumber ?? '',
          // The flavour, never `kDebugMode`: a TestFlight build of the dev
          // flavour is a release binary and is the one nobody can otherwise
          // tell apart from the real app in a screenshot.
          visible: !AppEnv.flavor.isProd,
          child: MaterialApp.router(
            routerConfig: router,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context).appTitle,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            // Settings owns this now (plan §25). Device-local, so it is read from
            // preferences rather than from the account — see `ThemeModeController`.
            themeMode: ref.watch(themeModeProvider),
            localizationsDelegates: const <LocalizationsDelegate<Object>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: shippingLocales,
            // Null follows the device; Settings can pin one (`AppLocaleController`).
            locale: ref.watch(appLocaleProvider),
            builder: (BuildContext context, Widget? child) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                // Covers the routes with no app bar — splash, login, a
                // full-screen sheet — which would otherwise keep whatever the
                // platform last set. Same derivation the app bar theme uses, so
                // there is still one place the style is decided, and it unwinds
                // with the route rather than leaking like `SystemChrome` does.
                value: AppTheme.statusBarStyle(Theme.of(context).brightness),
                // The splash is outermost: it runs the fresh-install wipe,
                // and that must finish before `ForceUpdateGate` reads
                // `app_config` — that read starts the Firestore client the
                // wipe has to terminate.
                child: SplashScreen(
                  // Above the update gate, not below it: a notice replaces
                  // the app, and an update sheet over a replaced app has
                  // nothing to open onto.
                  child: ErrorNoticeGate(
                    // Above every route rather than on one: a build too old to
                    // run is about the binary, so the sheet is raised over
                    // whatever the seller was looking at.
                    child: ForceUpdateGate(
                      // Innermost of the gates, and above every route rather
                      // than inside the shell: a seller who signs in with
                      // records on the device may land on workspace setup
                      // before the shell exists, and that is exactly the
                      // moment the drain has to be able to fire
                      // (`docs/rules/GUEST_MODE.md`).
                      child: GuestDrainGate(
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// The whole app when it could not start: the same theme and the same strings,
/// with [StartupErrorScreen] where the router would be.
///
/// **A separate `MaterialApp`, not a route.** The router is the thing that
/// cannot be built here, and the theme and the locales still have to be, so
/// this is the shortest path from `runApp` to a sentence the seller can read.
/// `themeMode` is deliberately not read: preferences are themselves a startup
/// step, so this screen follows the device rather than a value that may never
/// have loaded.
class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.failure});

  final AppStartupFailure failure;

  @override
  Widget build(BuildContext context) {
    return AppScreenUtil(
      builder: (BuildContext context) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ResellerStudioApp.shippingLocales,
          home: StartupErrorScreen(failure: failure),
        );
      },
    );
  }
}
