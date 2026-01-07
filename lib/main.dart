import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';
import 'providers/contact_provider.dart';
import 'screens/contacts_screen.dart';
import 'services/fcm_service.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling background message: ${message.messageId}');
  debugPrint('Message data: ${message.data}');
  debugPrint(
    'Message notification: ${message.notification?.title} - ${message.notification?.body}',
  );

  // Initialize Firebase if not already initialized
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // For data-only messages (no notification payload), we need to show local notification
  // Note: Messages with notification payload are automatically shown by the system
  // This runs in a separate isolate, so we can't access UI but can show local notifications
  if (message.notification == null && message.data.isNotEmpty) {
    try {
      // Initialize local notifications plugin in this isolate
      final FlutterLocalNotificationsPlugin localNotifications =
          FlutterLocalNotificationsPlugin();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings();
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await localNotifications.initialize(initSettings);

      // Extract notification details from data
      final data = message.data;
      final title = data['title'] ?? data['contact_name'] != null
          ? 'New Contact Request from ${data['contact_name']}'
          : 'New Contact Request';
      final body =
          data['body'] ??
          data['message'] ??
          data['contact_message'] ??
          (data['contact_name'] != null
              ? 'You have received a new contact request from ${data['contact_name']}'
              : 'You have received a new contact request');

      // Show notification
      await localNotifications.show(
        message.messageId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch % 2147483647,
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
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data.toString(),
      );

      debugPrint('Background notification shown: $title - $body');
    } catch (e) {
      debugPrint('Failed to show background notification: $e');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize FCM service
  final fcmService = FCMService();
  try {
    await fcmService.initialize();
  } catch (e) {
    debugPrint('Failed to initialize FCM: $e');
  }

  runApp(MonitorVerseApp(fcmService: fcmService));
}

class MonitorVerseApp extends StatefulWidget {
  final FCMService fcmService;

  const MonitorVerseApp({super.key, required this.fcmService});

  @override
  State<MonitorVerseApp> createState() => _MonitorVerseAppState();
}

class _MonitorVerseAppState extends State<MonitorVerseApp> {
  @override
  void initState() {
    super.initState();
    // Set up notification received callback after the widget tree is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // This will be set up in the ContactsScreen where we have access to ContactProvider
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ContactProvider())],
      child: MaterialApp(
        title: 'MonitorVerse - Portfolio Contacts',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Modern color scheme for light theme
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6366F1), // Indigo
            brightness: Brightness.light,
          ),

          // Typography using Google Fonts
          textTheme: GoogleFonts.interTextTheme(
            Theme.of(context).textTheme,
          ).apply(bodyColor: Colors.black87, displayColor: Colors.black87),

          // App Bar Theme
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Color(0xFF6366F1),
            foregroundColor: Colors.white,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Card Theme
          cardTheme: CardThemeData(
            elevation: 2,
            color: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
          ),

          // Elevated Button Theme
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Input Decoration Theme
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.all(16),
          ),

          // Use Material 3
          useMaterial3: true,
        ),

        // Dark theme with proper text colors
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6366F1),
            brightness: Brightness.dark,
          ),

          // Dark theme typography with proper colors
          textTheme: GoogleFonts.interTextTheme(
            ThemeData.dark().textTheme,
          ).apply(bodyColor: Colors.white, displayColor: Colors.white),

          // Dark theme app bar
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Color(0xFF1F2937),
            foregroundColor: Colors.white,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Dark theme cards
          cardTheme: CardThemeData(
            elevation: 4,
            color: const Color(0xFF374151),
            surfaceTintColor: const Color(0xFF374151),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
          ),

          // Dark theme scaffold
          scaffoldBackgroundColor: const Color(0xFF111827),

          // Dark theme elevated buttons
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          useMaterial3: true,
        ),

        // Force light theme for now to fix visibility issues
        themeMode: ThemeMode.light,
        home: ContactsScreen(fcmService: widget.fcmService),
      ),
    );
  }
}
