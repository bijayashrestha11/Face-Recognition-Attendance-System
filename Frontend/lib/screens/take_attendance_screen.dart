import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/auth.dart';
import '../services/api_service.dart';
import '../widgets/app_bar.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key});
  static const routeName = '/takeattendance';

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  var _isLoading = false;
  String? _error;
  Map<String, dynamic>? _body;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _body = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final token = Provider.of<Auth>(context, listen: false).token;
    try {
      await ApiService.takeAttendance(
        classname: _body!['classname'],
        subjectname: _body!['subjectname'],
        time: _body!['time'],
        token: token,
      );
      if (mounted) setState(() => _isLoading = false);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = error.toString();
        });
      }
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
          : _error != null
              ? Center(
                  child: Text(
                    'Error: $_error',
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      if (_body != null)
                        Image.network(
                          '$backendUrl/api/getstream/${double.parse("${_body!["time"]}")}',
                          width: MediaQuery.of(context).size.width,
                          fit: BoxFit.fitWidth,
                        ),
                    ],
                  ),
                ),
    );
  }
}
