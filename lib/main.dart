import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeApp();

  runApp(
    const ProviderScope(
      child: MemoraeApp(),
    ),
  );
}

/// Performs application-level startup initialization before [runApp].
Future<void> _initializeApp() async {
  // Reserved for future startup setup (e.g., local storage, preferences).
}
