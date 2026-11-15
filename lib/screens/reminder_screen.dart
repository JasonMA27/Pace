import 'dart:async';
import 'package:flutter/material.dart';
// same 3 imports as the focus screen. timer, same-width numbers, screen parts.

import '../service/notification.dart';
// the phone notification helper. it sends a notification even when the app is closed.

class ReminderScreen extends StatefulWidget {
// the reminder screen. the time left keeps changing, so it is a StatefulWidget.

  final String taskTitle;
// the next task title to show on this screen. the focus screen gives it.

  const ReminderScreen({super.key, required this.taskTitle});
// how to make this screen. taskTitle is required.

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
// make the memory box for the changing values.
}

class _ReminderScreenState extends State<ReminderScreen> {
  static const Color ink = Color(0xFF2C302E);
// same color name as the focus screen. ink is the text color.
// the background and the ring use the app color from the settings, so they change when the user changes the app color.

  // length of timer duration (specified by the user in settings)
  static Duration _total = Duration(minutes: 10); // make this dynamic

  late Duration _remaining;
// the time left. late means it is empty now, but it will be filled before it is used. (it is filled in initState below)

  Timer? _timer;
// the timer that ticks every second. ? means it might be null.

  bool get _finished => _remaining <= Duration.zero;
// tells if the waiting time is over. true when the time left is 0 or less. bool is a true or false value.

  @override
  void initState() {
// runs once when this screen is made.
    super.initState();
    _remaining = _total;
// start with the full waiting time left.
    NotificationService.scheduleReminder(taskTitle: widget.taskTitle, after: _total);
// ask the phone to show a notification when the waiting time is over. the phone keeps this even if the app is closed.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
// run the code inside the braces every second.
      if (_finished) return;
// if the time is already over, do nothing.
      setState(() => _remaining -= const Duration(seconds: 1));
// take 1 second off the time left, and draw the screen again.
      if (_finished) {
// if the time just reached 0
        _timer?.cancel();
// turn off the timer. it does not need to run anymore.
        // the phone notification was already scheduled in initState, so nothing more is needed here.
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
// turn off the timer when this screen closes. if not, it keeps running even without the screen.
    super.dispose();
  }

  String get _timeText {
// makes the time left into text like 28:30.
    final m = _remaining.inMinutes.toString().padLeft(2, '0');
// the minutes left (1710 seconds -> 28), with 2 digits.
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
// the seconds left after the full minutes (1710 % 60 = 30), with 2 digits.
    return '$m:$s';
// the text, like 28:30.
  }

// prompts the user to change the timer duration if needed 
void _showDurationDialog() {
  final controller = TextEditingController(
    text: _total.inMinutes.toString(),
  );

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Change Timer Duration'),

        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Duration (minutes)',
            hintText: 'Enter minutes',
            border: OutlineInputBorder(),
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text);

              if (minutes != null && minutes > 0) {
                setState(() {
                  _total = Duration(minutes: minutes);
                  _remaining = _total;
                });

                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  ).then((_) => controller.dispose());
}

  double get _progress =>
      _remaining.inSeconds / _total.inSeconds; // 1.0 -> 0.0
// how much of the ring is left (0 to 1). 1710 / 1800 = 0.95. it starts at 1.0 and ends at 0.0.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
// same frame as the focus screen: background, safe area, space around, stack from top to bottom.
            children: [
              const Text(
                'Pace.',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
// the logo text at the top.
              const Spacer(),
// empty space above the panel.
              _buildTimerPanel(),
// the panel in the middle.
              const Spacer(),
// empty space below the panel. there are 2 Spacer, so the panel stays in the center.
              _buildActions(),
// the 2 buttons at the bottom.
            ],
          ),
        ),
      ),
    );
  }

  // frosted panel with the countdown ring
  Widget _buildTimerPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(140),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withAlpha(110), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withAlpha(90),
            blurRadius: 28,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: Colors.white.withAlpha(60),
            blurRadius: 60,
            spreadRadius: 12,
          ),
        ],
      ),
// the look is the same as the blurry panel on the focus screen: see-through white, round corners, border, 2 layers of glow.
      child: Column(
        children: [
          Text(
            _finished ? "It's time to start" : 'Take a breather',
// when the time is over, show It's time to start. if not, show Take a breather. this is where the text changes at 0.
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            height: 220,
// the ring area is 220 by 220.
            child: Stack(
// Stack puts parts on top of each other. here the time text goes on top of the ring.
              alignment: Alignment.center,
// put the stacked parts in the center.
              children: [
                SizedBox.expand(
// fill the whole parent size (220 by 220).
                  child: CircularProgressIndicator(
// the round ring that shows progress.
                    value: _progress,
// how full the ring is. it goes from 1.0 down to 0.0.
                    strokeWidth: 8,
// the ring thickness.
                    strokeCap: StrokeCap.round,
// make the ring ends round.
                    backgroundColor: Colors.white.withAlpha(120),
// the color of the empty part of the ring: see-through white.
                    valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
// the color of the filled part of the ring: the app color, the same as the background. it changes when the user changes the app color in settings.
                  ),
                ),
                Text(
                  _timeText,
// the time text in the center, like 28:30.
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    fontFeatures: [FontFeature.tabularFigures()],
// make every number the same width, so the text does not shake when the numbers change every second.
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Up next',
            style: TextStyle(fontSize: 14, color: ink.withAlpha(153)),
          ),
          const SizedBox(height: 6),
          Text(
            widget.taskTitle,
// the next task title. widget. is how to get a value from the parent part (ReminderScreen).
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ink,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        SizedBox(
          height: 64,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              NotificationService.cancelReminder();
// the user is ready now, so the notification is not needed anymore. cancel it.
              Navigator.of(context).pop();
// close this screen and go back to the focus screen. pop means take off the top screen.
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFDFBF7),
              foregroundColor: ink,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              textStyle:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            child: const Text("I'm ready, start now"),
          ),
        ),
        const SizedBox(height: 12),
        // Change Duration Button
      SizedBox(
        height: 50,
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _showDurationDialog,
          icon: const Icon(Icons.timer_outlined),
          label: Text('Change Duration (${_total.inMinutes} min)'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              )
            )
          )
        ) 
      ],
    ); 
  }
}
// end