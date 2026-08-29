import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../widgets/app_bar.dart';
import '../widgets/curved_header.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  static const routeName = '/attendance';

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  @override
  Widget build(BuildContext context) {
    final body =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    return Scaffold(
      appBar: const SmartAttendanceAppBar(
        showLogout: true,
        showBackButton: true,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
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
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0, 0, 0, 20),
                        child: Text(
                          'Class Name:    ${body["classname"]}\nSubject Name: ${body["subjectname"]}\nDate: ${body["date"]}',
                          textAlign: TextAlign.start,
                          style: bodyTextStyle,
                        ),
                      ),
                    ),
                    DataTable(
                      columns: const [
                        DataColumn(label: Text('Roll no.')),
                        DataColumn(label: Text('Status'), numeric: true),
                      ],
                      rows: (body['attendance'] as List<dynamic>)
                          .map(
                            (item) => DataRow(
                              cells: <DataCell>[
                                DataCell(Text(item.toString())),
                                const DataCell(
                                  Icon(
                                    Icons.check,
                                    color: Colors.green,
                                    size: 20.0,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
