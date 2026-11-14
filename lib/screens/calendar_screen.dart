
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../backend/powersync_database.dart';

import '../models/task_step.dart';
import '../database/task_methods.dart';
import '../logic/category_guess.dart';
import '../logic/ladders.dart';

class CalendarScreen extends StatefulWidget {
  final String userId;

  const CalendarScreen({
    super.key,
    required this.userId,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime today = DateTime.now();

  DateTime month = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  final Map<String, List<TaskStep>> _tasksByDate = {};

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

  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _loadTasks() async {
    final requestedUserId = widget.userId;

    try {
      final rows = await TaskMethods.getTasksForUser(
        requestedUserId,
      );

      final loadedTasks = <String, List<TaskStep>>{};

      for (final row in rows) {
        final dateTime = DateTime.parse(
          row['task_datetime'] as String,
        );

        final key = _dateKey(dateTime);

        final time =
            '${dateTime.hour.toString().padLeft(2, '0')}:'
            '${dateTime.minute.toString().padLeft(2, '0')}';

        final rawType =
            row['task_type'] as String? ?? 'other';

        final category =
            categories.contains(rawType) ? rawType : 'other';

        loadedTasks.putIfAbsent(key, () => []);

        loadedTasks[key]!.add(
          TaskStep(
            taskId: row['id'] as String,
            title: row['title'] as String,
            time: time,
            category: category,
          ),
        );
      }

      if (!mounted || widget.userId != requestedUserId) {
        return;
      }

      setState(() {
        _tasksByDate
          ..clear()
          ..addAll(loadedTasks);
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load tasks: $error'),
        ),
      );
    }
  }

  void nextMonth() {
    setState(() {
      month = DateTime(month.year, month.month + 1, 1);
    });
  }

  void previousMonth() {
    setState(() {
      month = DateTime(month.year, month.month - 1, 1);
    });
  }

  Future<void> _showDayDialog(DateTime selectedDate) async {
    final key = _dateKey(selectedDate);

    int? editingTaskIndex;

    final isPast = _dateOnly(selectedDate)
        .isBefore(_dateOnly(DateTime.now()));

    final titleController = TextEditingController();

    final now = DateTime.now();

    final timeController = TextEditingController(
      text:
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}',
    );

    String category = 'other';
    bool pickedByUser = false;
    bool isSaving = false;

    void resetFields(void Function(void Function()) setDialogState) {
      editingTaskIndex = null;
      category = 'other';
      pickedByUser = false;

      titleController.clear();

      final currentTime = DateTime.now();

      timeController.text =
          '${currentTime.hour.toString().padLeft(2, '0')}:'
          '${currentTime.minute.toString().padLeft(2, '0')}';

      setDialogState(() {});
    }

    DateTime? parseTaskDateTime(String time) {
      final match = RegExp(
        r'^([01]\d|2[0-3]):([0-5]\d)$',
      ).firstMatch(time);

      if (match == null) return null;

      return DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        int.parse(match[1]!),
        int.parse(match[2]!),
      );
    }

    void showError(String message) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final tasks = _tasksByDate[key] ?? [];

            Future<void> deleteTask(int index) async {
              if (isSaving || index >= tasks.length) return;

              final task = tasks[index];

              if (task.taskId == null) {
                showError('This task has no database ID.');
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                await TaskMethods.deleteTask(task.taskId!);

                if (!mounted || !dialogContext.mounted) {
                  return;
                }

                setState(() {
                  tasks.removeWhere(
                    (item) => item.taskId == task.taskId,
                  );
                });

                resetFields(setDialogState);
              } catch (error) {
                showError('Could not delete task: $error');
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() {
                    isSaving = false;
                  });
                }
              }
            }

            Future<void> updateTask() async {
              if (isSaving || editingTaskIndex == null) {
                return;
              }

              final index = editingTaskIndex!;

              if (index >= tasks.length) return;

              final task = tasks[index];

              if (task.taskId == null) {
                showError('This task has no database ID.');
                return;
              }

              final newTitle = titleController.text.trim();
              final newTime = timeController.text.trim();

              final taskDateTime = parseTaskDateTime(newTime);

              if (newTitle.isEmpty || taskDateTime == null) {
                showError(
                  'Enter a task name and time like 14:30.',
                );
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                await TaskMethods.updateTask(
                  id: task.taskId!,
                  title: newTitle,
                  taskDateTime: taskDateTime,
                  taskType: category,
                  isCompleted: false,
                  syncStatus: 'pending',
                );

                if (!mounted || !dialogContext.mounted) {
                  return;
                }

                setState(() {
                  tasks[index] = TaskStep(
                    id: task.id,
                    taskId: task.taskId,
                    title: newTitle,
                    time: newTime,
                    category: category,
                    level: task.level,
                  );
                });

                resetFields(setDialogState);
              } catch (error) {
                showError('Could not update task: $error');
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() {
                    isSaving = false;
                  });
                }
              }
            }

            Future<void> addTask() async {
              if (isSaving) return;

              final title = titleController.text.trim();
              final time = timeController.text.trim();

              final taskDateTime = parseTaskDateTime(time);

              if (title.isEmpty || taskDateTime == null) {
                showError(
                  'Enter a task name and time like 14:30.',
                );
                return;
              }

              final taskId = const Uuid().v4();

              setDialogState(() {
                isSaving = true;
              });

              try {
                await TaskMethods.insertTask(
                  id: taskId,
                  userId: widget.userId,
                  title: title,
                  taskDateTime: taskDateTime,
                  taskType: category,
                );

                // TEMPORARY: Check PowerSync synchronization
                await PacePowerSyncDatabase.checkSyncStatus();

                if (!mounted || !dialogContext.mounted) {
                  return;
                }

                setState(() {
                  _tasksByDate.putIfAbsent(
                    key,
                    () => <TaskStep>[],
                  );

                  _tasksByDate[key]!.add(
                    TaskStep(
                      taskId: taskId,
                      title: title,
                      time: time,
                      category: category,
                    ),
                  );
                });

                resetFields(setDialogState);
              } catch (error) {
                showError('Could not save task: $error');
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() {
                    isSaving = false;
                  });
                }
              }
            }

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
                        const Text(
                          'No tasks recorded on this day.',
                        )
                      else
                        ...tasks.asMap().entries.map((entry) {
                          final index = entry.key;
                          final task = entry.value;

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(task.title),
                            subtitle: Text(
                              categoryLabels[task.category] ??
                                  'Other',
                            ),
                            leading: Text(task.time),
                            trailing: isPast
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextButton(
                                        onPressed: isSaving
                                            ? null
                                            : () {
                                                setDialogState(() {
                                                  editingTaskIndex = index;

                                                  titleController.text =
                                                      task.title;

                                                  timeController.text =
                                                      task.time;

                                                  category = task.category;

                                                  pickedByUser = true;
                                                });
                                              },
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                        ),
                                      ),

                                      TextButton(
                                        onPressed: isSaving
                                            ? null
                                            : () => deleteTask(index),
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

                      if (!isPast) ...[
                        const Divider(height: 24),

                        TextField(
                          controller: titleController,
                          enabled: !isSaving,
                          onChanged: (text) {
                            setDialogState(() {
                              if (!pickedByUser) {
                                category = guessCategory(text);
                              }
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'Task name',
                            hintText: 'e.g. Complete homework',
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: timeController,
                          enabled: !isSaving,
                          keyboardType: TextInputType.datetime,
                          decoration: const InputDecoration(
                            labelText: 'Time (HH:mm)',
                            hintText: 'e.g. 14:30',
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
                                label: Text(
                                  categoryLabels[c]!,
                                  style: const TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                                selected: category == c,
                                onSelected: isSaving
                                    ? null
                                    : (_) {
                                        setDialogState(() {
                                          category = c;
                                          pickedByUser = true;
                                        });
                                      },
                              ),
                          ],
                        ),

                        if (titleController.text.trim().isNotEmpty &&
                            category == 'other')
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Not sure about this one. '
                              'Pick a category if you like.',
                            ),
                          ),

                        if (editingTaskIndex != null) ...[
                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  isSaving ? null : updateTask,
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
                  onPressed: isSaving
                      ? null
                      : () {
                          Navigator.of(dialogContext).pop();
                        },
                  child: const Text('Close'),
                ),

                if (!isPast)
                  ElevatedButton(
                    onPressed: isSaving ||
                            editingTaskIndex != null
                        ? null
                        : addTask,
                    child: Text(
                      isSaving ? 'Saving...' : 'Add task',
                    ),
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
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthName = monthNames[month.month - 1];

    final startingWeekday =
        DateTime(month.year, month.month, 1).weekday % 7;

    final daysInMonth =
        DateTime(month.year, month.month + 1, 0).day;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Calendar:'),
        backgroundColor:
            Theme.of(context).colorScheme.primary,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: previousMonth,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.chevron_left,
                      size: 32,
                    ),
                  ),
                ),

                Text(
                  '$monthName, ${month.year}',
                  style: const TextStyle(
                    fontSize: 24,
                  ),
                ),

                InkWell(
                  onTap: nextMonth,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.chevron_right,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(
              color: Colors.black,
              thickness: 1,
              height: 20,
              indent: 10,
              endIndent: 10,
            ),

            const Row(
              children: [
                Expanded(child: Center(child: Text('Sun'))),
                Expanded(child: Center(child: Text('Mon'))),
                Expanded(child: Center(child: Text('Tue'))),
                Expanded(child: Center(child: Text('Wed'))),
                Expanded(child: Center(child: Text('Thu'))),
                Expanded(child: Center(child: Text('Fri'))),
                Expanded(child: Center(child: Text('Sat'))),
              ],
            ),

            const Divider(
              color: Colors.black,
              thickness: 1,
              height: 20,
              indent: 10,
              endIndent: 10,
            ),

            Expanded(
              child: GridView.builder(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                ),
                itemCount: startingWeekday + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < startingWeekday) {
                    return const SizedBox();
                  }

                  final day =
                      index - startingWeekday + 1;

                  final isToday =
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
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$day',
                          style: TextStyle(
                            color: isToday
                                ? Colors.white
                                : Colors.black,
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
