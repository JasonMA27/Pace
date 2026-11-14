
import 'package:flutter/material.dart';

import '../pace_auth.dart';
import 'login_page.dart';

const ink = Color(0xFF303633);
const mint = Color(0xFFE5E9E4);
const green = Color(0xFF91A18F);
const teal = Color(0xFF91A18F);

class WelcomePage extends StatelessWidget {
  final PaceAuth auth;
  final ValueChanged<String> onLogin;

  const WelcomePage({
    super.key,
    required this.auth,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: green,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Welcome screen background image.
          Image.asset(
            'assets/pace_welcome.png',
            fit: BoxFit.cover,
            errorBuilder: (_, error, stackTrace) {
              return const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      green,
                      Color(0xFF6B786A),
                    ],
                  ),
                ),
              );
            },
          ),

          // Dark overlay for text visibility.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x77000000),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 4),

                  // Pace logo.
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
                    'A quieter way to move through your\n'
                    'day, one gentle moment at a time.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      height: 1.5,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Get Started button.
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
                        minimumSize: const Size(
                          double.infinity,
                          54,
                        ),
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
                                // Update the authenticated session in PaceApp.
                                onLogin(userId);

                                // Close the Login screen to reveal MainApp.
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          ),
                        );
                      },

                      child: const Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Get started'),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
