import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service to handle Firebase Cloud Messaging notifications
class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  bool _isInitialized = false;
  VoidCallback? _onNotificationReceived;

  /// Initialize FCM service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize local notifications
      await _initializeLocalNotifications();

      // Request permission for notifications
      await _requestPermission();

      // Configure message handlers first (so we can receive messages even if token fails)
      _configureMessageHandlers();

      // Get FCM token (this may fail on emulators without Google Play Services)
      await _getFCMToken();

      // Subscribe to portfolio_contacts topic (only if we have a token)
      if (_fcmToken != null) {
        try {
          await subscribeToTopic('portfolio_contacts');
        } catch (e) {
          debugPrint('Failed to subscribe to topic: $e');
          // Continue anyway - subscription can be retried later
        }
      } else {
        debugPrint('Skipping topic subscription - no FCM token available');
      }

      _isInitialized = true;
      debugPrint('FCM Service initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize FCM Service: $e');
      // Don't rethrow - allow app to continue even if FCM fails
      // This is important for emulators without Google Play Services
      _isInitialized = true; // Mark as initialized so we don't keep retrying
    }
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    await _createNotificationChannel();
  }

  /// Create notification channel for Android
  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'portfolio_contacts',
      'Portfolio Contact Notifications',
      description: 'Notifications for new portfolio contact requests',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint(
      'Notification permission status: ${settings.authorizationStatus}',
    );
  }

  /// Get FCM token
  Future<void> _getFCMToken() async {
    try {
      // Add a delay to allow Firebase to fully initialize
      await Future.delayed(const Duration(seconds: 2));

      _fcmToken = await _messaging.getToken();
      debugPrint('FCM Token: $_fcmToken');

      // You can save this token to your backend or Firestore
      // to send notifications to this specific device
      await _saveTokenToFirestore();
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
      debugPrint('This might be due to:');
      debugPrint('1. Network connectivity issues');
      debugPrint('2. Emulator without Google Play Services');
      debugPrint('3. Firebase service temporarily unavailable');
      debugPrint(
        'The app will continue to work, but notifications may not be available.',
      );

      // Retry after a delay
      Future.delayed(const Duration(seconds: 5), () async {
        try {
          _fcmToken = await _messaging.getToken();
          debugPrint('FCM Token retrieved on retry: $_fcmToken');
          await _saveTokenToFirestore();
        } catch (retryError) {
          debugPrint('FCM token retry also failed: $retryError');
        }
      });
    }
  }

  /// Save FCM token to Firestore for backend use
  Future<void> _saveTokenToFirestore() async {
    if (_fcmToken == null) return;

    try {
      // You can save this to a 'device_tokens' collection
      // This allows your backend to send notifications to specific devices
      debugPrint('FCM Token saved: $_fcmToken');
      // Uncomment the following lines if you want to save to Firestore:
      /*
      await FirebaseFirestore.instance
          .collection('device_tokens')
          .doc(_fcmToken)
          .set({
        'token': _fcmToken,
        'createdAt': FieldValue.serverTimestamp(),
        'platform': defaultTargetPlatform.name,
      });
      */
    } catch (e) {
      debugPrint('Failed to save FCM token to Firestore: $e');
    }
  }

  /// Configure message handlers
  void _configureMessageHandlers() {
    // Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Handle messages when app is opened from terminated state
    _messaging.getInitialMessage().then((message) {
      if (message != null) {
        _handleBackgroundMessage(message);
      }
    });
  }

  /// Handle foreground messages
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('Received foreground message: ${message.messageId}');

    // Show local notification for foreground messages
    await showLocalNotification(message);

    // Trigger callback to refresh contacts
    _onNotificationReceived?.call();
  }

  /// Handle background messages
  Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    debugPrint('Received background message: ${message.messageId}');

    // Trigger callback to refresh contacts when app is opened from notification
    _onNotificationReceived?.call();
  }

  /// Set callback to be called when notification is received
  void setOnNotificationReceived(VoidCallback? callback) {
    _onNotificationReceived = callback;
  }

  /// Show local notification
  Future<void> showLocalNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      final data = message.data;

      // Extract title and body from notification payload or data payload
      String title =
          notification?.title ?? data['title'] ?? data['contact_name'] != null
          ? 'New Contact Request from ${data['contact_name']}'
          : 'New Contact Request';

      String body =
          notification?.body ??
          data['body'] ??
          data['message'] ??
          data['contact_message'] ??
          (data['contact_name'] != null
              ? 'You have received a new contact request from ${data['contact_name']}'
              : 'You have received a new contact request');

      // Generate unique notification ID
      final notificationId =
          message.messageId?.hashCode ??
          DateTime.now().millisecondsSinceEpoch % 2147483647;

      // Show notification for both iOS and Android
      await _localNotifications.show(
        notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'portfolio_contacts',
            'Portfolio Contact Notifications',
            channelDescription:
                'Notifications for new portfolio contact requests',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/launcher_icon',
            playSound: true,
            enableVibration: true,
            showWhen: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data.toString(),
      );

      debugPrint('Local notification shown: $title - $body');
    } catch (e) {
      debugPrint('Failed to show local notification: $e');
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Navigation will be handled by the main app
  }

  /// Get current FCM token
  String? get fcmToken => _fcmToken;

  /// Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      // Check if we have a token before subscribing
      if (_fcmToken == null) {
        debugPrint('Cannot subscribe to topic $topic: No FCM token available');
        // Try to get token first
        await _getFCMToken();
        if (_fcmToken == null) {
          debugPrint('Still no FCM token after retry. Subscription skipped.');
          return;
        }
      }

      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Failed to subscribe to topic $topic: $e');
      debugPrint('This is normal on emulators without Google Play Services');
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Failed to unsubscribe from topic $topic: $e');
    }
  }

  /// Refresh FCM token
  Future<void> refreshToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      await _saveTokenToFirestore();
      debugPrint('FCM Token refreshed: $_fcmToken');
    } catch (e) {
      debugPrint('Failed to refresh FCM token: $e');
    }
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling background message: ${message.messageId}');

  // Initialize Firebase if not already initialized
  // await Firebase.initializeApp();

  // Handle background message processing here
  // Note: This runs in a separate isolate, so you can't access UI
}
