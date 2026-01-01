// lib/services/notification_services.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import '../models/task.dart';

class NotifyHelper extends GetxService {
  static final NotifyHelper _instance = NotifyHelper._internal();
  factory NotifyHelper() => _instance;
  NotifyHelper._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // INITIALISATION
  Future<NotifyHelper> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings android =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: android,
      iOS: ios,
    );

    await flutterLocalNotificationsPlugin.initialize(settings);
    await _requestPermissions();
    if (kDebugMode) print("Notifications initialisées");
    return this;
  }

  Future<void> _requestPermissions() async {
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  // NOTIFICATION IMMÉDIATE
  Future<void> displayNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'instant_channel',
      'Notifications immédiates',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails());
    await flutterLocalNotificationsPlugin.show(0, title, body, details);
  }

  // PLANIFIER LES 3 NOTIFICATIONS : Rappel + Début + Fin
  Future<void> scheduleTaskNotifications(Task task) async {
    if (task.date == null || task.startTime == null || task.endTime == null) return;

    try {
      final date = DateFormat.yMd().parse(task.date!);
      final startTime = DateFormat("HH:mm").parse(task.startTime!);
      final endTime = DateFormat("HH:mm").parse(task.endTime!);

      final startDateTime = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute);
      final endDateTime = DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute);

      final baseId = task.id ?? DateTime.now().millisecondsSinceEpoch;

      // 1. NOTIFICATION DE RAPPEL (si remind > 0)
      if (task.remind != null && task.remind! > 0) {
        final remindTime = startDateTime.subtract(Duration(minutes: task.remind!));
        await _scheduleSingleNotification(
          id: baseId + 1,
          title: task.title ?? "Tâche",
          body: "Rappel : ${task.note ?? 'À faire'}",
          scheduledDate: remindTime,
          type: "rappel",
        );
      }

      // 2. NOTIFICATION AU DÉBUT (toujours)
      await _scheduleSingleNotification(
        id: baseId + 2,
        title: task.title ?? "Tâche",
        body: "C'est l'heure de commencer : ${task.note ?? 'À faire'}",
        scheduledDate: startDateTime,
        type: "début",
      );

      // 3. NOTIFICATION À LA FIN (toujours)
      await _scheduleSingleNotification(
        id: baseId + 3,
        title: task.title ?? "Tâche",
        body: "Tâche terminée : ${task.note ?? 'À faire'}",
        scheduledDate: endDateTime,
        type: "fin",
      );
    } catch (e) {
      if (kDebugMode) print("Erreur planification tâche ${task.title}: $e");
    }
  }

  // Fonction unique pour planifier une notification
  Future<void> _scheduleSingleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String type,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) {
      if (kDebugMode) {
        print("Notification ignorée ($type, passée) : $title → ${DateFormat('dd/MM HH:mm').format(scheduledDate)}");
      }
      return;
    }

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Tâches & Rappels',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails());

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );

    if (kDebugMode) {
      print("Planifiée ($type) : $title → ${DateFormat('dd/MM HH:mm').format(scheduledDate)}");
    }
  }

  // ANNULER TOUTES LES NOTIFS D'UNE TÂCHE (les 3)
  Future<void> cancelTaskNotifications(Task task) async {
    final baseId = task.id ?? DateTime.now().millisecondsSinceEpoch;
    await flutterLocalNotificationsPlugin.cancel(baseId + 1);
    await flutterLocalNotificationsPlugin.cancel(baseId + 2);
    await flutterLocalNotificationsPlugin.cancel(baseId + 3);
    if (kDebugMode) print("Annulées : 3 notifications pour tâche ${task.id}");
  }

  // ANNULER TOUTES
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    if (kDebugMode) print("Toutes les notifications annulées");
  }

  // DEBUG
  Future<void> checkPendingNotifications() async {
    final pending = await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    if (kDebugMode) {
      print("En attente : ${pending.length}");
      for (var p in pending) {
        print("→ ${p.id}: ${p.title}");
      }
    }
  }
}