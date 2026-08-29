import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/auth.dart';

class SmartAttendanceAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool showLogout;
  final bool showBackButton;

  const SmartAttendanceAppBar({
    super.key,
    this.showLogout = true,
    this.showBackButton = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(120);

  void _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (alertContext) {
        return AlertDialog(
          title: const Text('Are you sure to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(alertContext, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(alertContext, true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      Provider.of<Auth>(context, listen: false).logout();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: colorPrimary,
      automaticallyImplyLeading: showBackButton,
      flexibleSpace: Container(
        padding: const EdgeInsets.only(right: 20, bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            const Align(
              alignment: AlignmentDirectional(-0.5, 0),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 45, 0, 0),
                child: Text('Smart \nAttendance', style: appTitleStyle),
              ),
            ),
            if (showLogout)
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => _handleLogout(context),
                  child: const Icon(Icons.logout, color: Colors.white, size: 25),
                ),
              ),
          ],
        ),
      ),
      actions: [
        Align(
          alignment: const AlignmentDirectional(0, 0.15),
          child: InkWell(
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/dashboard',
                (route) => false,
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(0),
              child: Image.asset(
                'assets/images/2123.png',
                width: MediaQuery.of(context).size.width * 0.2,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
      elevation: 0,
    );
  }
}
