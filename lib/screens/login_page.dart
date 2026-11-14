
import 'package:flutter/material.dart';

import '../pace_auth.dart';

const ink = Color(0xFF303633);
const mint = Color(0xFFE5E9E4);
const green = Color(0xFF91A18F);
const teal = Color(0xFF91A18F);

class LoginPage extends StatefulWidget {
  final PaceAuth auth;
  final ValueChanged<String> onLoginSuccess;

  const LoginPage({
    super.key,
    required this.auth,
    required this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool hidden = true;
  bool remember = false;
  bool busy = false;
  bool registering = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    final address = value?.trim() ?? '';

    if (!RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(address)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String readableError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('Error: ', '');
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> verifyRegistration() async {
    final auth = widget.auth;

    if (auth is! ClerkPaceAuth) return;

    final controller = TextEditingController();

    final code = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify your email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the verification code sent to your email.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Verification code',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                controller.text.trim(),
              );
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );
    controller.dispose();

    if (!mounted || code == null || code.isEmpty) return;

    if (busy) return;

    setState(() => busy = true);

    try {
      final userId = await auth.verifyEmail(code);

      if (!mounted) return;

      widget.onLoginSuccess(userId);
    } catch (error) {
      showMessage(readableError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> perform(
    Future<void> Function() action, {
    VoidCallback? onSuccess,
  }) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      await action();

      if (!mounted) return;

      if (onSuccess != null) {
        onSuccess();
      } else {
        showMessage(
          registering
              ? 'Account created.'
              : 'Action completed.',
        );
      }
    } catch (error) {
      showMessage(readableError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> performLogin() async {
    if (busy) return;

    setState(() => busy = true);

    try {
      final userId = await widget.auth.login(
        email.text.trim(),
        password.text,
        remember,
      );

      if (!mounted) return;

      widget.onLoginSuccess(userId);
    } catch (error) {
      showMessage(readableError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void submit() {
    if (busy) return;

    if (!form.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    if (registering) {
      perform(
        () => widget.auth.register(
          name.text.trim(),
          email.text.trim(),
          password.text,
        ),
        onSuccess: () {
          verifyRegistration();
        },
      );
    } else {
      performLogin();
    }
  }

  // ------------------------------------------
  // FORGOT PASSWORD: STEP 1
  // Request a verification code from Clerk.
  // ------------------------------------------

  Future<void> reset() async {
    final auth = widget.auth;

    if (auth is! ClerkPaceAuth) {
      showMessage('Password recovery is unavailable.');
      return;
    }

    final emailController = TextEditingController(
      text: email.text.trim(),
    );

    final resetEmailForm = GlobalKey<FormState>();

    final address = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Forgot password?'),
        content: Form(
          key: resetEmailForm,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your email address and we will '
                'send you a verification code.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (resetEmailForm.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  emailController.text.trim(),
                );
              }
            },
            child: const Text('Send code'),
          ),
        ],
      ),
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    emailController.dispose();

    if (!mounted || address == null) return;

    setState(() => busy = true);

    try {
      await auth.resetPassword(address);

      if (!mounted) return;

      setState(() => busy = false);

      await showPasswordResetCodeDialog(auth);
    } catch (error) {
      showMessage(readableError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // ------------------------------------------
  // FORGOT PASSWORD: STEP 2
  // Verify the code and set a new password.
  // ------------------------------------------

  Future<void> showPasswordResetCodeDialog(
    ClerkPaceAuth auth,
  ) async {
    final codeController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final resetFormKey = GlobalKey<FormState>();

    bool hideNewPassword = true;
    bool hideConfirmPassword = true;
    bool submitting = false;

    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Create new password'),
              content: SingleChildScrollView(
                child: Form(
                  key: resetFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Enter the verification code sent '
                        'to your email and choose a new password.',
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: codeController,
                        enabled: !submitting,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Verification code',
                          prefixIcon: Icon(
                            Icons.verified_user_outlined,
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Enter your verification code';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: newPasswordController,
                        enabled: !submitting,
                        obscureText: hideNewPassword,
                        decoration: InputDecoration(
                          labelText: 'New password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                hideNewPassword =
                                    !hideNewPassword;
                              });
                            },
                            icon: Icon(
                              hideNewPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter a new password';
                          }

                          if (value.length < 8) {
                            return 'Use at least 8 characters';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: confirmPasswordController,
                        enabled: !submitting,
                        obscureText: hideConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm new password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                hideConfirmPassword =
                                    !hideConfirmPassword;
                              });
                            },
                            icon: Icon(
                              hideConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value !=
                              newPasswordController.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.pop(
                            dialogContext,
                            false,
                          ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!resetFormKey.currentState!
                              .validate()) {
                            return;
                          }

                          setDialogState(() {
                            submitting = true;
                          });

                          try {
                            await auth.confirmPasswordReset(
                              codeController.text.trim(),
                              newPasswordController.text,
                            );

                            // Recovery can create a Clerk session.
                            // Sign out so the user logs in again.
                            await auth.logout();

                            if (!dialogContext.mounted) return;

                            Navigator.pop(
                              dialogContext,
                              true,
                            );
                          } catch (error) {
                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  readableError(error),
                                ),
                              ),
                            );

                            setDialogState(() {
                              submitting = false;
                            });
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Reset password'),
                ),
              ],
            );
          },
        );
      },
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    codeController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    if (!mounted) return;

