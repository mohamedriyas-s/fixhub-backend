import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/notifications/presentation/notification_provider.dart';
import '../../features/jobs/presentation/job_provider.dart';
import '../routing/app_router.dart';
import '../../app.dart';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel _bookingAlertsChannel =
    AndroidNotificationChannel(
  'fixhub_booking_alerts',
  'Booking & Job Alerts',
  description: 'Notifications for job offers, assignments, and status updates.',
  importance: Importance.max,
  playSound: true,
);

final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService(ref);
});

class FcmService {
  final Ref _ref;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  bool _listenersInitialized = false;

  FcmService(this._ref);

  /// Creates the high-importance Android notification channel at app startup
  /// so outside-app FCM notifications arrive with heads-up alert and sound.
  static Future<void> initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: darwinInit),
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_bookingAlertsChannel);
  }

  void _invalidateNotificationAndJobProviders({String? bookingId}) {
    _ref.invalidate(unreadCountProvider);
    _ref.invalidate(notificationsProvider);
    _ref.invalidate(activeJobProvider);
    _ref.invalidate(myJobsProvider(null));
    _ref.invalidate(assignedJobsCountProvider);
    if (bookingId != null && bookingId.isNotEmpty) {
      _ref.invalidate(jobDetailsProvider(bookingId));
    }
  }

  void _handleMessageNavigation(RemoteMessage message) {
    final bookingId = message.data['bookingId']?.toString();
    final screen = message.data['screen']?.toString();
    final technicianId = message.data['technicianId']?.toString();
    _invalidateNotificationAndJobProviders(bookingId: bookingId);
    if (bookingId != null && bookingId.isNotEmpty) {
      _ref.read(routerProvider).push('/job-details/$bookingId');
    } else if (screen == 'profile' ||
        (technicianId != null && technicianId.isNotEmpty)) {
      _ref.read(routerProvider).go('/profile');
    } else {
      _ref.read(routerProvider).push('/notifications');
    }
  }

  /// Attaches foreground, tap, and token-refresh listeners once at startup.
  /// Safe to call before login; does NOT sync the token to the backend.
  Future<void> initListeners() async {
    if (_listenersInitialized) return;
    _listenersInitialized = true;

    _messaging.onTokenRefresh.listen(syncToken);

    // Foreground messages — show a SnackBar and invalidate caches
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM: Foreground message: ${message.messageId}');
      final bookingId = message.data['bookingId']?.toString();
      final screen = message.data['screen']?.toString();
      final technicianId = message.data['technicianId']?.toString();
      _invalidateNotificationAndJobProviders(bookingId: bookingId);

      final notification = message.notification;
      _showForegroundBanner(
        title:
            notification?.title ?? message.data['title']?.toString() ?? 'HelpTab',
        body: notification?.body ?? message.data['body']?.toString() ?? '',
        bookingId: bookingId,
        screen: screen,
        technicianId: technicianId,
      );
    });

    // When app opened from a background notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM: Opened from notification: ${message.messageId}');
      _handleMessageNavigation(message);
    });

    // Check if app was launched from a terminated-state notification
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('FCM: App launched from notification: ${initialMessage.messageId}');
      await Future.delayed(const Duration(milliseconds: 500));
      _handleMessageNavigation(initialMessage);
    }
  }

  /// Call after authentication succeeds (login or restored session).
  /// Requests notification permission and always syncs the FCM token.
  Future<void> initialize() async {
    await initListeners();

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('FCM: Permission granted');

      final token = await _fetchTokenWithRetry();
      if (token != null) {
        debugPrint('FCM: Token obtained, syncing...');
        await syncToken(token);
      }
    } else {
      debugPrint('FCM: Permission not granted (${settings.authorizationStatus})');
    }
  }

  /// Show a floating SnackBar for foreground push notifications.
  void _showForegroundBanner({
    required String title,
    required String body,
    String? bookingId,
    String? screen,
    String? technicianId,
  }) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            if (body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  body,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ),
          ],
        ),
        backgroundColor: const Color(0xFF1F1F1F),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            if (bookingId != null && bookingId.isNotEmpty) {
              _ref.read(routerProvider).push('/job-details/$bookingId');
            } else if (screen == 'profile' ||
                (technicianId != null && technicianId.isNotEmpty)) {
              _ref.read(routerProvider).go('/profile');
            } else {
              _ref.read(routerProvider).push('/notifications');
            }
          },
        ),
      ),
    );
  }

  Future<String?> _fetchTokenWithRetry({int maxAttempts = 4}) async {
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final token = await _messaging
            .getToken()
            .timeout(const Duration(seconds: 10));
        if (token != null) {
          return token;
        }
      } catch (e) {
        final delay = Duration(seconds: attempt * 2);
        debugPrint('FCM: getToken attempt $attempt failed: $e. '
            'Retrying in ${delay.inSeconds}s...');
        if (attempt < maxAttempts) {
          await Future.delayed(delay);
        }
      }
    }
    debugPrint('FCM: All token fetch attempts failed.');
    return null;
  }

  /// Sync FCM token via the auth device registration endpoint.
  Future<void> syncToken(String token) async {
    try {
      final platform = Platform.isIOS ? 'IOS' : 'ANDROID';
      final ok =
          await _ref.read(authRepositoryProvider).registerDevice(token, platform);
      if (ok) {
        debugPrint('FCM: Token synced successfully');
      } else {
        debugPrint('FCM: Failed to sync token with backend');
      }
    } catch (e) {
      debugPrint('FCM: Failed to sync token: $e');
    }
  }
}
