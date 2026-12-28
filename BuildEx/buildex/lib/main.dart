import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // BuildExApp (app.dart) provides the MaterialApp, routes, and the
  // SplashScreen, which checks FirebaseAuth and routes to Sign In or
  // My Projects on startup.
  runApp(const BuildExApp());
}
