import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:system_design/system_design.dart';

import '../constants/app_icon_constant.dart';
import '../constants/log_tag_constant.dart';
import '../extensions/context_extensions.dart';
import '../permissions/app_permission.dart';
import '../providers/system_permissions_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_padding.dart';
import '../theme/app_radius.dart';
import '../theme/app_theme_context.dart';
import '../utils/scanner_frame_utils.dart';
import 'permission_settings_sheet.dart';

/// The camera, the codes it finds, and nothing about what they mean.
///
/// In `core/widgets/` because two features scan: Inventory looks a code up
/// against its shelves, Sourcing looks it up against what the seller has sold
/// before. **What differs is the answer, never the camera** — the format list,
/// the first-hit guard and the torch are the same job twice.
///
/// **It stops on the first hit.** Without that a single label produces dozens
/// of detections a second and the caller acts on all of them. [resume] is how
/// a caller that showed "no match" offers another go.
///
/// **It reads only inside the frame**, so a box with three codes on it gives
/// the one the seller lined up, not whichever the camera saw first.
class BarcodeCameraView extends ConsumerStatefulWidget {
  const BarcodeCameraView({
    required this.hint,
    required this.onCode,
    super.key,
  });

  /// One line over the camera saying what to point it at. A user-facing
  /// string, so the caller owns it (hard rule 7).
  final String hint;

  final ValueChanged<String> onCode;

  @override
  ConsumerState<BarcodeCameraView> createState() => BarcodeCameraViewState();
}

class BarcodeCameraViewState extends ConsumerState<BarcodeCameraView> {
  final MobileScannerController _controller = MobileScannerController(
    // One format set rather than "everything": retail barcodes and the QR
    // codes a seller prints for their own bins. Scanning every symbology
    // slows detection and finds codes on packaging nobody meant to scan.
    formats: const <BarcodeFormat>[
      BarcodeFormat.qrCode,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
    ],
  );

  late final AppLifecycleListener _lifecycle;

  bool _handled = false;

  /// The Settings sheet is offered once per visit, not on every retry.
  bool _offeredSettings = false;

  /// Another screen covers the camera — set by [pause], cleared by [resume].
  bool _paused = false;

  /// The app went to the background with the camera running.
  bool _stoppedInBackground = false;

  /// Turn the camera off while a pushed screen covers it, so it is not
  /// filming behind the result screen.
  void pause() {
    _paused = true;
    unawaited(_stop());
  }

  /// Take codes again, after the caller has finished with the last one.
  void resume() {
    _paused = false;
    setState(() => _handled = false);
    unawaited(_start());
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScannerState);
    // Owned here rather than by `MobileScanner`, which restarts on every
    // resume — including under a pushed screen this view has paused.
    _lifecycle = AppLifecycleListener(
      onInactive: _onInactive,
      onResume: _onResume,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.removeListener(_onScannerState);
    _disposeController();
    super.dispose();
  }

  /// `MobileScannerController.dispose` is async; `State.dispose` is not.
  /// Kicking it off without awaiting is the documented pattern, and the
  /// failure is logged rather than swallowed (hard rule 8).
  void _disposeController() {
    _controller.dispose().catchError((Object error, StackTrace stackTrace) {
      SDLogger.error(
        LogTagConstant.scanner,
        'Scanner failed to dispose',
        error: error,
        stackTrace: stackTrace,
      );
    });
  }

  bool get _isRefused =>
      _controller.value.error?.errorCode ==
      MobileScannerErrorCode.permissionDenied;

  void _onScannerState() {
    if (_offeredSettings || !_isRefused) return;

    _offeredSettings = true;
    SDLogger.info(LogTagConstant.scanner, 'Camera permission refused');
    unawaited(_offerSettingsIfBlocked());
  }

  /// Opens the Settings sheet when the system will not ask again, and
  /// answers whether it did.
  Future<bool> _offerSettingsIfBlocked() async {
    final bool blocked = await ref
        .read(systemPermissionsProvider)
        .isBlocked(AppPermission.camera);

    if (!blocked || !mounted) return false;

    await PermissionSettingsSheet.show(
      context,
      permission: AppPermission.camera,
    );

    return true;
  }

  /// "Allow camera": the sheet when only Settings can help, otherwise ask
  /// again — Android shows the dialog a second time.
  Future<void> _allowCamera() async {
    SDLogger.action(LogTagConstant.scanner, 'Allow camera tapped');

    if (await _offerSettingsIfBlocked()) return;

    await _start();
  }

  void _onInactive() {
    if (!_controller.value.isRunning) return;

    _stoppedInBackground = true;
    unawaited(_stop());
  }

