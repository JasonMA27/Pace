import 'dart:async';
// Use Timer to update the countdown every second.

// Bring FontFeature only from dart:ui. show = only this.

import 'package:flutter/material.dart';
// screen tool box. Without this, you can't use Text, Scaffold, etc.

import '../models/task_step.dart';
// TaskStep code ../ means go above one folder. (screens -> lib -> models).

import '../logic/ladders.dart';
// the "make it easier" ladders file. atLadderEnd is used from here.

import 'reminder_screen.dart';
// Reminder button leads to this screen.

import '../database/task_methods.dart';
// the functions that read and save tasks in the database.


class FocusScreen extends StatefulWidget {
// Make things for FocusScreen. StatefulWidget is the thing changes value in the middle. (ex. time, number of current task)

  final String userId;
// the logged in user. it is used to load only this user's tasks.

  const FocusScreen({super.key, required this.userId});
// how to make tools. key is a special ID for Flutter to know which screen is which. super.key = "pass the key to the parent class (StatefulWidget)".

  @override
  State<FocusScreen> createState() => _FocusScreenState();
// make a state remembering the changing values. The name starts with _ because it's only used within this file.
}

class _FocusScreenState extends State<FocusScreen> {
// memory box for the focus screen. Actual code is all here.
// static const = it's the same everywhere, never changes.

  static const Color ink = Color(0xFF2C302E);
// name color (dark gray) as "ink". It's used for letters and easier on the eyes than pure black.

  // Each upcoming row is 44px tall, so 2 rows are visible at once.
  static const double _rowHeight = 44;
// the height of each upcoming row is 44px. double is a number that can have a decimal point.

  static const int _visibleRows = 2;
// the number of rows visible at once is 2. int is a whole number (changing this number will change how many rows are visible)

  final List<TaskStep> _steps = [];
// today's tasks. it starts empty, and _loadToday fills it from the database.

  final ScrollController _scroll = ScrollController();
// remote controller for scrolling the upcoming tasks list. The scroll bar and the list must use the same controller to move together.

  int _index = 0;
// finger pointing to which task is currently active. Starts at 0.

  String _now = '';
// the current time to display on the screen. Initially empty, filled by _tick.

  Timer? _clock;
// the timer for updating the clock. ? means "it might be null".

  bool _easierHintShown = false;
// "it's okay, let's make it smaller" hint has been shown. Initially false, only shown once.

  TaskStep? get _current => _index < _steps.length ? _steps[_index] : null;
// tells which task is the current one.
// if _index is smaller than the number of tasks -> gives the card _steps[_index]. otherwise (all done) -> gives null (nothing).

  List<TaskStep> get _upcoming => _steps.skip(_index + 1).toList();
// the upcoming tasks. skip(_index+1) = skip the current one and everything before it, take the rest. toList() = make it a list again.
// ex. if _index=0, it gives every card after the first one.

  @override
  void initState() {
// runs only once, when this screen is first made.
    super.initState();
// do the parent's start-up work first. (always write this at the very top)
    _tick();
// read the time once right away. if not, the time is blank for 15 seconds.
    _loadToday();
// load today's tasks from the database.
    _clock = Timer.periodic(const Duration(seconds: 15), (_) => _tick());
// start a timer that runs _tick every 15 seconds. (_) means "the timer gives a value but I won't use it".
  }

  @override
  void dispose() {
// runs once when this screen goes away. This is the place for cleaning up.
    _clock?.cancel();
// turn off the timer. ?. means "only if it exists". if not, the timer keeps running even though the screen is gone.
    _scroll.dispose();
// give the scroll remote controller back.
    super.dispose();
// do the parent's clean-up too. (always write this at the very bottom)
  }

  Future<void> _loadToday() async {
// reads the tasks that are not done yet, and keeps only today's tasks.
    final rows = await TaskMethods.getTasksForUser(widget.userId, isCompleted: false);
// all tasks of this user that are not done. they come in time order.
    final now = DateTime.now();
    final today = <TaskStep>[];
    for (final row in rows) {
      final dt = DateTime.parse(row['task_datetime'] as String);
// the date and time of the task.
      if (dt.year != now.year || dt.month != now.month || dt.day != now.day) continue;
// skip the task if it is not today.
      final rawType = row['task_type'] as String? ?? 'other';
      today.add(TaskStep(
        taskId: row['id'] as String,
        time: '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
        title: row['title'] as String,
        category: categories.contains(rawType) ? rawType : 'other',
// old tasks have assignment. it is not in our list, so use other.
      ));
    }
    if (!mounted) return;
// if the screen closed while waiting, do nothing.
    setState(() {
      _steps
        ..clear()
        ..addAll(today);
      _index = 0;
    });
// put today's tasks in the list and start from the first one.
  }

