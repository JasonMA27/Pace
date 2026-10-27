import '../models/task_step.dart';
// the task card form.

// the place that saves and gets tasks. Screens only call the functions here.
// right now tasks are kept in the app's memory, so they disappear when the app closes.
// when the backend teammate changes this to SQLite, only the inside of the functions below needs to change. Screen code stays the same.
// the functions return a Future (a promise to give the result later) because a database takes time to read and write.
class TaskStore {
  static final Map<DateTime, List<TaskStep>> _byDate = {};
// date -> the list of tasks on that day. The _ means it's only used inside this file.

  static int _nextId = 1;
// the next ID number to give to a task.

  static DateTime _key(DateTime d) => DateTime(d.year, d.month, d.day);
// removes the hour and minute and keeps only the date. Same day = same key.

  static Future<List<TaskStep>> tasksOn(DateTime day) async {
// gives back the tasks of that day, in time order.
    final list = List<TaskStep>.from(_byDate[_key(day)] ?? []);
// make a copy of the list, so the original can't be changed by mistake. (if the day has no tasks, use an empty list)
    list.sort((a, b) => a.time.compareTo(b.time));
// sort by the time text. ex) "09:00" comes before "14:30", so it ends up in time order.
    return list;
  }

  static Future<void> add(DateTime day, TaskStep step) async {
// saves a new task.
    final saved = step.copyWith(id: _nextId++);
// make a new card with an ID number. _nextId++ means use the current number, then add 1 for the next one.
    _byDate.putIfAbsent(_key(day), () => []).add(saved);
// if that day has no list yet, make one. Then put the card in it.
  }

  static Future<void> updateCategory(DateTime day, int id, String category) async {
// changes the category of a task that is already saved.
    final list = _byDate[_key(day)];
// the list of tasks on that day.
    if (list == null) return;
// if the day has no tasks, do nothing.
    final i = list.indexWhere((s) => s.id == id);
// find the position of the card with the same ID. if not found, it's -1.
    if (i < 0) return;
// if not found, do nothing.
    list[i] = list[i].copyWith(category: category);
// replace that card with new one that has the new category.
  }
}