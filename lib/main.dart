import 'dart:developer';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/widgets/animated_sequence_overlay.dart';

@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();

  // Intercept and print all Flutter framework errors to the terminal
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    log('Overlay Error caught: ${details.exception}',
        error: details.exception, stackTrace: details.stack);
  };

  // Intercept uncaught asynchronous errors
  PlatformDispatcher.instance.onError = (error, stack) {
    log('Overlay Async Error: $error', error: error, stackTrace: stack);
    return true;
  };

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnimatedSequenceOverlay(),
    ),
  );
}

void main() {
  // Main app level error logging
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    log('Main App Error caught: ${details.exception}',
        error: details.exception, stackTrace: details.stack);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Floating Gatekeeper',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}