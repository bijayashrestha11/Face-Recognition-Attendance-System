import 'package:flutter/material.dart';

void showErrorDialog(String message, BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        'An Error Occurred!',
        style: TextStyle(color: Colors.red),
      ),
      content: Text(message),
      actions: <Widget>[
        ElevatedButton(
          child: const Text('Okay'),
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    ),
  );
}
