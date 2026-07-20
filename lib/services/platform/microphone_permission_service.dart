import 'package:permission_handler/permission_handler.dart';

/// Requests the microphone access needed by the Record tab.
///
/// Unlike [StoragePermissionService], a denial here is fatal to the feature:
/// there is no fallback path for capturing audio without it, so callers
/// should surface an explanation and an "Open Settings" action rather than
/// silently continuing.
class MicrophonePermissionService {
  const MicrophonePermissionService();

  /// True if the app can currently record without prompting.
  Future<bool> isGranted() => Permission.microphone.isGranted;

  /// Prompts for microphone access. Returns the resulting grant state.
  Future<bool> request() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// True once the user has permanently denied the request (can't prompt
  /// again — the only way forward is the OS settings screen).
  Future<bool> isPermanentlyDenied() => Permission.microphone.isPermanentlyDenied;

  /// Opens the OS app-settings screen so the user can grant it manually.
  Future<void> openSettings() => openAppSettings();
}
