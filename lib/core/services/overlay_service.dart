import 'dart:developer';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../constants/app_constants.dart';

class OverlayService {
  static Future<void> activateGatekeeper() async {
    try {
      if (!await FlutterOverlayWindow.isPermissionGranted()) {
        await FlutterOverlayWindow.requestPermission();
      }

      if (await FlutterOverlayWindow.isPermissionGranted()) {
        if (!await FlutterOverlayWindow.isActive()) {
          await Future.delayed(const Duration(milliseconds: 200));

          await FlutterOverlayWindow.showOverlay(
            height: AppConstants.overlayHeight.toInt(),
            width: AppConstants.overlayWidth.toInt(),
            alignment: OverlayAlignment.center,
            enableDrag: true,
            positionGravity: PositionGravity.none,
            flag: OverlayFlag.defaultFlag,
            overlayTitle: 'Gatekeeper',
            overlayContent: 'Gatekeeper is running',
            visibility: NotificationVisibility.visibilityPublic,
          );
        }
      }
    } catch (e, stack) {
      log('Error showing overlay', error: e, stackTrace: stack);
    }
  }

  static Future<void> deactivateGatekeeper() async {
    try {
      if (await FlutterOverlayWindow.isActive()) {
        await FlutterOverlayWindow.closeOverlay();
      }
    } catch (e, stack) {
      log('Error closing overlay', error: e, stackTrace: stack);
    }
  }
}