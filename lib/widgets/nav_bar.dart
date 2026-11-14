import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import '../screens/calendar_screen.dart';
import '../screens/focus_screen.dart';
import '../screens/profile_page.dart';

class GoogleBottomBar extends StatefulWidget {
  final String userId;
  final VoidCallback onLogout;

  const GoogleBottomBar({
    super.key,
    required this.userId,
    required this.onLogout,
  });

  @override
  State<GoogleBottomBar> createState() => _GoogleBottomBarState();
}

class _GoogleBottomBarState extends State<GoogleBottomBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      FocusScreen(userId: widget.userId),
      CalendarScreen(userId: widget.userId),
      ProfilePage1(
        userId: widget.userId,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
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
    icon: const Icon(Icons.person),
    title: const Text("Profile"),
    selectedColor: Colors.teal,
  ),
];
