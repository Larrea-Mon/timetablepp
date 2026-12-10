// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, must_be_immutable, unused_import

import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:timetablepp/Control/events_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Control/weekview_controller.dart';
import 'package:timetablepp/Models/event.dart';
import 'package:timetablepp/Models/holidayperiod.dart';
import 'package:timetablepp/Models/subject.dart';

class EditEventsPage extends StatefulWidget {
  const EditEventsPage({super.key});

  @override
  State<EditEventsPage> createState() => _EditEventsPageState();
}

class _EditEventsPageState extends State<EditEventsPage> {
  Event currentEvent = EventsController().getCurrentEvent();
  bool pickedTimeFlag = true;
  late EventTypes _currentEventType = currentEvent.getType();
  //TEXCONTROLLERS: A MI
  Color pickedcolor = Colors.black;
  late TextEditingController subjectController =
      TextEditingController(text: currentEvent.subject.target?.name);
  late TextEditingController myNameController =
      TextEditingController(text: currentEvent.name);
  late TextEditingController myInfoController =
      TextEditingController(text: currentEvent.notes);
  late Subject? pickedSubject = currentEvent.subject.target;

//FINAL DE LOS TEXTCONTROLLERS
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildMyAppBar(),
      body: _buildMyMainColumn(),
    );
  }

  ListTile _buildPickSubjectListTile() {
    ListTile result = ListTile(
      contentPadding: EdgeInsets.fromLTRB(30, 20, 80, 0),
      //title: Text('Asignatura:'),
      /*leading: Icon(
        Icons.book,
        size: 40,
        color: pickedcolor,
      ),*/
      trailing: _buildSubjectPickerDropDown(),
    );
    return result;
  }

  Column _buildMyMainColumn() {
    return Column(
      children: [
        // _buildExamOrHomeworkTextFile(),

        _buildNameTextField(),
        _buildNotesTextField(),
        _buildDatePickerTile(),
        _buildPickSubjectListTile(),
        _buildExamOrHomeworkRadio(),
      ],
    );
  }

  Widget _buildExamOrHomeworkRadio() {
    return Center(
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(15, 30, 15, 0),
            child: Column(
              children: [
                Text('Examen'),
                Radio<EventTypes>(
                  value: EventTypes.exam,
                  groupValue: _currentEventType,
                  onChanged: (value) {
                    //currentEvent.setType(_currentEventType);
                    _currentEventType = value!;
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(15, 30, 15, 0),
            child: Column(
              children: [
                Text('Tarea'),
                Radio<EventTypes>(
                  value: EventTypes.homework,
                  groupValue: _currentEventType,
                  onChanged: (value) {
                    //currentEvent.setType(_currentEventType);
                    _currentEventType = value!;
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameTextField() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: TextField(
        controller: myNameController,
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 36, 16),
            child: Icon(Icons.sort),
          ),
          contentPadding: EdgeInsets.fromLTRB(12, 4, 12, 4),
          hintStyle: TextStyle(color: Colors.grey[150]),
          hintText: ('Nombre del Evento'),
        ),
      ),
    );
  }

  Widget _buildNotesTextField() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: TextField(
        controller: myInfoController,
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 36, 16),
            child: Icon(Icons.info),
          ),
          contentPadding: EdgeInsets.fromLTRB(12, 4, 12, 4),
          hintStyle: TextStyle(color: Colors.grey[150]),
          hintText: ('Información adicional del evento.'),
        ),
      ),
    );
  }

  DropdownMenu _buildSubjectPickerDropDown() {
    var list = WeekviewController().getAllSubjects();

    List<DropdownMenuEntry> entriesList = List.empty(growable: true);
    for (var subject in list) {
      entriesList.add(
        DropdownMenuEntry(
          label: subject.name!,
          value: subject.id,
          leadingIcon: Icon(
            Icons.circle,
            color: MainController().getColorFromName(subject.color),
          ),
        ),
      );
    }

    DropdownMenu result = DropdownMenu(
      dropdownMenuEntries: entriesList,
      controller: subjectController,
      label: Text('Asignatura'),
      onSelected: (value) {
        pickedSubject = list.firstWhere((element) => element.id == value);
      },
    );
    return result;
  }

  Widget _buildDatePickerTile() {
    return ListTile(
      contentPadding: EdgeInsets.fromLTRB(20, 0, 0, 0),
      leading: Icon(Icons.calendar_today),
      title: pickedTimeFlag
          ? Text(
              '     ${currentEvent.date.year}/${currentEvent.date.month}/${currentEvent.date.day}')
          : Text('     Fecha del evento.'),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
            context: context,
            firstDate: DateTime(2020, 01, 01),
            lastDate: DateTime(2030, 12, 31));
        if (pickedDate != null) {
          pickedTimeFlag = true;
          currentEvent.date = pickedDate;
          setState(() {});
        } else {
          debugPrint('Not Selected');
        }
      },
    );
  }

  AppBar _buildMyAppBar() {
    return AppBar(
      title: Text('Añadir Evento'),
      actions: <Widget>[
        _buildMyDeleteButton(),
        _buildMyHelpButton(),
        _buildMySaveButton(),
      ],
    );
  }

  IconButton _buildMyDeleteButton() {
    Event a = EventsController().getCurrentEvent();
    return IconButton(
        onPressed: () => {
              Fluttertoast.showToast(
                  msg: "Deleted ${a.name}.", backgroundColor: Colors.grey),
              EventsController().deleteCurrentEvent(),
              Navigator.pop(context)
            },
        padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
        icon: Icon(Icons.delete));
  }

  IconButton _buildMyHelpButton() {
    return IconButton(
        onPressed: () async {
          return showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Tareas y Exámenes.'),
                content: Text(
                    'Crear exámenes y tareas te permitirá recibir notificaciones cuando se acerque la fecha de entrega.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text('Ok'),
                  ),
                ],
              );
            },
          );
        },
        padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
        icon: Icon(Icons.info));
  }

  IconButton _buildMySaveButton() {
    return IconButton(
      onPressed: () async {
        if (myNameController.text.trim() == '') {
          Fluttertoast.showToast(msg: 'Ponle un nombre al evento');
        } else {
          if (pickedTimeFlag == false) {
            Fluttertoast.showToast(msg: 'Añade una fecha al evento');
          } else {
            if (subjectController.text.trim() == '') {
              Fluttertoast.showToast(
                  msg: 'Todos los eventos deben tener una asignatura');
            } else {
              currentEvent.name = myNameController.text.trim();
              currentEvent.notes = myInfoController.text.trim();
              currentEvent.status = false;
              currentEvent.subject.target = pickedSubject;
              currentEvent.setType(_currentEventType);
              EventsController().saveEvent(currentEvent);
              Navigator.pop(context);
            }
          }
        }
      },
      padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
      icon: Icon(Icons.save_as),
    );
  }
}
