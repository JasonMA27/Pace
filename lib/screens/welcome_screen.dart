import 'package:flutter/material.dart';
import 'package:pace/main.dart';
import '../screens/calendar_screen.dart';

import '../pace_auth.dart';
import 'login_page.dart';

const ink = Color(0xFF303633);
const mint = Color(0xFFE5E9E4);
const green = Color(0xFF91A18F);
const teal = Color(0xFF91A18F);


class WelcomePage extends StatelessWidget {

  final PaceAuth auth;

  const WelcomePage({super.key, required this.auth});

  @override

  Widget build(BuildContext context) => Scaffold(

        backgroundColor: green,

        body: Stack(fit: StackFit.expand, children: [

          // Add the original Figma photograph at this path for an exact match.

          Image.asset('assets/pace_welcome.png', fit: BoxFit.cover,

              errorBuilder: (_, __, ___) => const DecoratedBox(

                decoration: BoxDecoration(gradient: LinearGradient(

                  begin: Alignment.topLeft, end: Alignment.bottomRight,

                  colors: [green, Color(0xFF6B786A)],

                )),

              )),

          const DecoratedBox(decoration: BoxDecoration(

            gradient: LinearGradient(begin: Alignment.topCenter,

              end: Alignment.bottomCenter,

              colors: [Colors.transparent, Color(0x77000000)]),

          )),

SafeArea(
  child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(flex: 4),
        const Text(
          'Pace.',
          style: TextStyle(
            fontSize: 88,
            fontWeight: FontWeight.w300,
            color: Colors.white,
            height: 1,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'A quieter way to move through your\nday, one gentle moment at a time.',
          style: TextStyle(color: Colors.white, fontSize: 17, height: 1.5),
        ),
        const Spacer(flex: 3),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0x557C857F),
            borderRadius: BorderRadius.circular(26),
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LoginPage(
                    auth: auth,
                    onLoginSuccess: (userId) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => MainApp(userId: userId),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Get started'),
                Icon(Icons.arrow_forward),
              ],
            ),
          ),
        ), // closes Container
        const SizedBox(height: 20),
      ], // closes children list
    ), // closes Column
  ), // closes Padding
), // closes SafeArea
]), // closes Stack's children list and Stack
); // closes Scaffold
} // closes WelcomePage
