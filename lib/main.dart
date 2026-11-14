
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'data/app_theme.dart';
import 'backend/powersync_database.dart';
import 'backend/supabase_config.dart';

import 'service/notification.dart';

import 'pace_auth.dart';
import 'screens/welcome_screen.dart';
import 'widgets/nav_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure SQLite for Flutter Web.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Initialize notifications.
  await NotificationService.init();

  // Initialize Supabase.
  await SupabaseConfig.initialize();

  // Initialize the local PowerSync database.
  await PacePowerSyncDatabase.initialize();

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

    // Restore the user's existing Clerk session.
    session = auth.restoreSession();
  }

  // Check the current authentication session again.
  void refreshSession() {
    setState(() {
      session = auth.restoreSession();
    });
  }

  // Called after a successful login.
  void handleLogin(String userId) {
    setState(() {
      session = Future<String?>.value(userId);
    });
  }

  // Called after a successful logout.
  void handleLogout() {
    setState(() {
      session = Future<String?>.value(null);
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

          // Dynamic app theme.
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: color,
            ).copyWith(
              primary: color,
            ),
            primaryColor: color,
          ),

          // Determine which screen to display.
          home: FutureBuilder<String?>(
            future: session,
            builder: (context, snapshot) {
              // Wait for Clerk session restoration.
              if (snapshot.connectionState !=
                  ConnectionState.done) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              // Handle startup errors.
              if (snapshot.hasError) {
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Startup error: ${snapshot.error}',
                        ),
                        ElevatedButton(
                          onPressed: refreshSession,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // User is authenticated.
              if (snapshot.data != null) {
                return MainApp(
                  userId: snapshot.data!,
                  onLogout: handleLogout,
                );
              }

              // User is not authenticated.
              return WelcomePage(
                auth: auth,
                onLogin: handleLogin,
              );
            },
          ),
        );
      },
    );
  }
}

// Main application after authentication.
class MainApp extends StatelessWidget {
  final String userId;
  final VoidCallback onLogout;

  const MainApp({
    super.key,
    required this.userId,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return GoogleBottomBar(
      userId: userId,
      onLogout: onLogout,
    );
  }
}
