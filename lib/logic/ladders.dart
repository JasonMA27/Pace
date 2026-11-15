// one set of easier steps (a ladder) for each category.
// we do not make easier steps for each task. tasks of the same category share the same ladder.

const List<String> categories = [
  'study', 'work', 'chores', 'errands', 'cooking',
  'body', 'selfcare', 'messages', 'creative', 'other',
];
// the list of category names. the chips on the add task screen are shown in this order.
// old names (study, chores, body, messages, other) stay the same, so tasks already saved still work.

const Map<String, String> categoryLabels = {
  'study': 'Study',
  'work': 'Work',
  'chores': 'Chores',
  'errands': 'Errands',
  'cooking': 'Cooking',
  'body': 'Exercise',
  'selfcare': 'Self-care',
  'messages': 'Messages',
  'creative': 'Creative',
  'other': 'Other',
};
// the names shown on the chips. the left side is the name in code, the right side is the text the user sees.

const Map<String, List<String>> ladders = {
// category name -> list of sentences. the order goes from easy to even easier.
// step 1 makes the task smaller. step 2 is only getting ready. step 3 is the smallest first move.
// {task} is changed into the task the user wrote, with a small first letter. ex. Just do laundry for 10 minutes
// the sentences work best when the task starts with a verb, like Do laundry or Write my essay.
  'study': [
    'Just {task} for 10 minutes',
    'Open what you need to {task}',
    'Sit down where you usually study',
  ],
  'work': [
    'Just {task} for 10 minutes',
    'Open what you need to {task}',
    'Write down the very first step',
  ],
  'chores': [
    'Just {task} for 10 minutes',
    'Do just one small part of it',
    'Get one thing you need for it',
  ],
  'errands': [
    'Write a short list to {task}',
    'Check where to go and when it opens',
    'Grab your bag and keys',
  ],
  'cooking': [
    'Just {task} the simplest way',
    'Take out what you need to {task}',
    'Go to the kitchen',
  ],
  'body': [
    'Just {task} for 5 minutes',
    'Head to where you work out, or set up your workout space',
    'Change into your workout clothes',
  ],
  'selfcare': [
    'Just {task} for 5 minutes',
    'Get what you need ready to {task}',
  ],
// self-care has only 2 steps.
  'messages': [
    'Write just one line to {task}',
    'Open the message and just read it',
    'Open the app',
  ],
  'creative': [
    'Just {task} for 10 minutes',
    'Set up what you need to {task}',
    'Do one tiny part, like one line or one note',
  ],
  'other': [
    'Just {task} for 10 minutes',
    'Get what you need ready to {task}',
    'Go to the place where you do it',
  ],
};

String textForLevel(String title, String category, int level) {
// gives the text to show on the screen for this task at this level.
  if (level <= 0) return title;
// level 0 shows the text the user wrote.
  final ladder = ladders[category] ?? ladders['other']!;
// get the ladder of this category. if the category is unknown, use the other ladder. the ! means I promise it is not empty.
  final line = level > ladder.length ? ladder.last : ladder[level - 1];
// level 1 -> line 0, level 2 -> line 1, level 3 -> line 2. the count starts at 0, so take away 1.
// if the level is bigger than the ladder, use the last sentence so there is no error.
  final small = title.length > 1 && title[1] == title[1].toLowerCase();
// true if the second letter is small. if it is big too, the word is a short name like GRE or AI.
  final task = small ? title[0].toLowerCase() + title.substring(1) : title;
// make the first letter small, because the task goes in the middle of a sentence. ex. Do laundry -> do laundry
// a short name like GRE stays as it is.
  return line.replaceAll('{task}', task);
// put the task in the {task} spot. if the sentence has no {task}, it stays the same.
}

bool atLadderEnd(String category, int level) {
// tells if the user is at the bottom of the ladder. if yes, the Skip button is shown instead of Make it easier.
  final ladder = ladders[category] ?? ladders['other']!;
  return level >= ladder.length;
// true when the level is the same as or bigger than the number of lines (3, or 2 for self-care).
}
// end