import 'package:flutter/material.dart';

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: Colors.pink.shade100,
    onPrimary: Colors.grey.shade900,
    secondary: Colors.grey.shade800,
    onSecondary: Colors.grey.shade900,
    error: Colors.red,
    onError: Colors.grey.shade900,
    surface: Colors.grey.shade900,
    onSurface: Colors.white,
  ),
  appBarTheme: AppBarTheme(
    color: Colors.grey.shade900,
  ),
  dividerColor: Colors.grey.shade700,
  cardColor: Colors.grey.shade800,
  shadowColor: const Color(0xFFE0E0E0),
  useMaterial3: true,
);

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    primary: Colors.pink.shade100,
    onPrimary: Colors.grey.shade100,
    secondary: Colors.grey.shade200,
    onSecondary: Colors.black,
    error: Colors.red,
    onError: Colors.grey.shade100,
    surface: Colors.grey.shade100,
    onSurface: Colors.black,
  ),
  appBarTheme: const AppBarTheme(
    color: Colors.black,
  ),
  dividerColor: Colors.grey.shade500,
  cardColor: Colors.grey.shade200,
  shadowColor: const Color(0xFFE0E0E0),
  useMaterial3: true,
);
