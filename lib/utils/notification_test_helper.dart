import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/fcm_service.dart';

/// Utility class to handle notification testing and management
class NotificationTestHelper {
  static final NotificationTestHelper _instance =
      NotificationTestHelper._internal();
  factory NotificationTestHelper() => _instance;
  NotificationTestHelper._internal();

  /// Show a test notification
  Future<void> showTestNotification() async {
    try {
      final fcmService = FCMService();

      // Create a test message
      final testMessage = RemoteMessage(
        messageId: 'test_${DateTime.now().millisecondsSinceEpoch}',
        data: {
          'type': 'test',
          'contact_name': 'Test User',
          'contact_email': 'test@example.com',
        },
        notification: const RemoteNotification(
          title: 'New Contact Request',
          body: 'You have received a new contact request from Test User',
        ),
      );

      // Show local notification
      await fcmService.showLocalNotification(testMessage);

      debugPrint('Test notification sent successfully');
    } catch (e) {
      debugPrint('Failed to send test notification: $e');
    }
  }

  /// Get FCM token for testing
  Future<String?> getFCMToken() async {
    try {
      final fcmService = FCMService();
      return fcmService.fcmToken;
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
      return null;
    }
  }

  /// Subscribe to contact notifications topic
  Future<void> subscribeToContactNotifications() async {
    try {
      final fcmService = FCMService();
      await fcmService.subscribeToTopic('new_contacts');
      debugPrint('Subscribed to new_contacts topic');
    } catch (e) {
      debugPrint('Failed to subscribe to topic: $e');
    }
  }

  /// Show notification settings dialog
  void showNotificationSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('FCM Token:'),
            FutureBuilder<String?>(
              future: getFCMToken(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return SelectableText(
                    snapshot.data ?? 'No token available',
                    style: const TextStyle(fontSize: 12),
                  );
                }
                return const CircularProgressIndicator();
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await showTestNotification();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Test notification sent!')),
                  );
                }
              },
              child: const Text('Send Test Notification'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await subscribeToContactNotifications();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Subscribed to contact notifications!'),
                    ),
                  );
                }
              },
              child: const Text('Subscribe to Notifications'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
