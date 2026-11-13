// one set of easier steps (a ladder) for each category.
// we do not make easier steps for each task. tasks of the same category share the same ladder.

const List<String> categories = ['study', 'chores', 'body', 'messages', 'other'];
// the list of category names. the chips on the add task screen are shown in this order.

const Map<String, String> categoryLabels = {
  'study': 'Study / Work',
  'chores': 'Chores',
  'body': 'Body',
  'messages': 'Messages',
  'other': 'Other',
};
// the names shown on the chips. the left side is the name in code, the right side is the text the user sees.

const Map<String, List<String>> ladders = {
// category name -> list of 3 sentences. the order goes from easy to even easier.
  'study': [
    'Work on it for just 10 minutes',
    'Open your files and read what you wrote last',
    'Sit at your desk and open the file',
  ],
  'chores': [
    'Set a 10-minute timer and start',
    'Pick one small spot to tidy',
    'Take out what you need for it',
  ],
  'body': [
    'Move for just 5 minutes',
    'Change into your workout clothes',
    'Put your shoes by the door',
  ],
  'messages': [
    'Write just one line',
    'Open it and just read it',
    'Open the app',
  ],
  'other': [
    'Work on it for just 10 minutes',
    'Get what you need ready',
    'Go to the place where you do it',
  ],
};

String textForLevel(String title, String category, int level) {
// gives the text to show on the screen for this task at this level.
  if (level <= 0) return title;
// level 0 shows the text the user wrote.
  final ladder = ladders[category] ?? ladders['other']!;
// get the ladder of this category. if the category is unknown, use the other ladder. the ! means I promise it is not empty.
  if (level > ladder.length) return ladder.last;
// if the level is bigger than the ladder, show the last sentence so there is no error.
  return ladder[level - 1];
// level 1 -> line 0, level 2 -> line 1, level 3 -> line 2. the count starts at 0, so take away 1.
}

bool atLadderEnd(String category, int level) {
// tells if the user is at the bottom of the ladder. if yes, the Skip button is shown instead of Make it easier.
  final ladder = ladders[category] ?? ladders['other']!;
  return level >= ladder.length;
// true when the level is the same as or bigger than the number of lines (3).
}
// end