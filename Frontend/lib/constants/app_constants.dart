import 'package:flutter/material.dart';

const String backendUrl = "http://127.0.0.1:5000";

const Color colorPrimary = Color(0xFF265784);
const Color colorSecondary = Color(0xFFEA734D);
const Color colorTertiary = Color(0x8888B740);

const Color colorPrimaryLight = Color(0x3F265784);
const Color colorPrimaryMuted = Color(0x7F265784);

const TextStyle appTitleStyle = TextStyle(
  fontFamily: 'Poppins',
  color: Colors.white,
  fontSize: 30,
);

const TextStyle cardLabelStyle = TextStyle(
  fontFamily: 'Poppins',
  color: colorSecondary,
  fontSize: 18,
  fontWeight: FontWeight.w600,
);

const TextStyle bodyTextStyle = TextStyle(
  fontFamily: 'Poppins',
  color: colorPrimary,
  fontSize: 18,
  fontWeight: FontWeight.normal,
);

final Map<int, Color> primarySwatchMap = {
  50: const Color.fromRGBO(38, 87, 132, .1),
  100: const Color.fromRGBO(38, 87, 132, .2),
  200: const Color.fromRGBO(38, 87, 132, .3),
  300: const Color.fromRGBO(38, 87, 132, .4),
  400: const Color.fromRGBO(38, 87, 132, .5),
  500: const Color.fromRGBO(38, 87, 132, .6),
  600: const Color.fromRGBO(38, 87, 132, .7),
  700: const Color.fromRGBO(38, 87, 132, .8),
  800: const Color.fromRGBO(38, 87, 132, .9),
  900: const Color.fromRGBO(38, 87, 132, 1),
};
