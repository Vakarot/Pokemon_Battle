import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initSettings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
    // TODO: Navigate to specific screen based on payload
  }

  // Request permissions for Android 13+
  Future<bool> requestPermissions() async {
    final androidPlugin =
        _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }

    return true; // For older Android versions
  }

  // Show instant notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'pokemon_battle_channel',
      'Pokemon Battle',
      channelDescription: 'Pokemon Battle game notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(id, title, body, details, payload: payload);
  }

  // Schedule daily gacha notification at 9 AM
  Future<void> scheduleDailyGacha() async {
    await _notifications.zonedSchedule(
      1, // Notification ID
      '🎁 Daily Pokemon Ready!',
      'Tap to spin the gacha and catch your daily Pokemon!',
      _nextInstanceOf9AM(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_gacha_channel',
          'Daily Gacha',
          channelDescription: 'Daily Pokemon gacha notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_gacha',
    );
  }

  // Calculate next 9 AM
  tz.TZDateTime _nextInstanceOf9AM() {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      9, // 9 AM
      0,
    );

    // If 9 AM has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Show battle reminder (if user hasn't battled today)
  Future<void> scheduleBattleReminder() async {
    await _notifications.zonedSchedule(
      2,
      '⚔️ Battle Awaits!',
      'Your Pokemon are ready for battle!',
      tz.TZDateTime.now(tz.local).add(const Duration(hours: 12)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'battle_reminder_channel',
          'Battle Reminders',
          channelDescription: 'Battle reminder notifications',
          importance: Importance.defaultImportance,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'battle_reminder',
    );
  }

  // Show Pokemon evolution notification
  Future<void> showEvolutionNotification(String pokemonName) async {
    await showNotification(
      id: 3,
      title: '🌟 Evolution Available!',
      body: '$pokemonName can evolve now!',
      payload: 'evolution:$pokemonName',
    );
  }

  // Show rare Pokemon notification
  Future<void> showRarePokemonNotification(String pokemonName) async {
    await showNotification(
      id: 4,
      title: '✨ Rare Pokemon!',
      body: 'A rare $pokemonName has been added to your collection!',
      payload: 'rare_pokemon:$pokemonName',
    );
  }
}
