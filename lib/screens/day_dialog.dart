import 'package:flutter/material.dart';
// the screen tool box.

import '../data/task_store.dart';
// the place that saves tasks.

import '../logic/category_guess.dart';
// the function that guesses the category from the text.

import '../logic/ladders.dart';
// the category list and the names shown on the screen.

import '../models/task_step.dart';
// the form of one task card.

// the popup window of one day, shown when a date is tapped on the calendar.
// the calendar looks dark behind it. the back button at the top left closes it.
// the calendar file only needs to call this one function: showDayDialog(context, day)
Future<void> showDayDialog(BuildContext context, DateTime day) {
  return showDialog<void>(
// show a popup on top of the screen.
    context: context,
    barrierColor: Colors.black.withAlpha(110),
// cover the back of the popup with black at 43%. so the calendar looks dim. a smaller number makes it clearer.
    builder: (_) => _DayDialog(day: day),
  );
}

class _DayDialog extends StatefulWidget {
  final DateTime day;
// which date this popup is for.
  const _DayDialog({required this.day});

  @override
  State<_DayDialog> createState() => _DayDialogState();
}

class _DayDialogState extends State<_DayDialog> {
  static const Color sage = Color(0xFF8A9A86);
  static const Color ink = Color(0xFF2C302E);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
// the lists of month names and day names. they are used by number.

  final TextEditingController _controller = TextEditingController();
// the remote that reads the text in the input box.

  List<TaskStep> _tasks = [];
// the tasks already saved on this date.

  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
// the time of the new task. it starts at 09:00.

  String _category = 'other';
// the category of the new task. it starts as other.

  bool _pickedByUser = false;
// true if the user tapped a chip by hand. after that, the guess does not change it.

  @override
  void initState() {
    super.initState();
    _load();
// when the popup opens, load the saved tasks.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await TaskStore.tasksOn(widget.day);
// get the tasks of this date from the store. await means wait for the answer.
    if (!mounted) return;
// if the popup was closed while waiting, do nothing.
    setState(() => _tasks = list);
  }

  String get _timeText {
    final h = _time.hour.toString().padLeft(2, '0');
    final m = _time.minute.toString().padLeft(2, '0');
    return '$h:$m';
// text like 09:05.
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _add() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    await TaskStore.add(
      widget.day,
      TaskStep(time: _timeText, title: title, category: _category),
    );
// save it in the store.
    _controller.clear();
    setState(() {
      _category = 'other';
      _pickedByUser = false;
// set the input box and the category back to the start, for the next task.
    });
    await _load();
// load the list again, so the new task shows up.
  }

  Future<void> _changeCategory(TaskStep step, String category) async {
    if (step.id == null) return;
    await TaskStore.updateCategory(widget.day, step.id!, category);
// change the category of the saved task.
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.day;
    final dateText = '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
// ex. Tue, Oct 20. weekday starts with Monday = 1, so take away 1 to use it as a list number.
    final hasText = _controller.text.trim().isNotEmpty;
    final unsure = hasText && _category == 'other';
// if the user wrote text but the category is other, we are not sure. show the help text.

    return Dialog(
      backgroundColor: const Color(0xFFFDFBF7),
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
// do not let it get too wide on a big screen like Chrome.
        child: SingleChildScrollView(
// it scrolls when the content gets long or the keyboard comes up.
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
// back button. closing the popup shows the calendar screen again.
                    icon: const Icon(Icons.arrow_back, color: ink),
                    tooltip: 'Back',
                  ),
                  Text(dateText,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700, color: ink)),
                ],
              ),
              const SizedBox(height: 8),
              if (_tasks.isEmpty)
// if there are no tasks, show a help text. if there are, show the list below.
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('No tasks yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: ink.withAlpha(153))),
                )
              else
                for (final s in _tasks) _buildTaskRow(s),
// show the saved tasks, one row each.
              const Divider(height: 28),
              TextField(
                controller: _controller,
                style: const TextStyle(fontSize: 20, color: ink),
                decoration: const InputDecoration(
                  hintText: 'What do you want to do?',
                  hintStyle: TextStyle(fontSize: 20),
                ),
                onChanged: (text) {
                  setState(() {
                    if (!_pickedByUser) _category = guessCategory(text);
// every time the text changes, guess the category and pick the chip first. if not sure, it is other.
                  });
                },
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categories)
                    ChoiceChip(
                      label: Text(categoryLabels[c]!, style: const TextStyle(fontSize: 16)),
                      selected: _category == c,
                      selectedColor: sage.withAlpha(120),
                      onSelected: (_) => setState(() {
                        _category = c;
                        _pickedByUser = true;
// the user changed it by hand. after this, the guess does not change it.
                      }),
                    ),
                ],
              ),
              if (unsure)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Not sure about this one. Pick a category if you like.',
                      style: TextStyle(fontSize: 15, color: ink.withAlpha(153))),
// the help text. it shows only when we are not sure.
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _pickTime,
                    child: Text('Time  $_timeText',
                        style: const TextStyle(fontSize: 18, color: ink)),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: hasText ? _add : null,
// if there is no text, the Add button looks faded and does nothing.
                    style: ElevatedButton.styleFrom(
                      backgroundColor: sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: const Text('Add', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskRow(TaskStep s) {
// one saved task row: time + title + category (tap to change).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(s.time, style: TextStyle(fontSize: 18, color: ink.withAlpha(153))),
          const SizedBox(width: 12),
          Expanded(
            child: Text(s.title, style: const TextStyle(fontSize: 20, color: ink)),
          ),
          PopupMenuButton<String>(
// a button that shows the category list when tapped.
            tooltip: 'Change category',
            onSelected: (c) => _changeCategory(s, c),
// when one is picked, change to that category.
            itemBuilder: (_) => [
              for (final c in categories)
                PopupMenuItem(
                  value: c,
                  child: Text(categoryLabels[c]!, style: const TextStyle(fontSize: 18)),
                ),
            ],
            child: Chip(
              label: Text(categoryLabels[s.category] ?? 'Other',
                  style: const TextStyle(fontSize: 14)),
              backgroundColor: sage.withAlpha(80),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
    );
  }
}
// end