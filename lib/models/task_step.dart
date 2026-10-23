import '../logic/ladders.dart';
// 카테고리별 사다리 파일. 아래 shownText에서 textForLevel을 쓰려고 가져옴.

// One micro-step in the daily plan.
// 설명 글(주석).

class TaskStep {
// TaskStep이라는 이름의 양식(클래스)을 만듦. 이제부터 TaskStep 하나가 할 일 카드 한 장임.

  final int? id;
// 할 일마다 붙는 번호표. 저장할 때 TaskStore(나중엔 DB)가 붙여 즘. 처음 만들 때는 비어 있다(null).

  final String time; // "HH:mm"
// 시간 칸. String은 글자("14:30"). final은 한 번 정하면 못 바꾼다는 뜻.

  final String title;
// 사용자가 쓴 할 일 이름 칸. 글자임. (Make it easier를 눌러도 이 칸은 안 바뀜)

  final String category;
// 카테고리 칸: 'study', 'chores', 'body', 'messages', 'other' 중 하나.

  final int level;
// 지금 몇 단계인지 적는 칸. 0 = 처음 그대로, 1 = 한 번 쉽게, 2 = 두 번 쉽게...

  const TaskStep({
    this.id,
    required this.time,
    required this.title,
    this.category = 'other',
    this.level = 0,
  });
// 카드를 만드는 방법(생성자).
// required: time과 title은 꼭 채워야 함.
// category = 'other', level = 0: 안 채우면 이 값으로 들어감 (기본값).

  String get shownText => textForLevel(title, category, level);
// 화면에 지금 보여줄 글자. 0단계면 title 그대로, 1단계부터는 사다리 문장.

  TaskStep copyWith({int? id, String? category, int? level}) {
// 카드는 한 번 만들면 못 바꾸니까(final), 일부만 다른 새 카드를 만들어 주는 함수.
// 바꾸고 싶은 것만 적으면 됨. 예)step.copyWith(category: 'body')
    return TaskStep(
      id: id ?? this.id,
      time: time,
      title: title,
      category: category ?? this.category,
      level: level ?? this.level,
// 새로 준 값이 있으면 그걸, 없으면 원래 값을 씀. (??는 "왼쪽이 비어 있으면 오른쪽")
    );
  }
}
// end.

