import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth.dart';
import '../services/api_service.dart';
import '../widgets/app_bar.dart';
import '../widgets/curved_header.dart';
import 'attendance_screen.dart';

class AttendanceListScreen extends StatefulWidget {
  const AttendanceListScreen({super.key});
  static const routeName = '/attendancelist';

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  var _isLoading = false;
  Map<String, dynamic>? _dateData;
  Map<String, String?>? _body;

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
      final data = await ApiService.getAttendanceList(
        classname: _body!['classname'],
        subjectname: _body!['subjectname'],
        token: token,
      );
      if (mounted) {
        setState(() {
          _dateData = data;
          _isLoading = false;
        });
      }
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
                          Align(
                            alignment: const AlignmentDirectional(-0.6, 0),
                            child: Text(
                              'Class Name:    ${_body?["classname"] ?? ""}\nSubject Name: ${_body?["subjectname"] ?? ""}',
                              textAlign: TextAlign.start,
                              style: bodyTextStyle,
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              0, 30, 0, 0),
                          child: _dateData == null
                              ? const Center(child: Text('No data available'))
                              : ListView.builder(
                                  padding: EdgeInsets.zero,
                                  scrollDirection: Axis.vertical,
                                  itemCount: _dateData!.keys.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    final dates = _dateData!.keys.toList();
                                    return InkWell(
                                      onTap: () {
                                        Navigator.of(context).pushNamed(
                                          AttendanceScreen.routeName,
                                          arguments: {
                                            'classname':
                                                _body!['classname'],
                                            'subjectname':
                                                _body!['subjectname'],
                                            'date': dates[index],
                                            'attendance':
                                                _dateData![dates[index]],
                                          },
                                        );
                                      },
                                      child: ListTile(
                                        title: Text(
                                          dates[index],
                                          textAlign: TextAlign.start,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 18,
                                            color: colorPrimary,
                                          ),
                                        ),
                                        trailing: const Icon(
                                          Icons.arrow_forward_ios,
                                          color: Color(0xFF303030),
                                          size: 20,
                                        ),
                                        tileColor: const Color(0xFFF5F5F5),
                                        dense: false,
                                        contentPadding:
                                            const EdgeInsetsDirectional
                                                .fromSTEB(35, 0, 0, 0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(0),
                                        ),
                                      ),
                                    );
                                  },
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
}
