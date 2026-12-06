import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {

    // Inizializzazione per Android
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    //Inizializzazione per iOS
    const DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Inizializzazione delle impostazioni
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Inizializzazione fusi orari per la pianificazione temporale
    tz.initializeTimeZones();

    //Codice necessario per poter intercettare il click su una notifica da parte dell’utente
    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          debugPrint('Notifica cliccata con payload: ${response.payload}');
        }
      },
    );
  }

  //Notifica istantanea => Da implementare per il TimerPomodoro
  Future<void> mostraNotificaIstantanea({
    required int id,
    required String titolo,
    required String corpo,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'sessioni_studio_channel',
        'Avvisi Studio',
        channelDescription: 'Canale per gli avvisi delle sessioni di studio',
        importance: Importance.max,
        priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
    );

    await _localNotificationsPlugin.show(
      id,
      titolo,
      corpo,
      platformDetails,
    );
  }

  // Pianificazione one-shot
  Future<void> pianificaNotifica({
    required int id,
    required String titolo,
    required String corpo,
    required int secondiDaAttendere,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'sessioni_studio_channel',
        'Avvisi Studio',
        channelDescription: 'Pianificazione sessioni',
        importance: Importance.max,
        priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
    );

    await _localNotificationsPlugin.zonedSchedule(
      id,
      titolo,
      corpo,
      tz.TZDateTime.now(tz.local).add(Duration(seconds: secondiDaAttendere)),
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

final notificationProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});