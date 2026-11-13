import 'package:flutter/material.dart';

import '../pace_auth.dart';

const ink = Color(0xFF303633);
const mint = Color(0xFFE5E9E4);
const green = Color(0xFF91A18F);
const teal = Color(0xFF91A18F);


class LoginPage extends StatefulWidget {

  final PaceAuth auth;
  final ValueChanged<String> onLoginSuccess;

  const LoginPage({ super.key, required this.auth,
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

  bool hidden = true, remember = false, busy = false, registering = false;

  @override 

  void dispose() {name.dispose();email.dispose(); password.dispose(); super.dispose(); }



  String? validateEmail(String? value) =>

      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')

          ? null : 'Enter a valid email address';

Future<void> verifyRegistration() async {
  final auth = widget.auth;

  if (auth is! ClerkPaceAuth) return;

  final controller = TextEditingController();

  final code = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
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
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(ctx, controller.text.trim());
          },
          child: const Text('Verify'),
        ),
      ],
    ),
  );

  controller.dispose();

  if (code == null || code.isEmpty) return;

  await perform(() async {
    final userId = await auth.verifyEmail(code);

    if (!mounted) return;

    widget.onLoginSuccess(userId);
  });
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            registering
                ? 'Account created. You can log in now.'
                : 'Action completed.',
          ),
        ),
      );
    }
  } catch (error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
      ),
    );
  } finally {
    if (mounted) setState(() => busy = false);
  }
} // perform ends here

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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
      ),
    );
  } finally {
    if (mounted) setState(() => busy = false);
  }
}



void submit() {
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



  Future<void> reset() async {

    final controller = TextEditingController(text: email.text);

    final key = GlobalKey<FormState>();

    final address = await showDialog<String>(context: context, builder: (ctx) =>

      AlertDialog(title: const Text('Reset your password'),

        content: Form(key: key, child: TextFormField(controller: controller,

          keyboardType: TextInputType.emailAddress, validator: validateEmail,

          decoration: const InputDecoration(labelText: 'Email address'))),

        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),

          TextButton(onPressed: () {

            if (key.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());

          }, child: const Text('Send reset link'))]));

    // Dispose after the closing dialog animation releases its text field.

    await Future<void>.delayed(const Duration(milliseconds: 300));

    controller.dispose();

    if (!mounted || address == null) return;

    perform(() => widget.auth.resetPassword(address));

  }



  void info(String title, String body) => showDialog<void>(context: context,

    builder: (ctx) => AlertDialog(title: Text(title), content: Text(body),

      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))]));



  @override

  Widget build(BuildContext context) => Scaffold(
    
    backgroundColor: green,
    
    body: SafeArea(

    child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(

      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),

      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),

        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

            const Text('Pace.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),

            TextButton.icon(onPressed: () => info('Need help?',

              'Enter your email and password to log in. Use Forgot password to request a reset link, or Create an account to register.'),
              style: TextButton.styleFrom(
              foregroundColor: Color(0xFF3B6D48), 
            ),

              icon: const Icon(Icons.help_outline, size: 16), label: const Text('Need help?')),

          ]),

          const SizedBox(height: 30),

          Container(padding: const EdgeInsets.all(26),

            decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(28)),

            child: Form(key: form, child: Column(crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                const Text('•  WELCOME BACK', style: TextStyle(fontSize: 11,

                  fontWeight: FontWeight.bold, color: Color(0xFF7C857F), letterSpacing: 1)),

                const SizedBox(height: 12),

                Text(registering ? 'Create your\nspace' : 'Log in to your\nspace',

                  style: const TextStyle(fontSize: 32, height: 1.1, fontWeight: FontWeight.w400)),

                const SizedBox(height: 14),

                const Text('Take a quiet moment for yourself. Your\ndaily practices are waiting.',

                  style: TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF7C857F))),

                const SizedBox(height: 24),

                if (registering) ...[
                  const Text('Name', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: name,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (registering && (value == null || value.trim().isEmpty)) {
                        return 'Enter your name';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      hintText: 'Your name',
                      labelText: 'Name',
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                 const Text('Email address', style: TextStyle(fontWeight: FontWeight.w600)),

                const SizedBox(height: 8),

                TextFormField(controller: email, validator: validateEmail, enabled: !busy,

                  keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next,

                  autofillHints: const [AutofillHints.email],

                  decoration: InputDecoration(
                  hintText: 'you@example.com',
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
                    borderSide: BorderSide(color: green, width: 1.5),
                  ),
                  prefixIcon: const Icon(Icons.mail_outline, size: 20),
                ),
                ),

                const SizedBox(height: 18),

                const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),

                const SizedBox(height: 8),

                TextFormField(controller: password, enabled: !busy, obscureText: hidden,

                  autofillHints: [registering ? AutofillHints.newPassword : AutofillHints.password],

                  onFieldSubmitted: (_) => submit(),

                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your password'

                    : registering && v.length < 8 ? 'Use at least 8 characters' : null,

                decoration: InputDecoration(
                hintText: '••••••••',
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
                  borderSide: BorderSide(color: green, width: 1.5),
                ),
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  tooltip: hidden ? 'Show password' : 'Hide password',
                  onPressed: () => setState(() => hidden = !hidden),
                  icon: Icon(
                    hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              ),

                const SizedBox(height: 8),

                if (!registering) Wrap(alignment: WrapAlignment.spaceBetween,

                  crossAxisAlignment: WrapCrossAlignment.center, children: [

                    Row(mainAxisSize: MainAxisSize.min, children: [

                      Checkbox(value: remember, onChanged: busy ? null : (v) => setState(() => remember = v!)),

                      const Text('Remember me', style: TextStyle(fontSize: 12)),

                    ]),

                    TextButton(onPressed: busy ? null : reset, child: const Text('Forgot password?', style: TextStyle(fontSize: 12))),

                  ]),

                const SizedBox(height: 12),

                ElevatedButton(onPressed: busy ? null : submit,

                  style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(registering ? 'Create account  →' : 'Log in  →'),
              ),
            


                const SizedBox(height: 16),

                const Row(children: [Expanded(child: Divider()), Padding(

                  padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or')),

                  Expanded(child: Divider())]),

                const SizedBox(height: 16),

                OutlinedButton.icon(onPressed: busy ? null : () => perform(widget.auth.googleSignIn),

                  style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFBBC5BA),

                    foregroundColor: green,

                    minimumSize: const Size(double.infinity, 50),

                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),

                  icon: const Text('G', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),

                  label: const Text('Continue with Google')),

                const SizedBox(height: 12),

                Center(child: TextButton(onPressed: busy ? null : () => setState(() {

                    registering = !registering; password.clear(); form.currentState!.reset();

                  }), child: Text(registering ? 'Already have an account? Log in' : 'New to Pace.? Create an account'))),

              ])),

          ),

          const SizedBox(height: 24),

          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [

            const Text('© 2026 Pace.', style: TextStyle(fontSize: 12)),

            TextButton(onPressed: () => info('Privacy', 'Privacy policy content has not been supplied.'), style: TextButton.styleFrom(
            foregroundColor: Color(0xFF3B6D48), 
             ), child: const Text('Privacy')),

            TextButton(onPressed: () => info('Terms', 'Terms of service content has not been supplied.'),style: TextButton.styleFrom(
            foregroundColor: Color(0xFF3B6D48), 
          ), child: const Text('Terms')),

          ]),

        ])),

      ),

    )),

  ));

}
