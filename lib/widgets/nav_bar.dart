import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import '../screens/calendar_screen.dart';
import '../screens/focus_screen.dart';
import '../screens/profile_page.dart';
import '../screens/reminder_screen.dart';

class GoogleBottomBar extends StatefulWidget {
  const GoogleBottomBar({super.key});

  @override
  State<GoogleBottomBar> createState() => _GoogleBottomBarState();
}

class _GoogleBottomBarState extends State<GoogleBottomBar> {
  int _selectedIndex = 0;

  // The screens that the navigation bar will display
  final List<Widget> screens = [
    const FocusScreen(),
    const CalendarScreen(),
    const ReminderScreen(taskTitle: 'Sit at your desk and open the assignment file'),
    const ProfilePage1(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Display the currently selected screen
      body: screens[_selectedIndex],

      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xff6200ee),
        unselectedItemColor: const Color(0xff757575),

        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },

        items: _navBarItems,
      ),
    );
  }
}

final _navBarItems = [
  SalomonBottomBarItem(
    icon: const Icon(Icons.center_focus_strong),
    title: const Text("Focus"),
    selectedColor: Colors.purple,
  ),
  SalomonBottomBarItem(
    icon: const Icon(Icons.calendar_month),
    title: const Text("Calendar"),
    selectedColor: Colors.green,
  ),
  SalomonBottomBarItem(
    icon: const Icon(Icons.notifications),
    title: const Text("Reminders"),
    selectedColor: Colors.orange,
  ),
  SalomonBottomBarItem(
    icon: const Icon(Icons.person),
    title: const Text("Profile"),
    selectedColor: Colors.teal,
  ),
];