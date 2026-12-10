// ignore_for_file:prefer_final_fields, prefer_const_constructors, unused_import, unused_local_variable

import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Models/settingsbatch.dart';
import 'received_notification.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
// ignore: unnecessary_import
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

//INITIALIZATION FUNCTIONS

Future<void> configureLocalTimeZone() async {
  tz.initializeTimeZones();
  final timezone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(timezone.identifier));
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  // ignore: avoid_print
  print('notification(${notificationResponse.id}) action tapped: '
      '${notificationResponse.actionId} with'
      ' payload: ${notificationResponse.payload}');
  if (notificationResponse.input?.isNotEmpty ?? false) {
    // ignore: avoid_print
    print(
        'notification action tapped with input: ${notificationResponse.input}');
  }
}
//INITALIZATION FUNCTIONS

class NotificationsController {
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  //static final onClickNotification = BehaviorSubject<String>();

  static Future init() async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: null,
      linux: null,
      macOS: null,
    );
    //TODO IMPLEMENTAR

    /*_flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()!
        .requestPermission();
*/
    _flutterLocalNotificationsPlugin.initialize(settings: initializationSettings,
        onDidReceiveBackgroundNotificationResponse: null,
        onDidReceiveNotificationResponse: null);
  }

  Future<List<PendingNotificationRequest>> getPendingNotificationRequests() {
    Future<List<PendingNotificationRequest>> result =
        _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    return result;
  }
}
