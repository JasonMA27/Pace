import 'screens/focus_screen.dart';
import 'screens/calendar_screen.dart';
// bring the calendar screen file. It's used in home below.

import 'package:flutter/material.dart';
// bring the Flutter screen tool box. Without this, you can't use Text, Scaffold, etc.

import 'package:flutter/material.dart';
// bring Flutter's tools box to use Text, Scaffold, etc.

import 'widgets/nav_bar.dart';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MainApp());
}
// end of main.

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pace',
      home: const GoogleBottomBar(),
      title: 'Pace.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A9A86)),
      ),
      home: const CalendarScreen(),
// FocusScreen() -> CalendarScreen(). This is for testing. To see the Focus Screen, change it back to FocusScreen().
    );
  }
}
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8A9A86)),
      ),
    );
  }
}