    if (completed == true) {
      password.clear();

      showMessage(
        'Password reset successfully! '
        'Log in with your new password.',
      );
    }
  }

  void info(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  InputDecoration fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: green,
          width: 1.5,
        ),
      ),
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: green,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 440,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pace.',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => info(
                              'Need help?',
                              'Enter your email and password '
                              'to log in. Use Forgot password '
                              'to reset your password, or '
                              'Create an account to register.',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  const Color(0xFF3B6D48),
                            ),
                            icon: const Icon(
                              Icons.help_outline,
                              size: 16,
                            ),
                            label: const Text('Need help?'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // LOGIN CARD
                      Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: mint,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Form(
                          key: form,
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '•  WELCOME BACK',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7C857F),
                                  letterSpacing: 1,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                registering
                                    ? 'Create your\nspace'
                                    : 'Log in to your\nspace',
                                style: const TextStyle(
                                  fontSize: 32,
                                  height: 1.1,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Take a quiet moment for yourself. '
                                'Your\ndaily practices are waiting.',
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: Color(0xFF7C857F),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // NAME FIELD FOR REGISTRATION
                              if (registering) ...[
                                const Text(
                                  'Name',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: name,
                                  enabled: !busy,
                                  textInputAction:
                                      TextInputAction.next,
                                  validator: (value) {
                                    if (registering &&
                                        (value == null ||
                                            value.trim().isEmpty)) {
                                      return 'Enter your name';
                                    }
                                    return null;
                                  },
                                  decoration: fieldDecoration(
                                    hint: 'Your name',
                                    icon: Icons.person_outline,
                                  ),
                                ),
                                const SizedBox(height: 18),
                              ],

                              // EMAIL FIELD
                              const Text(
                                'Email address',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                controller: email,
                                validator: validateEmail,
                                enabled: !busy,
                                keyboardType:
                                    TextInputType.emailAddress,
                                textInputAction:
                                    TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.email,
                                ],
                                decoration: fieldDecoration(
                                  hint: 'you@example.com',
                                  icon: Icons.mail_outline,
                                ),
                              ),

                              const SizedBox(height: 18),

                              // PASSWORD FIELD
                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              TextFormField(
                                controller: password,
                                enabled: !busy,
                                obscureText: hidden,
                                autofillHints: [
                                  registering
                                      ? AutofillHints.newPassword
                                      : AutofillHints.password,
                                ],
                                onFieldSubmitted: (_) => submit(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter your password';
                                  }

                                  if (registering &&
                                      value.length < 8) {
                                    return 'Use at least 8 characters';
                                  }

                                  return null;
                                },
                                decoration: fieldDecoration(
                                  hint: '••••••••',
                                  icon: Icons.lock_outline,
                                  suffixIcon: IconButton(
                                    tooltip: hidden
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () {
                                      setState(() {
                                        hidden = !hidden;
                                      });
                                    },
                                    icon: Icon(
                                      hidden
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // REMEMBER ME + FORGOT PASSWORD
                              if (!registering)
                                Wrap(
                                  alignment:
                                      WrapAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Checkbox(
                                          value: remember,
                                          onChanged: busy
                                              ? null
                                              : (value) {
                                                  setState(() {
                                                    remember =
                                                        value ?? false;
                                                  });
                                                },
                                        ),
                                        const Text(
                                          'Remember me',
                                          style: TextStyle(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    TextButton(
                                      onPressed: busy ? null : reset,
                                      child: const Text(
                                        'Forgot password?',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                              const SizedBox(height: 12),

                              // LOGIN / REGISTER BUTTON
                              ElevatedButton(
                                onPressed: busy ? null : submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: green,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(
                                    double.infinity,
                                    50,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                ),
                                child: busy
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        registering
                                            ? 'Create account  →'
                                            : 'Log in  →',
                                      ),
                              ),

                              const SizedBox(height: 16),

                              const Row(
                                children: [
                                  Expanded(child: Divider()),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text('or'),
                                  ),
                                  Expanded(child: Divider()),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // GOOGLE SIGN-IN
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => perform(
                                          widget.auth.googleSignIn,
                                        ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFFBBC5BA),
                                  foregroundColor: green,
                                  minimumSize: const Size(
                                    double.infinity,
                                    50,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Text(
                                  'G',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                label: const Text(
                                  'Continue with Google',
                                ),
                              ),

                              const SizedBox(height: 12),

                              // SWITCH LOGIN / REGISTRATION
                              Center(
                                child: TextButton(
                                  onPressed: busy
                                      ? null
                                      : () {
                                          setState(() {
                                            registering = !registering;
                                            password.clear();
                                            form.currentState!.reset();
                                          });
                                        },
                                  child: Text(
                                    registering
                                        ? 'Already have an account? Log in'
                                        : 'New to Pace.? Create an account',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // FOOTER
                      Wrap(
                        crossAxisAlignment:
                            WrapCrossAlignment.center,
                        children: [
                          const Text(
                            '© 2026 Pace.',
                            style: TextStyle(fontSize: 12),
                          ),
                          TextButton(
                            onPressed: () => info(
                              'Privacy',
                              'Privacy policy content has not '
                              'been supplied.',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  const Color(0xFF3B6D48),
                            ),
                            child: const Text('Privacy'),
                          ),
                          TextButton(
                            onPressed: () => info(
                              'Terms',
                              'Terms of service content has not '
                              'been supplied.',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  const Color(0xFF3B6D48),
                            ),
                            child: const Text('Terms'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