  void _tick() {
// function that says "read the current time and show it on the screen".
    final d = DateTime.now();
// get the current date + time and call it d.
    final h = d.hour.toString().padLeft(2, '0');
// turn the hour into text, and add a 0 at the front so it has two digits. 9 -> "09", 14 -> "14".
    final m = d.minute.toString().padLeft(2, '0');
// same for the minute. 5 -> "05".
    setState(() => _now = '$h:$m');
// change _now to text like "14:05", and tell Flutter "draw the screen again!" (setState).
// '$h:$m' is a way to put variable values inside text.
  }

  void _complete() {
// runs when the Done! button is pressed.
    final current = _current;
// the current task.
    if (current == null) return;
// if there is none, do nothing.

    if (current.level > 0) {
// if the task is on an easier step (level 1, 2, 3)
      setState(() => _steps[_index] = current.copyWith(level: current.level - 1));
// go back up one level. ex. 3 -> 2 -> 1 -> 0. The card is replaced with a new one.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nice. Ready for the next step?'),
          duration: Duration(seconds: 2),
        ),
      );
// show a small message at the bottom for 2 seconds.
    } else {
// if it's level 0 (the original task)
      if (current.taskId != null) {
        TaskMethods.setTaskCompleted(id: current.taskId!, isCompleted: true);
// save in the database that this task is done.
      }
      setState(() => _index++);
// the task is really done. move the finger one step forward and draw the screen again.
    }
  }

  void _remindLater() {
// runs when the Remind me button is pressed.
    final current = _current;
// copy the current task into current.
    if (current == null) return;
// if there is no task, do nothing and finish.
    Navigator.of(context).push(
// tell the screen stacking tool (Navigator) "put a new screen on top".
      MaterialPageRoute(
// the way of moving where the screen slides in from the side.
        builder: (_) => ReminderScreen(taskTitle: current.shownText),
// the screen to put on top is ReminderScreen, and the text currently shown on the card is passed along too. (it shows as "Up next" on the reminder screen)
      ),
    );
  }

  void _simplify() {
// runs when the Make it easier button is pressed. At the end of the ladder, the same button becomes Skip for now.
    final current = _current;
// the current task.
    if (current == null) return;
// if there is none, finish.

    if (atLadderEnd(current.category, current.level)) {
// if it reached the end of the ladder (no easier step left)
      setState(() => _index++);
// skip this task and move on to the next one. (the progress bar fills one step for now)
      return;
// finish here. the code below doesn't run.
    }

    setState(() {
      _steps[_index] = current.copyWith(level: current.level + 1);
// replace the card in the current spot with "a new card whose level is 1 higher". ex. level 0 -> 1.
    });

    if (!_easierHintShown) {
// if the hint hasn't been shown yet
      _easierHintShown = true;
// write down that it has been shown, and
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("That's okay. Let's make it smaller."),
          duration: Duration(seconds: 2),
        ),
      );
