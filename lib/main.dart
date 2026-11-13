import 'screens/focus_screen.dart';
import 'screens/calendar_screen.dart';
import 'data/app_theme.dart';
// bring the calendar screen file. It's used in home below.

import 'package:flutter/material.dart';
// bring Flutter's tools box to use Text, Scaffold, etc.

import 'service/notification.dart';

// bring notification file.
import 'package:flutter/foundation.dart';

import 'backend/supabase_config.dart';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'pace_auth.dart';
import 'screens/welcome_screen.dart';
import 'widgets/nav_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // needed before using phone features at app start.

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await NotificationService.init();
  // turn on notifications. it asks the user for permission on the first run.

  await SupabaseConfig.initialize();

  runApp(const PaceApp());
}

class PaceApp extends StatefulWidget {
  const PaceApp({super.key});

  @override
  State<PaceApp> createState() => _PaceAppState();
}

class _PaceAppState extends State<PaceApp> {
  final ClerkPaceAuth auth = ClerkPaceAuth();

  late Future<String?> session;

  @override
  void initState() {
    super.initState();
    session = auth.restoreSession();
  }

  void refreshSession() {
    setState(() {
      session = auth.restoreSession();
    });
  }

  @override
Widget build(BuildContext context) {
  return ValueListenableBuilder<Color>(
    valueListenable: AppTheme.selectedColor,
    builder: (context, color, child) {
      return MaterialApp(
        title: 'Pace',
        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: color,
          ).copyWith(
            primary: color,
          ),
          primaryColor: color,
        ),

        home: FutureBuilder<String?>(
          future: session,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Startup error: ${snapshot.error}'),
                      ElevatedButton(
                        onPressed: refreshSession,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.data != null) {
              return MainApp(userId: snapshot.data!);
            }

            return WelcomePage(auth: auth);
          },
        ),
      );
    },
  );
}
}

class MainApp extends StatelessWidget {
  final String userId;

  const MainApp({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return GoogleBottomBar(userId: userId);
  }
}
