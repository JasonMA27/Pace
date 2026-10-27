// 카테고리마다 더 쉬운 단계 사다리를 한 세트씩 적어 둔 파일.
// 할 일마다 쉬운 단계를 따로 만들지 않고, 같은 카테고리의 할 일은 이 사다리를 같이 빌려 씀.

const List<String> categories = ['study', 'chores', 'body', 'messages', 'other'];
// 카테고리 이름 목록. 할 일 추가 화면의 칩(선택 버튼)을 이 순서대로 보여주면 됨.

const Map<String, String> categoryLabels = {
  'study': 'Study / Work',
  'chores': 'Chores',
  'body': 'Body',
  'messages': 'Messages',
  'other': 'Other',
};
// 칩에 화면으로 보여줄 이름. 왼쪽은 코드에서 쓰는 이름, 오른쪽은 사용자가 보는 글자.

const Map<String, List<String>> ladders = {
// 카테고리 이름 → 사다리(문장 3개) 목록. 줄 순서가 점점 더 쉬워지는 순서임.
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
// 이 할 일을 지금 단계(level)에서 화면에 뭐라고 보여줄까를 알려주는 함수.
  if (level <= 0) return title;
// 0단계는 사용자가 쓴 글 그대로
  final ladder = ladders[category] ?? ladders['other']!;
// 이 카테고리의 사다리를 꺼내고, 모르는 카테고리면 'other' 사다리를 쓴다 (!는 비어 있지 않다고 내가 보장한다는 뜻)
  if (level > ladder.length) return ladder.last;
// 단계가 사다리보다 커져도 에러가 나지 않게, 맨 마지막 문장을 그대로 보여줌.
  return ladder[level - 1];
// 1단계 → 사다리 0번째 줄, 2단계 → 1번째 줄, 3단계 → 2번째 줄 (번호는 0부터 시작하니까 1을 뺌)
}

bool atLadderEnd(String category, int level) {
// 사다리 끝까지 내려왔는지 알려줌. 끝이면 Make it easier 대신 Skip 버튼을 보여준다.
  final ladder = ladders[category] ?? ladders['other']!;
  return level >= ladder.length;
// 지금 단계가 사다리 줄 수(3) 이상이면 true.
}
