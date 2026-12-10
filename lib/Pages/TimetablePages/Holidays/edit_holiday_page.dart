// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, must_be_immutable, unused_import

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/holidayperiod.dart';

import 'materials_holiday.dart';

class EditHolidayPage extends StatefulWidget {
  const EditHolidayPage({super.key});

  @override
  State<EditHolidayPage> createState() => _EditHolidayPageState();
}

class _EditHolidayPageState extends State<EditHolidayPage> {
  final myController = TextEditingController();

  @override
  void initState() {
    super.initState();
    myController.text = MainController().getCurrentHoliday().name;
  }
  @override
  void dispose() {
    myController.dispose();
    super.dispose();
  }

  buildNameTextField() {
    return TextField(
      controller: myController,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.fromLTRB(12, 4, 12, 4),
        hintStyle: TextStyle(color: Colors.grey[150]),
        hintText: ('Nombre del festivo'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    buildHolidayAppBar() {
      AppBar holidayAddAppBar = AppBar(
        title: Text(MainController().getCurrentHoliday().name,),

        actions: <Widget>[
          buildDeleteButton(context),
          helpButton(context),
          buildSaveHolidayIcon(myController, Icon(Icons.save_as), context),
        ],
      );
      return holidayAddAppBar;
    }

    return Scaffold(
        appBar: buildHolidayAppBar(),
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: buildNameTextField(),
            ),
            HolidayDateStartPicker(),
            HolidayDateEndPicker(),
          ],
        ));
  }
}
