
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  // Inizializzazione
  static Future<void> inizializza() async {
    if (kIsWeb) return;

    // Richiede il permesso
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings: settings);

    // Canale notifiche Android
    const AndroidNotificationChannel channel =
        AndroidNotificationChannel(
      'worktime_channel',
      'Notifiche WorkTime',
      description: 'Aggiornamenti e comunicazioni WorkTime',
      importance: Importance.max,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Recupera il token del dispositivo
    final token = await _messaging.getToken();

    debugPrint('TOKEN FCM: $token');

    // Ricezione quando l'app è aperta
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;

      if (notification != null) {
        mostraNotifica(
          titolo: notification.title ?? 'WorkTime',
          messaggio: notification.body ?? '',
        );
      }
    });
  }

  // Notifica locale
  static Future<void> mostraNotifica({
    required String titolo,
    required String messaggio,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'worktime_channel',
      'Notifiche WorkTime',
      channelDescription: 'Aggiornamenti e comunicazioni WorkTime',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: titolo,
      body: messaggio,
      notificationDetails: details,
    );
  }
}
