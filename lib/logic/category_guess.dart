// guesses the category from the task text the user wrote. it is not AI, it only looks for words.
// it is only a guess, so the add task screen picks a chip first and the user can change it.

const Map<String, List<String>> keywords = {
// for each category, a list of words. if the text has one of these words, it is probably that category.
// the same meaning in a different shape (work out, workout, working out) must all be written. the computer does not know meaning.
  'study': ['study', 'homework', 'assignment', 'essay', 'paper', 'exam', 'quiz', 'lecture', 'class', 'reading', 'notes', 'lab'],
  'work': ['meeting', 'report', 'presentation', 'slides', 'project', 'shift', 'interview', 'resume', 'application', 'deadline'],
  'chores': ['clean', 'laundry', 'dishes', 'trash', 'vacuum', 'tidy', 'organize', 'wash', 'mop', 'sweep'],
  'errands': ['errand', 'groceries', 'grocery', 'shopping', 'shop', 'pharmacy', 'bank', 'post office', 'mail', 'pick up', 'return'],
  'cooking': ['cook', 'bake', 'meal prep', 'recipe', 'make lunch', 'make dinner', 'make breakfast'],
  'body': ['gym', 'workout', 'work out', 'working out', 'worked out', 'exercise', 'run', 'jog', 'yoga', 'lift', 'stretch', 'swim', 'cardio', 'walk', 'hike', 'bike'],
  'selfcare': ['shower', 'bath', 'nap', 'sleep', 'rest', 'meditate', 'skincare', 'haircut', 'journal', 'relax'],
  'messages': ['email', 'reply', 'message', 'call', 'respond', 'dm', 'text'],
  'creative': ['piano', 'guitar', 'sing', 'choir', 'draw', 'paint', 'sketch', 'music', 'practice', 'photo', 'craft'],
};

String guessCategory(String text) {
// takes the text and gives back a category name like body.
  final t = ' ${text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')} ';
// 1) make all letters small. 2) change anything that is not a letter, number or space (like ! . ,) into a space. 3) add one space at the start and the end.
// ex. Going to the GYM! -> " going to the gym  "

  String best = 'other';
// the category with the highest score so far. it starts as other.
  int bestScore = 0;
// the score of that category.
  bool tie = false;
// remembers if two or more categories have the same top score.

  for (final entry in keywords.entries) {
// look at one category at a time. entry.key is the name, entry.value is the word list.
    int score = 0;
    for (final k in entry.value) {
// look at one word of that category at a time.
      if (t.contains(' $k')) score++;
// if the text has a space and then the word, add 1 point. the space makes only the start of a word match.
// ex. ' run' matches running, but does not match brunch.
    }
    if (score > bestScore) {
// if this is the highest score so far
      best = entry.key;
      bestScore = score;
      tie = false;
// make this category the best one, and say there is no tie.
    } else if (score == bestScore && score > 0) {
// if the score is the same as the best, and it is not 0
      tie = true;
// there is a tie.
    }
  }
  return tie ? 'other' : best;
// if there is a tie (not sure), give other. if not, give the best category. other is safer than a wrong category.
// ex. run errands -> body 1 point, errands 1 point -> tie -> other
}
// end