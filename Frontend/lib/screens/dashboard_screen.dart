import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth.dart';
import '../services/api_service.dart';
import '../widgets/app_bar.dart';
import '../widgets/curved_header.dart';
import 'take_attendance_screen.dart';
import 'attendance_list_screen.dart';
import 'student_info_screen.dart';
import 'add_train_student_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  static const routeName = '/dashboard';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  var _isLoading = false;
  String? _fullname;

  Map<String, dynamic> subjects = {};
  String? subChoose;
  String? classsChoose;
  String? attendanceTime;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final token = Provider.of<Auth>(context, listen: false).token;
    try {
      final userInfo = await ApiService.getUserInfo(token);
      if (mounted) {
        setState(() {
          _fullname = userInfo.name;
          subjects = userInfo.subjects.map(
            (key, value) => MapEntry(key, value),
          );
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<DropdownMenuItem<String>> _getDropdownItems(List<String> items) {
    return items
        .map((each) => DropdownMenuItem(
              value: each,
              child: Text(
                each,
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'Roboto',
                  color: colorPrimary,
                ),
              ),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SmartAttendanceAppBar(showLogout: true),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(1, 0, 0, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const CurvedHeader(),
                          Align(
                            alignment: const AlignmentDirectional(-0.6, 0),
                            child: Text(
                              '$_fullname',
                              style: bodyTextStyle,
                            ),
                          ),
                        ],
                      ),
                      // Subject dropdown
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0, 10, 0, 0),
                        child: SizedBox(
                          width: 230,
                          child: DropdownButton<String>(
                            hint: const Text(
                              'Choose Subject',
                              style: TextStyle(color: colorPrimary),
                            ),
                            isExpanded: true,
                            value: subChoose,
                            elevation: 16,
                            style: const TextStyle(color: colorPrimary),
                            underline: Container(
                                height: 2, color: colorPrimary),
                            onChanged: (String? newValue) {
                              setState(() {
                                subChoose = newValue;
                                classsChoose = subChoose != null &&
                                        classsChoose != null &&
                                        (subjects[subChoose] as List)
                                            .contains(classsChoose)
                                    ? classsChoose
                                    : null;
                              });
                            },
                            items: _getDropdownItems(
                                subjects.keys.toList()),
                          ),
                        ),
                      ),
                      // Class dropdown
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0, 10, 0, 0),
                        child: SizedBox(
                          width: 230,
                          child: DropdownButton<String>(
                            hint: const Text(
                              'Choose class',
                              style: TextStyle(color: colorPrimary),
                            ),
                            isExpanded: true,
                            value: classsChoose,
                            elevation: 16,
                            style: const TextStyle(color: colorPrimary),
                            underline: Container(
                                height: 2, color: colorPrimary),
                            onChanged: (String? newValue) {
                              setState(() => classsChoose = newValue);
                            },
                            items: _getDropdownItems(
                              subChoose != null
                                  ? List<String>.from(
                                      subjects[subChoose] ?? [])
                                  : [],
                            ),
                          ),
                        ),
                      ),
                      // Menu grid
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              0, 30, 0, 0),
                          child: GridView(
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: 1,
                            ),
                            scrollDirection: Axis.vertical,
                            children: [
                              _buildMenuCard(
                                icon: FontAwesomeIcons.calendarDays,
                                label: 'Take\nAttendance',
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    20, 20, 0, 0),
                                onTap: _showAttendanceDialog,
                              ),
                              _buildMenuCard(
                                icon: FontAwesomeIcons.eye,
                                label: 'View\nAttendance',
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    0, 20, 20, 0),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    AttendanceListScreen.routeName,
                                    arguments: {
                                      'classname': classsChoose,
                                      'subjectname': subChoose,
                                    },
                                  );
                                },
                              ),
                              _buildMenuCard(
                                icon: Icons.add_circle,
                                label: 'Add/Train\nStudents',
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    20, 0, 0, 20),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    AddTrainStudentScreen.routeName,
                                  );
                                },
                                useMaterialIcon: true,
                              ),
                              _buildMenuCard(
                                icon: Icons.contact_page_sharp,
                                label: 'Student\nInfo',
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    0, 0, 20, 20),
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    StudentInfoScreen.routeName,
                                    arguments: {
                                      'classname': classsChoose,
                                      'subjectname': subChoose,
                                    },
                                  );
                                },
                                useMaterialIcon: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String label,
    required EdgeInsetsGeometry padding,
    required VoidCallback onTap,
    bool useMaterialIcon = false,
  }) {
    return Padding(
      padding: padding,
      child: Card(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        color: Colors.white,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              useMaterialIcon
                  ? Icon(icon, color: colorSecondary, size: 60)
                  : FaIcon(icon, color: colorSecondary, size: 60),
              Text(label, textAlign: TextAlign.center, style: cardLabelStyle),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttendanceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          scrollable: true,
          content: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Form(
              child: Column(
                children: <Widget>[
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Attendance Time',
                      icon: Icon(Icons.watch),
                    ),
                    onChanged: (String? newValue) {
                      attendanceTime = newValue;
                    },
                  ),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Camera Source',
                      icon: Icon(Icons.source),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorSecondary,
              ),
              child: const Text('Start',
                  style: TextStyle(color: Colors.white)),
              onPressed: () {
                var body = {
                  'classname': classsChoose,
                  'subjectname': subChoose,
                  'time': attendanceTime,
                };
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushNamed(
                  TakeAttendanceScreen.routeName,
                  arguments: body,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
