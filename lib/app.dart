import 'package:flutter/material.dart';

import 'screens/admin_main_screen.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gate Pass Admin',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        fontFamily: 'Roboto',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AdminMainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