// show a small message at the bottom of the screen for 2 seconds.
    }
  }

  @override
  Widget build(BuildContext context) {
// function that draws the screen. It runs again every time a value changes (setState).
    final current = _current;
// put the current task into current.

    return Scaffold(
// Scaffold: the basic frame of one screen (background, space for the body).
    backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
// SafeArea: pushes things inward so the notch (camera hole) at the top of the phone or the bar at the bottom doesn't cover them.
        child: Padding(
// Padding: the space around the edges.
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
// left 20, top 16, right 20, bottom 16.
          child: Column(
// Column: stacks the parts from top to bottom.
            crossAxisAlignment: CrossAxisAlignment.stretch,
// stretch the parts to fill the full width.
            children: [
              _buildHeader(),
// Top: Pace logo + daily progress bar
              const SizedBox(height: 18),
// empty space 18px.
              _buildNowPanel(current),
// blurry white panel with current time + task title (or "You're all done for today" if current is null)
              const SizedBox(height: 18),
              _buildUpcoming(),
// upcoming 2 tasks. If there are no upcoming tasks, it shows nothing (an empty box).
              const Spacer(),
// Spacer: takes all the leftover space, so it pushes the buttons down to the very bottom.
              _buildActions(current),
// the buttons. It gets the current task card, so the buttons are only pressable when there is a task (and the third button changes at the end of the ladder).
            ],
          ),
        ),
      ),
    );
  }

  // Pace. logo + daily progress bar
  Widget _buildHeader() {
// function that makes the top part.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
// align to the left.
      children: [
        const Text(
          'Pace.',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
// the text "Pace." with size 20, bold (700), and white.
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
// a long horizontal progress bar.
          value: _steps.isEmpty ? 0 : _index / _steps.length,
// how full it is (0~1). ex. _index=2 of 6 -> 2/6 = 0.33 -> 33% full. if there are no tasks, it is 0, so we never divide by 0.
          minHeight: 6,
// thickness 6px.
          borderRadius: BorderRadius.circular(3),
// round the corners.
          backgroundColor: Colors.white.withAlpha(71),
// color of the empty part: white with opacity 71/255 (about 28%), so it looks faint.
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
// color of the filled part: always white. (it means a fixed value that never changes color)
        ),
      ],
    );
  }

  // Frosted panel with a soft, hazy edge
  Widget _buildNowPanel(TaskStep? current) {
// makes the current task panel. current can be null (nothing), so it's TaskStep? .
    return Container(
// Container: a box where you can set color, corners, and border.
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
// space inside the box: left and right 22, top and bottom 28.
      decoration: BoxDecoration(
// decorate the box.
        color: Colors.white.withAlpha(140),
// background: white with opacity 140/255 (about 55%). That's why it looks like "blurry white".
        borderRadius: BorderRadius.circular(28),
// round corners 28.
        border: Border.all(color: Colors.white.withAlpha(110), width: 1.5),
// thin see-through border (thickness 1.5).
        boxShadow: [
// list of shadows. Here the shadow color is white, which makes a "glow" effect.
          BoxShadow(
            color: Colors.white.withAlpha(90),
            blurRadius: 28,
            spreadRadius: 6,
          ),
// first glow: blurRadius is how blurry it is, and spreadRadius is how wide it spreads.
          BoxShadow(
            color: Colors.white.withAlpha(60),
            blurRadius: 60,
            spreadRadius: 12,
          ),
// second glow, wider and fainter. With two layers, the border looks like fog.
        ],
      ),
      child: current == null
// what goes inside: if there is no task (all done), the text below. if there is one, the Column after the : .
          ? const Text(
              "You're all done for today",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: ink),
// center aligned, size 24, bold, ink color.
            )
          : Column(
              children: [
                Text(
                  _now,
// the current time text ("14:30").
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    height: 1,
// line height 1x (no extra space above and below, tightly packed).
                    fontFeatures: [FontFeature.tabularFigures()],
// make every number the same width. if not, "1" is narrow and the clock shakes a little every 15 seconds.
                  ),
                ),
                const SizedBox(height: 10),
                Text('Do this now',
                    style: TextStyle(fontSize: 14, color: ink.withAlpha(153))),
// small label text. ink color made faint with opacity 60%. (it has a calculation, so const can't be added)
                const SizedBox(height: 14),
                AnimatedSwitcher(
// a part that fades the old thing out and the new thing in slowly when the part inside changes.
                  duration: const Duration(milliseconds: 300),
// it takes 0.3 seconds to change.
                  child: Text(
                    current.shownText,
// the text for the current level. At level 0 it's what the user wrote, from level 1 it's a ladder sentence.
                    key: ValueKey(current.shownText),
// a name tag that says "if the text changes, it's a different part". AnimatedSwitcher needs this to notice the change.
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: ink,
                      height: 1.35,
// line height 1.35x. easy to read even when it goes onto two lines.
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // Shows only the next 2 steps; scroll to see more. Centered text.
  Widget _buildUpcoming() {
    final items = _upcoming;
// put the upcoming tasks into items.
    if (items.isEmpty) return const SizedBox.shrink();
// if there are none, give back "an empty part with size 0" and finish. (when it's the last task)

    final textStyle = TextStyle(fontSize: 14, color: Colors.white.withAlpha(140));
// make the upcoming text style once and use it below. white 55% = faint.

    return ScrollbarTheme(
// a part that sets how the scroll bar looks.
      data: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(4),
// scroll bar thickness 4px. WidgetStatePropertyAll means "always the same value, pressed or not".
        radius: const Radius.circular(2),
// round it.
        thumbColor: WidgetStatePropertyAll(Colors.white.withAlpha(102)),
// color of the scroll bar handle: white 40%.
      ),
      child: SizedBox(
// SizedBox: a box where you set the size.
        height: _rowHeight * _visibleRows,
// height = 44 × 2 = 88px. So only 2 rows are visible, and you have to scroll to see the rest.
        child: Scrollbar(
// attach the scroll bar.
          controller: _scroll,
// connect the remote controller made earlier (the same one as the list).
          thumbVisibility: true,
// always show the scroll bar.
          child: ListView.builder(
// a scrolling list used when there are many rows. It only builds the visible rows, so it's light.
            controller: _scroll,
// the same remote controller.
            itemExtent: _rowHeight,
// fix the height of each row to 44.
            padding: const EdgeInsets.symmetric(horizontal: 12),
// left and right space 12 (so the scroll bar and the text don't overlap).
            itemCount: items.length,
// number of rows = number of upcoming tasks.
            itemBuilder: (context, i) {
// function that tells how to draw the i-th row. i is 0, 1, 2...
              final s = items[i];
// the i-th upcoming task card.
              return Center(
// put it in the center.
                child: Row(
// Row: puts the parts from left to right.
                  mainAxisAlignment: MainAxisAlignment.center,
// gather them in the center.
                  children: [
                    Text(s.time, style: textStyle),
// the time text ("15:00").
                    const SizedBox(width: 12),
// space 12 between the time and the title.
                    Flexible(
// lets it shrink when there isn't enough space.
                      child: Text(
                        s.title,
                        style: textStyle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
// only up to one line.
                        overflow: TextOverflow.ellipsis,
// if it's too long, shorten the end with "...".
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Bottom buttons
  Widget _buildActions(TaskStep? current) {
// makes the 3 buttons. It gets the current task card (current) and finds out whether there is a task / whether it's the end of the ladder.
    final enabled = current != null;
// if there is a task, true -> the buttons can be pressed. if not, false -> the buttons look faint.
    final atEnd = current != null && atLadderEnd(current.category, current.level);
// true if there is a task and it came down to the end of the ladder. (&& means "both must be true")
    return Column(
      children: [
        SizedBox(
          height: 64,
          width: double.infinity,
// height 64, and the width is as wide as possible.
          child: ElevatedButton(
// a button that can be pressed.
            onPressed: enabled ? _complete : null,
// the function to run when pressed. if enabled, _complete. if not, null -> with null, the button automatically looks faint and can't be pressed.
            style: ElevatedButton.styleFrom(
// button look settings.
              backgroundColor: const Color(0xFFFDFBF7),
// button background: warm cream color.
              foregroundColor: ink,
// button text color.
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// round corners 20.
              textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
// text size 20, bold.
            ),
            child: const Text('Done!'),
// the text inside the button.
          ),
        ),
        const SizedBox(height: 10),
        Row(
// two small buttons side by side.
          children: [
            Expanded(child: _secondaryButton('Set reminder', enabled ? _remindLater : null)),
// Expanded: each takes the same share of the width. the first small button.
            const SizedBox(width: 10),
            Expanded(child: _secondaryButton(atEnd ? 'Skip for now' : 'Make it easier', enabled ? _simplify : null)),
// the second small button. At the end of the ladder the text changes to "Skip for now", if not it's "Make it easier". Both run _simplify when pressed.
          ],
        ),
      ],
    );
  }

  Widget _secondaryButton(String label, VoidCallback? onPressed) {
// the 2 small buttons look the same, so make it once and reuse it. label = text, onPressed = what to do when pressed (can be null).
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withAlpha(102),
// background: see-through white (40%).
          foregroundColor: ink,
          elevation: 0,
// remove the shadow (make it flat).
          padding: const EdgeInsets.symmetric(horizontal: 8),
// left and right space 8 (narrow, because the text is long).
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontSize: 14),
        ),
        child: Text(label, textAlign: TextAlign.center),
// the button text. center aligned even if it goes onto two lines.
      ),
    );
  }
}
// end