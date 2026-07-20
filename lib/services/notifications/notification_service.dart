import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Posts local notifications for long-running Batch / Dataset Batch jobs so
/// their outcome is visible even after the user has navigated away from the
/// processing screen.
///
/// Scope: this notifies on job completion/failure only. It does not run a
/// foreground service — the native FFmpeg session keeps working as long as
/// the app process is alive, but if the OS kills the app outright (e.g.
/// swiped away from the recents list) the job stops like any other in-app
/// task. Guaranteeing execution through that would need a foreground
/// service / WorkManager setup, which is out of scope here.
class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'jobs';
  static const _channelName = 'Processing jobs';
  static const _channelDescription = 'Batch and dataset processing progress and results.';

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: darwinInit, macOS: darwinInit),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
        ));
  }

  /// Requests OS permission to show notifications. Safe to call repeatedly —
  /// a no-op once already granted. Best-effort: if denied, job results simply
  /// stay visible in-app (Library/Home) instead of surfacing a notification.
  Future<void> requestPermission() async {
    await init();
    await Permission.notification.request();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Shows a one-off notification for a finished job (success or failure
  /// summary). [id] should be stable per job so a re-notify replaces it
  /// rather than stacking duplicates.
  Future<void> notifyJobResult({required int id, required String title, required String body}) async {
    await init();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(id: id, title: title, body: body, notificationDetails: details);
  }
}
