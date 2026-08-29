import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth.dart';
import '../services/api_service.dart';
import '../widgets/app_bar.dart';
import '../widgets/curved_header.dart';

class StudentInfoScreen extends StatefulWidget {
  const StudentInfoScreen({super.key});
  static const routeName = '/studentinfo';

  @override
  State<StudentInfoScreen> createState() => _StudentInfoScreenState();
}

class _StudentInfoScreenState extends State<StudentInfoScreen> {
  var _isLoading = false;
  int? _total;
  Map<String, String?>? _body;
  final List<Map<String, dynamic>> _allStudents = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _body = (ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, value?.toString()));

    final token = Provider.of<Auth>(context, listen: false).token;
    try {
      final data = await ApiService.getStudentInfo(
        classname: _body!['classname'],
        subjectname: _body!['subjectname'],
        token: token,
      );

      if (data.isNotEmpty && data['working_days'] != null) {
        (data['working_days'] as Map<String, dynamic>).forEach(
          (k, v) => _allStudents.add({'roll_no': k, 'present_days': v}),
        );
        _total = data['total_days'];
      }

      if (mounted) setState(() => _isLoading = false);
    } catch (error) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SmartAttendanceAppBar(
        showLogout: true,
        showBackButton: true,
      ),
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
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                0, 0, 0, 20),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Align(
                                  alignment:
                                      const AlignmentDirectional(-0.6, 0),
                                  child: Text(
                                    'Class Name: ${_body?["classname"] ?? ""}\nSubject Name: ${_body?["subjectname"] ?? ""}',
                                    textAlign: TextAlign.start,
                                    style: bodyTextStyle,
                                  ),
                                ),
                                Align(
                                  alignment:
                                      const AlignmentDirectional(0.65, 0),
                                  child: Text(
                                    'Total Days: $_total',
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      color: colorSecondary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      DataTable(
                        columns: const [
                          DataColumn(label: Text('Roll no')),
                          DataColumn(
                            label: Text('Present Days'),
                            numeric: true,
                          ),
                        ],
                        rows: _allStudents
                            .map(
                              (student) => DataRow(
                                cells: [
                                  DataCell(
                                      Text(student['roll_no'].toString())),
                                  DataCell(Text(
                                      student['present_days'].toString())),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
