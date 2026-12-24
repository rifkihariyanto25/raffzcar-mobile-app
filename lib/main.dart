import 'package:flutter/material.dart';

import 'api.dart';
import 'screens/auth_screen.dart';

void main() {
  runApp(RaffzCarApp(api: Api()));
}

class RaffzCarApp extends StatelessWidget {
  final Api api;
  const RaffzCarApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RAFFZ CAR 2.0',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        inputDecorationTheme:
            const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      home: AuthScreen(api: api),
    );
  }
}
