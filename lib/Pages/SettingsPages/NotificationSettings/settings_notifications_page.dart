// ignore_for_file: prefer_const_constructors, unused_import

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/settings_controller.dart';
import 'package:timetablepp/Control/Notifications/notifications_controller.dart';

import 'column_exam.dart';
import 'column_homework.dart';
import 'column_lesson.dart';

class SettingsNotificationsPage extends StatefulWidget {
  const SettingsNotificationsPage({super.key});

  @override
  State<SettingsNotificationsPage> createState() =>
      _SettingsNotificationsPageState();
}

class _SettingsNotificationsPageState extends State<SettingsNotificationsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildSettingsNotificationsAppBar(),
      body: ListView(
        children: ListTile.divideTiles(context: context, tiles: [
          LessonNotifsTilesColumn(),
          HomeworkNotifsTilesColumn(),
          ExamNotifsTilesColumn(),
        ]).toList(),
      ),
    );
  }

  _buildSettingsNotificationsAppBar() {
    return AppBar(
      title: Text('Notificaciones'),
      actions: [
        /*IconButton(
          icon: Icon(Icons.info),
          onPressed: () async {
            _checkPendingNotificationRequests();
          },
        ),*/
      ],
    );
  }


  Future<void> _checkPendingNotificationRequests() async {
    final List<PendingNotificationRequest> pendingNotificationRequests = await NotificationsController().getPendingNotificationRequests();
    return showDialog<void>(
      context: context,
       builder: (BuildContext context) => AlertDialog(
        content: Text('${pendingNotificationRequests.length} notificaciones pendientes.'),
        actions: <Widget>[TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text('Ok'))],
       )
    );
  }
}