  /// Restarts what backgrounding stopped, and picks the camera up once it is
  /// allowed in Settings.
  ///
  /// **Never starts a refused camera that is still refused**: on Android that
  /// shows the dialog again, whose own dismissal is a resume — a loop.
  Future<void> _onResume() async {
    if (_paused) return;

    if (_stoppedInBackground) {
      _stoppedInBackground = false;
      await _start();

      return;
    }

    if (!_isRefused) return;

    final bool granted = await ref
        .read(systemPermissionsProvider)
        .isGranted(AppPermission.camera);

    if (granted) await _start();
  }

  Future<void> _stop() async {
    try {
      await _controller.stop();
    } catch (error, stackTrace) {
      SDLogger.error(
        LogTagConstant.scanner,
        'Scanner failed to stop',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _start() async {
    try {
      await _controller.start();
    } catch (error, stackTrace) {
      SDLogger.error(
        LogTagConstant.scanner,
        'Scanner failed to start',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _onDetect(BarcodeCapture capture) {
    final String? code = capture.barcodes
        .map((Barcode barcode) => barcode.rawValue)
        .firstWhere(
          (String? value) => value != null && value.isNotEmpty,
          orElse: () => null,
        );

    if (_handled || code == null) return;

    _handled = true;
    SDLogger.action(LogTagConstant.scanner, 'Barcode scanned', <String, Object>{
      'length': code.length,
    });

    widget.onCode(code);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Rect frame = ScannerFrameUtils.rect(constraints.biggest);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              scanWindow: frame,
              useAppLifecycleState: false,
              overlayBuilder: (BuildContext context, BoxConstraints _) {
                return ScanWindowOverlay(
                  controller: _controller,
                  scanWindow: frame,
                  color: AppColors.barrier,
                  borderColor: context.palette.primary,
                  borderWidth: SDSpacingConstant.w2,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                );
              },
              errorBuilder:
                  (BuildContext context, MobileScannerException error) {
                    return _CameraUnavailable(
                      refused:
                          error.errorCode ==
                          MobileScannerErrorCode.permissionDenied,
                      onAllow: _allowCamera,
                    );
                  },
            ),
            _CameraChrome(controller: _controller, hint: widget.hint),
          ],
        );
      },
    );
  }
}

/// The torch, the camera switch and the hint — hidden while the camera is
/// down, so they never sit on top of the message saying why.
class _CameraChrome extends StatelessWidget {
  const _CameraChrome({required this.controller, required this.hint});

  final MobileScannerController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: controller,
      builder: (BuildContext context, MobileScannerState state, Widget? child) {
        return state.error == null ? child! : const SizedBox.shrink();
      },
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: SDSpacingConstant.h12,
            right: AppPadding.horizontal,
            child: Column(
              children: <Widget>[
                _CameraButton(
                  icon: AppIconConstant.flashlightOn,
                  tooltip: context.l10n.scannerTorch,
                  onPressed: controller.toggleTorch,
                ),
                SizedBox(height: SDSpacingConstant.h8),
                _CameraButton(
                  icon: AppIconConstant.cameraswitch,
                  tooltip: context.l10n.scannerSwitchCamera,
                  onPressed: controller.switchCamera,
                ),
              ],
            ),
          ),
          Positioned(
            left: AppPadding.horizontal,
            right: AppPadding.horizontal,
            bottom: AppPadding.bottom(context),
            child: SDCard(
              padding: AppPadding.card,
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium!.copyWith(
                  color: context.palette.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What replaces the feed when the camera cannot start.
class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({required this.refused, required this.onAllow});

  /// The seller said no, as opposed to the camera failing on its own.
  final bool refused;

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.background,
      child: refused
          ? SDEmptyState(
              icon: AppPermission.camera.blockedIcon,
              title: AppPermission.camera.blockedTitle(context),
              kind: SDEmptyKind.page,
              body: AppPermission.camera.blockedMessage(context),
              actionLabel: context.l10n.scannerAllowCamera,
              onAction: onAllow,
            )
          : SDEmptyState(
              icon: AppIconConstant.noPhotography,
              title: context.l10n.errorGenericTitle,
              kind: SDEmptyKind.page,
            ),
    );
  }
}

/// A control that has to read over a camera feed, so it carries its own
/// surface rather than relying on the page behind it.
class _CameraButton extends StatelessWidget {
  const _CameraButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.surface,
      shape: const CircleBorder(),
      // The app bar action's glyph, because this is chrome too — a control over
      // a camera feed is the last one that may be small.
      child: IconButton(
        icon: SDIcon(icon, color: context.palette.ink),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
