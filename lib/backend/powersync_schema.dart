import 'package:powersync/powersync.dart';

const schema = Schema([
  Table('profiles', [
    Column.text('display_name'),
    Column.text('avatar_url'),
    Column.text('created_at'),
  ]),
  Table('tasks', [
    Column.text('user_id'),
    Column.text('title'),
    Column.text('task_datetime'),
    Column.text('task_type'),
    Column.integer('is_completed'),
  ]),
  Table('subtasks', [
    Column.text('task_id'),
    Column.text('title'),
    Column.integer('is_completed'),
  ]),
]);
