// 사용자가 쓴 할 일 글에서 카테고리를 "추측"해 주는 파일이에요. (AI가 아니라 단어 찾기예요)
// 추측일 뿐이라서, 할 일 추가 화면에서는 칩을 미리 눌러만 두고 사용자가 고칠 수 있게 해요.

const Map<String, List<String>> keywords = {
// 카테고리마다 "이 단어가 들어 있으면 이 카테고리일 거예요" 목록이에요.
// 같은 뜻이어도 모양이 다르면(work out / workout / working out) 전부 적어야 해요. 컴퓨터는 뜻을 모르니까요.
  'body': ['gym', 'workout', 'work out', 'working out', 'worked out', 'exercise', 'run', 'jog', 'yoga', 'lift', 'stretch', 'swim', 'cardio'],
  'messages': ['email', 'reply', 'message', 'call', 'respond', 'dm'],
  'chores': ['clean', 'laundry', 'dishes', 'trash', 'vacuum', 'tidy', 'groceries', 'errand'],
  'study': ['study', 'homework', 'assignment', 'essay', 'paper', 'exam', 'project', 'lecture', 'report'],
};

String guessCategory(String text) {
// 글을 받아서 카테고리 이름('body' 등)을 돌려줘요.
  final t = ' ${text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')} ';
// 1) 전부 소문자로 바꿔요. 2) 글자·숫자·공백이 아닌 것(!, ., , 등)은 공백으로 바꿔요. 3) 앞뒤에 공백을 하나씩 붙여요.
// 예: "Going to the GYM!" → " going to the gym  "

  String best = 'other';
// 지금까지 제일 점수가 높은 카테고리예요. 처음엔 other.
  int bestScore = 0;
// 그 카테고리의 점수예요.
  bool tie = false;
// 점수가 똑같은 카테고리가 둘 이상인지(동점) 적어 둬요.

  for (final entry in keywords.entries) {
// 카테고리를 하나씩 살펴봐요. entry.key는 이름, entry.value는 단어 목록이에요.
    int score = 0;
    for (final k in entry.value) {
// 그 카테고리의 단어를 하나씩 살펴봐요.
      if (t.contains(' $k')) score++;
// 글 안에 " 단어"(앞에 공백)가 있으면 1점이에요. 앞에 공백이 있어서 "단어의 시작"만 맞아요.
// 예: ' run'은 " running"에는 맞고 "brunch"에는 안 맞아요.
    }
    if (score > bestScore) {
// 지금까지 중 제일 높은 점수면
      best = entry.key;
      bestScore = score;
      tie = false;
// 1등을 바꾸고, 동점이 아니라고 적어요.
    } else if (score == bestScore && score > 0) {
// 1등과 점수가 똑같고 0점이 아니면
      tie = true;
// 동점이에요.
    }
  }
  return tie ? 'other' : best;
// 동점이면(헷갈리면) other, 아니면 1등 카테고리예요. 틀린 카테고리보다 other가 안전해서 그래요.
// 예: "run errands" → body 1점, chores 1점 → 동점 → other
}
