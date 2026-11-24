# Pace

## Project overview

Pace is a task management application built using the cross-platform framework Flutter, with Dart as the primary programming language. It can be used by anyone to help organize their daily responsibilities and create a stable schedule, and can be especially useful when feeling overwhelmed by one's obligations. Unlike traditional planner apps that enforce strict scheduling, Pace allows you to set a reminder if you aren't able to perform a task at that exact moment, and also lets the user break down tasks into smaller steps if any given task seems too big to do all in one step. This application was created by a student team of 4 contributors as a mobile app development project.

Feeling overwhelmed by your busy schedule? Pace is here to help you organize!

## Key features

- **Task Management:** Create, edit, and delete tasks for any day, including past days.
- **Interactive Calendar:** View scheduled tasks by date and navigate between months. Each day shows a preview of its unfinished tasks in black, with late tasks in grey.
- **Focus Screen:** Shows today's tasks one at a time, so the user can concentrate on what to do right now. The next two tasks appear small and faded.
- **Task Breakdown ("Make it easier"):** Each tap turns the current task into a smaller, easier step, based on its category. Pressing Done moves back up one step.
- **Automatic Categories:** When a task is added, the app guesses its category from keywords in the title (for example, "laundry" selects Chores). If no keyword matches, it selects Other. The user can change the category at any time.
- **Reminders:** A countdown screen with a progress ring and an adjustable duration, plus a notification when the time is up.
- **Still on your list:** Unfinished tasks from past days stay visible on the Focus Screen and can be moved to any new day and time.
- **User Profiles:** Customize profile information and application preferences.
- **Theme Customization:** Choose between different application color themes.
- **User Authentication:** Supports user account authentication and session management.

## App navigation hierarchy

Welcome page -> login screen -> core app navigation (focus screen, calendar, profile/settings)

**Focus screen**
- Daily task overview
- Mark tasks as complete
- Set reminders
- Task breakdown (Make it easier)
- Still on your list (unfinished tasks from past days)

**Calendar**
- Monthly navigation   <- November '26 ->
- Clickable days of the month, with a preview of each day's unfinished tasks
- Pop-up dialog for creating and editing tasks (task title, time, task category)

**Settings page**
- Customize profile (name & email)
- Change app theme/color (sage green, ocean blue, lavender, rose pink, sunset orange)
- Enable/disable notifications for reminders

## Technologies used

- **Flutter:** cross platform application framework
- **Dart:** primary programming language
- **SQLite (sqflite):** local task storage on the device
- **Supabase:** backend services and data management
- **PowerSync:** database synchronization between the device and Supabase
- **Clerk:** user authentication and login
- **flutter_local_notifications:** scheduled reminder notifications

## Project structure

```
lib/
  main.dart       app entry point: starts services and opens the first screen
  screens/        one file per page (focus, calendar, reminder, welcome, profile)
  widgets/        shared parts, like the bottom navigation bar
  models/         data classes, like TaskStep
  logic/          category guess and Make it easier steps (no UI)
  database/       local SQLite tables and task functions
  backend/        Supabase and PowerSync setup
  service/        notifications
test/             unit tests (flutter test)
web/              web entry page and files the web build needs
```

## Installation and setup

### Prerequisites

- Flutter SDK (Dart SDK is included with Flutter)
- Git
- VS Code or any other compatible development environment
- Google Chrome to run the web version
- An Android device or emulator, or a Mac with Xcode for iOS, to test notifications

### Setup instructions

1. Clone the repository

   git clone <https://github.com/JasonMA27/Pace.git>
 
2. Navigate to the project directory in terminal
  
   cd pace
   
3. Install the packages
  
   flutter pub get
   
4. Run the app
   
   flutter run -d chrome
   
   To run on a connected Android device, replace '-d chrome' with the device name shown by 'flutter devices'.
5. Run the tests (optional)
   
   flutter test


## Known limitations

- Reminder notifications do not work in a web browser. They need an Android or iOS device.
- The "Make it easier" step level is not saved yet, so it resets when the app restarts.
- The app currently uses a temporary Supabase key for development.

## Troubleshooting (Windows)

- **Windows: building plugins requires symlink support:** turn on Developer Mode in Windows settings.

## Contributors

- Vince
- Dongeun
- Jason
- Daniel


## Repository

<https://github.com/JasonMA27/Pace.git>