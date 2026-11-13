import 'package:flutter/material.dart';
import '../models/task_step.dart';
import '../database/task_methods.dart';
import 'package:uuid/uuid.dart';
import 'package:uuid/uuid.dart';
import '../logic/category_guess.dart';
// the function that guesses the category from the text.
import '../logic/ladders.dart';
// the category list and the names shown on the screen.


class CalendarScreen extends StatefulWidget {
  final String userId;

  const CalendarScreen({super.key, required this.userId});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {

// code for determining the calendar structure for a given month
  DateTime today = DateTime.now(); // gets the current time
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month, 1); // sets the starting point of the month

@override
void initState() {
  super.initState();
  _loadTasks();
}
@override
void didUpdateWidget(covariant CalendarScreen oldWidget) {
  super.didUpdateWidget(oldWidget);

  if (oldWidget.userId != widget.userId) {
    _tasksByDate.clear();
    _loadTasks();
  }
}
Future<void> _loadTasks() async {
  final rows = await TaskMethods.getTasksForUser(widget.userId);
  final loadedTasks = <String, List<TaskStep>>{};

  for (final row in rows) {
    final dateTime = DateTime.parse(row['task_datetime'] as String);
    final key = _dateKey(dateTime);
    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';

    loadedTasks.putIfAbsent(key, () => []);
      final rawType = row['task_type'] as String? ?? 'other';
// the category saved in the database. if it is empty, use other.
      final category = categories.contains(rawType) ? rawType : 'other';
// old tasks have assignment. it is not in our list, so show it as other.
      loadedTasks[key]!.add(
        TaskStep(
          title: row['title'] as String,
          time: time,
          category: category,
      ),
    );
  }

  if (!mounted) return;

  setState(() {
    _tasksByDate
      ..clear()
      ..addAll(loadedTasks);
  });
}

void nextMonth() { // goes to the next month
  setState(() {
    month = DateTime(month.year, month.month + 1, 1);
  });
}

void previousMonth() { // goes to the previous month
  setState(() {
    month = DateTime(month.year, month.month - 1, 1);
  });
}

  // Tasks grouped by date
  final Map<String, List<TaskStep>> _tasksByDate = {};

