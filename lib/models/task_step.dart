import '../logic/ladders.dart';
// the ladder file. textForLevel is used below in shownText.

// one small step in the daily plan.

class TaskStep {
// the form for one task card. A TaskStep is one card.

  final int? id;
// the ID number of the task. the TaskStore (later the database) gives it when saving. it's empty (null) before that.

  final String? taskId;
// the ID of the task in the database. it is used to save that the task is done. it's empty (null) for tasks not from the database.

  final String time; // HH:mm
// the time of the task, like 14:30. final means it can't be changed after it's made.

  final String title;
// the text the user wrote. it never changes, even when Make it easier is pressed

  final String category;
// one of study, chores, body, messages, other.

  final int level;
// how easy the task is now. 0 = original, 1 = easier once, 2 = easier twice, 3 = easiest

  const TaskStep({
    this.id,
    this.taskId,
    required this.time,
    required this.title,
    this.category = 'other',
    this.level = 0,
  });
// how to make a card. time and title are required. if category or level is not given, they start as other and 0.

  String get shownText => textForLevel(title, category, level);
// the text to show on the screen. level 0 shows the title. level 1 or more shows a ladder sentence.

  TaskStep copyWith({int? id, String? category, int? level}) {
// makes a new card with only some parts changed, because a card can't be changed after it's made.
// ex. step.copyWith(category: 'body')
    return TaskStep(
      id: id ?? this.id,
      taskId: taskId,
// keep the database ID in the new card.
      time: time,
      title: title,
      category: category ?? this.category,
      level: level ?? this.level,
// use the new value if there is one. if not, keep the old one. (?? means: if the left side is empty, use the right side)
    );
  }
}

// end