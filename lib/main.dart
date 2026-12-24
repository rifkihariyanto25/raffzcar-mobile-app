import 'package:flutter/material.dart';

import 'api.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(RaffzCarApp(api: Api()));
}

class RaffzCarApp extends StatefulWidget {
  final Api api;
  const RaffzCarApp({super.key, required this.api});

  @override
  State<RaffzCarApp> createState() => _RaffzCarAppState();
}

class _RaffzCarAppState extends State<RaffzCarApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final Future<bool> _session = widget.api.restore();

  @override
  void initState() {
    super.initState();
    widget.api.onExpired = () {
      _navigator.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => AuthScreen(api: widget.api)),
          (_) => false);
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RAFFZ CAR 2.0',
      navigatorKey: _navigator,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        inputDecorationTheme:
            const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      home: FutureBuilder<bool>(
        future: _session,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.data == true
              ? HomeScreen(api: widget.api)
              : AuthScreen(api: widget.api);
        },
      ),
    );
  }
}