  // Converts a date into a consistent key, e.g. 2026-10-22
  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

Future<void> _showDayDialog(DateTime selectedDate) async {
  final String key = _dateKey(selectedDate);
  int? editingTaskIndex; // tracks which task is being edited

  final bool isPast = _dateOnly(selectedDate) // filters out past dates to be read only
      .isBefore(_dateOnly(DateTime.now()));

  final titleController = TextEditingController();
  final timeController = TextEditingController(text: TimeOfDay.now().format(context)
  );

  // TaskStep expects time in HH:mm format.
  // Use a 24-hour default instead of the localized display format.
  final now = DateTime.now();
  timeController.text =
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';
  
  String category = 'other';
// the category of the new task. it starts as other.
  bool pickedByUser = false;
// true if the user tapped a chip by hand. after that, the guess does not change it.

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final tasks = _tasksByDate[key] ?? [];

          return AlertDialog(
            title: Text(
              '${selectedDate.month}/'
              '${selectedDate.day}/'
              '${selectedDate.year}',
            ),

            content: SizedBox(
              width: 350,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPast
                          ? 'Task history:'
                          : 'Tasks for this day',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (tasks.isEmpty)
                      const Text('No tasks recorded on this day.')
                    else
                      ...tasks.asMap().entries.map((entry) {
                        final index = entry.key;
                        final task = entry.value;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(task.title),
                          subtitle: Text(categoryLabels[task.category] ?? 'Other'), // show the category name under the task title.
                          leading: Text(task.time),
                          trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                          // edit task button
                          TextButton(
                           onPressed: () {
                             setDialogState(() {
                                editingTaskIndex = index; // tracks which task is being edited
                                titleController.text = task.title; // refills the textfield with the task name
                                timeController.text = task.time; // refills the textfield with the task time
                              });
                            },
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                            ),
                          ),

                          // delete task button
                          TextButton(
                           onPressed: () {
                            setState(() {
                            tasks.removeAt(index);
                        }); 
                        
                            setDialogState(() {
                              editingTaskIndex = null;
                              titleController.clear();
                              timeController.clear();
                            });
                          },
                          child: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                    // Past dates are read-only.
                    if (!isPast) ...[
                      const Divider(height: 24),
                  
                      TextField(
                        controller: titleController,
                        onChanged: (text) {
                          setDialogState(() {
                            if (!pickedByUser) category = guessCategory(text);
                            // every time the text changes, guess the category and pick the chip first.
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'Task name',
                          hintText: 'e.g. Complete homework', // make this randomized
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: timeController,
                        keyboardType: TextInputType.datetime,
                        decoration: const InputDecoration(
                          labelText: 'Time (HH:mm)',
                          hintText: 'e.g. 14:30', // make this randomized
                          border: OutlineInputBorder(),
                        ),
                      ),
                      
                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in categories)
                            ChoiceChip(
                              label: Text(categoryLabels[c]!, style: const TextStyle(fontSize: 16)),
                              selected: category == c,
                              onSelected: (_) => setDialogState(() {
                                category = c;
                                pickedByUser = true;
                                // the user changed it by hand. after this, the guess does not change it.
                              }),
                            ),
                        ],
                      ),
                      if (titleController.text.trim().isNotEmpty && category == 'other')
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Not sure about this one. Pick a category if you like.'),
                          // the help text. it shows only when we are not sure.
                        ),
                      if (editingTaskIndex != null) ...[
                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final newTitle = titleController.text.trim();
                              final newTime = timeController.text.trim();

                              if (newTitle.isEmpty || newTime.isEmpty) { // remove task from list if fields are empty
                                setState(() {
                                  tasks.removeAt(editingTaskIndex!);
                                });

                                setDialogState(() {
                                  editingTaskIndex = null;
                                  titleController.clear();
                                  timeController.clear();
                                });

                                return;
                              }

                              setState(() {
                                tasks[editingTaskIndex!] = TaskStep(
                                  title: newTitle,
                                  time: newTime,
                                );
                              });

                              setDialogState(() {
                                editingTaskIndex = null;
                                titleController.clear();
                                timeController.clear();
                              });
                            },
                            child: const Text('Change task'),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Close'),
              ),

              if (!isPast)
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final time = timeController.text.trim();
                    final timeMatch =
                        RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(time);

                    if (title.isEmpty || timeMatch == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enter a task name and time like 14:30.')),
                      );
                      return;
                    }

                    final taskDateTime = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      int.parse(timeMatch[1]!),
                      int.parse(timeMatch[2]!),
                    );

                    try {
                      await TaskMethods.insertTask(
                        id: const Uuid().v4(),
                        userId: widget.userId,
                        title: title,
                        taskDateTime: taskDateTime, // The database uses 'assignment' if taskType is omitted.
                        taskType: category, // save the category in the task_type column.
                      );

                      if (!mounted) return;

                      setState(() {
                        _tasksByDate.putIfAbsent(key, () => <TaskStep>[]);
                        _tasksByDate[key]!.add(TaskStep(title: title, time: time));
                      });

                      setDialogState(() {
                        category = 'other';
                        pickedByUser = false; // set the category back to the start, for the next task.
                      });
                      titleController.clear();

                      final now = DateTime.now();
                      timeController.text =
                          '${now.hour.toString().padLeft(2, '0')}:'
                          '${now.minute.toString().padLeft(2, '0')}';
                    } catch (error) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not save task: $error')),
                      );
                    }
                  },
                  child: const Text('Add task'),
              ),
            ],
          );
        },
      );
    },
  );

  titleController.dispose();
  timeController.dispose();
}

  @override
