import 'package:flutter/material.dart';

void entry() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CoreLogicApp());
}

class CoreLogicApp extends StatelessWidget {
  const CoreLogicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wings Dashboard',
      home: Scaffold(
        body: Center(
          child: Text('Wings Dashboard'),
        ),
      ),
    );
  }
}
