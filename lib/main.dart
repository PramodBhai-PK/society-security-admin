import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/admin_app_state.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AdminAppState()..initialize(),
      child: const AdminApp(),
    ),
  );
}