Widget build(BuildContext context) {

// converts the month number to a string for a dynamic header
String monthName = '';
if (month.month == 1){
monthName = 'January';
}
if (month.month == 2){
monthName = 'February';
}
if (month.month == 3){
monthName = 'March';
}
if (month.month == 4){
monthName = 'April';
}
if (month.month == 5){
monthName = 'May';
}
if (month.month == 6){
monthName = 'June';
}
if (month.month == 7){
monthName = 'July';
}
if (month.month == 8){
monthName = 'August';
}
if (month.month == 9){
monthName = 'September';
}
if (month.month == 10){
monthName = 'October';
}
if (month.month == 11){
monthName = 'November';
}
if (month.month == 12){
monthName = 'December';
}

final startingWeekday = DateTime(month.year, month.month, 1).weekday % 7;

int daysInMonth = DateTime(month.year, month.month + 1, 0).day; // determines the number of days for a given month

    return Scaffold(
      // 1. Assign the AppBar to the Scaffold
      appBar: AppBar(
        title: const Text('My Calendar:'),
        backgroundColor: Theme.of(context).colorScheme.primary, centerTitle: true,
      ),

      body: Center(
        child: Column (children: [

      SizedBox(height: 30),
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

          InkWell( // arrow to traverse to the previous month
  onTap: previousMonth, // calls previousMonth function
  child: const Padding(
    padding: EdgeInsets.all(8.0),
    child: Icon(
      Icons.chevron_left, // arrow icon
      size: 32,
    ),
  ),
),


        Text(
  '$monthName, ${month.year}', // displays a string for the month and a number for the year
  style: TextStyle(
    fontSize: 24,
  ),
),

          InkWell( // arrow to traverse to the next month
  onTap: nextMonth, // calls nextMonth function
  child: const Padding(
    padding: EdgeInsets.all(8.0),
    child: Icon(
      Icons.chevron_right, // arrow icon
      size: 32,
    ),
  ),
),
      ],
),

          Divider(
  color: Color.fromARGB(255, 0, 0, 0),     // Color of the line
  thickness: 1.0,         // Thickness of the line
  height: 20.0,           // Total space occupied by the widget (line + padding)
  indent: 10.0,           // Empty space before the line (left side)
  endIndent: 10.0,        // Empty space after the line (right side)
),

Row( // row of weekdays starting with sunday ending with saturday
  children: [
    Expanded(
      child: Center(child: Text('Sun')),
    ),
    Expanded(
      child: Center(child: Text('Mon')),
    ),
    Expanded(
      child: Center(child: Text('Tue')),
    ),
    Expanded(
      child: Center(child: Text('Wed')),
    ),
    Expanded(
      child: Center(child: Text('Thu')),
    ),
    Expanded(
      child: Center(child: Text('Fri')),
    ),
    Expanded(
      child: Center(child: Text('Sat')),
    ),
  ],
),

      Divider(
       color: Color.fromARGB(255, 0, 0, 0),     // Color of the line
       thickness: 1.0,         // Thickness of the line
       height: 20.0,           // Total space occupied by the widget (line + padding)
        indent: 10.0,           // Empty space before the line (left side)
        endIndent: 10.0,        // Empty space after the line (right side)
),

// a grid for the days of the month
Expanded(
  child: GridView.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 7,
    ),
    itemCount: startingWeekday + daysInMonth,
    itemBuilder: (context, index) {
      // Empty spaces before the first day
      if (index < startingWeekday) {
        return const SizedBox();
      }

      // Actual calendar date
      int day = index - startingWeekday + 1;

      bool isToday =
          day == today.day &&
          month.month == today.month &&
          month.year == today.year;

      return Center(
        child: InkWell(
          onTap: () {
           final selectedDate = DateTime(
              month.year,
              month.month,
              day,
           );

            _showDayDialog(selectedDate);
      },
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isToday
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$day',
              style: TextStyle(
                color: isToday ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}