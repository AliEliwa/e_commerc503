import 'dart:math';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotifications {
  static LocalNotifications? _instance;

  factory LocalNotifications() {
    _instance ??= LocalNotifications._();
    return _instance!;
  }

  LocalNotifications._();

  // FlutterLocalNotificationsPlugin instance
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Request notification permissions for iOS and Android 13+
    await _requestPermissions();

    // Initialize notification settings for Android and iOS
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    // Initialize with response handler for user actions
    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );

    // Create notification channel
    await createNotificationChannel();
  }

  // Request notification permissions for Android 13+ and iOS
  Future<void> _requestPermissions() async {
    // iOS permissions
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Android 13+ permissions
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Create a notification channel (Android specific)
  Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel androidNotificationChannel =
        AndroidNotificationChannel(
      'default_channel', // Channel ID
      'General Notifications', // Channel Name
      description: 'Notifications for general app updates or alerts',
      // Channel Description
      importance: Importance.high,
      // Importance level
      playSound: true,
      // Enable sound for notifications
    );

    // Create the channel on Android
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidNotificationChannel);
  }

  // Display notification with custom styling
  Future<void> displayCustomNotification(String title, String body,
      {String? imageUrl, String? payload}) async {
    AndroidNotificationDetails androidDetails;

    // Check if an image URL is provided
    if (imageUrl != null && imageUrl.isNotEmpty) {
      final bigPicture = BigPictureStyleInformation(
        FilePathAndroidBitmap(imageUrl),
        // Use local file path or downloaded image
        contentTitle: title,
        summaryText: body,
        htmlFormatContentTitle: true,
        htmlFormatSummaryText: true,
        htmlFormatContent: true,
        htmlFormatTitle: true,
      );
      androidDetails = AndroidNotificationDetails(
        'default_channel',
        'General Notifications',
        channelDescription: 'Notifications for general app updates or alerts',
        importance: Importance.max,
        priority: Priority.high,
        styleInformation: bigPicture,
        ticker: 'ticker',
      );
    } else {
      androidDetails = const AndroidNotificationDetails(
        'default_channel',
        'General Notifications',
        channelDescription: 'Notifications for general app updates or alerts',
        importance: Importance.max,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(
          '', // Required, can be customized
          htmlFormatBigText: true,
          htmlFormatContentTitle: true,
          htmlFormatSummaryText: true,
          htmlFormatContent: true,
          htmlFormatTitle: true,
        ),
        ticker: 'ticker',
      );
    }

    NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    await _flutterLocalNotificationsPlugin.show(
        Random().nextInt(1000), // Notification ID
        title,
        body,
        platformDetails,
        payload: payload);
  }

  // Handle notification response when the user taps on the notification
  void onDidReceiveNotificationResponse(
      NotificationResponse notificationResponse) {
    if (notificationResponse.payload != null) {}
  }
}
