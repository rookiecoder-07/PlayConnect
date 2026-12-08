import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Ensure Flutter bindings are ready before async Firebase initialization.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using platform-specific configuration from firebase_options.dart.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Apply dark status and navigation bar styling to match the app theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF16191E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const PlayConnectApp());
}
