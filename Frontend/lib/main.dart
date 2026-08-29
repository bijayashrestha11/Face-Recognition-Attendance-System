import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'providers/auth.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/take_attendance_screen.dart';
import 'screens/student_info_screen.dart';
import 'screens/add_train_student_screen.dart';
import 'screens/attendance_list_screen.dart';
import 'screens/attendance_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => Auth(),
      child: Consumer<Auth>(
        builder: (context, auth, _) => MaterialApp(
          title: 'Attendance System',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: MaterialColor(0xFF265784, primarySwatchMap),
          ),
          home: auth.isAuth
              ? const DashboardScreen()
              : const LoginScreen(),
          routes: {
            LoginScreen.routeName: (ctx) => const LoginScreen(),
            RegisterScreen.routeName: (ctx) => const RegisterScreen(),
            DashboardScreen.routeName: (ctx) => const DashboardScreen(),
            TakeAttendanceScreen.routeName: (ctx) =>
                const TakeAttendanceScreen(),
            StudentInfoScreen.routeName: (ctx) => const StudentInfoScreen(),
            AddTrainStudentScreen.routeName: (ctx) =>
                const AddTrainStudentScreen(),
            AttendanceListScreen.routeName: (ctx) =>
                const AttendanceListScreen(),
            AttendanceScreen.routeName: (ctx) => const AttendanceScreen(),
          },
        ),
      ),
    );
  }
}
