import 'dart:async';
// Timer를 쓰려고 가져와요.

import 'dart:ui' show FontFeature;
// dart:ui 중에서 FontFeature(글자 기능 설정) 하나만 가져와요. show = "이것만".

import 'package:flutter/material.dart';
// 화면 부품 상자.

import '../models/task_step.dart';
// 위에서 만든 TaskStep 카드 양식. ../ 는 "한 폴더 위로 올라가서"예요 (screens → lib → models).

import 'reminder_screen.dart';
// 같은 폴더의 재알림 화면. Remind me 버튼이 이 화면으로 넘어가요.

class FocusScreen extends StatefulWidget {
// FocusScreen 부품을 만들어요. StatefulWidget은 "중간에 값이 바뀌는 부품"이에요 (시계, 현재 할 일 번호가 바뀌니까요).

  const FocusScreen({super.key});
// 부품 만드는 방법. key 이름표는 부모에게 넘겨요.

  @override
  State<FocusScreen> createState() => _FocusScreenState();
// 바뀌는 값들을 기억할 "기억 상자"(State)를 만들어요. 이름 앞의 _ 는 "이 파일 안에서만 쓸 거예요"라는 뜻이에요.
}

class _FocusScreenState extends State<FocusScreen> {
// 위 부품의 기억 상자예요. 실제 코드는 전부 여기 들어 있어요.

  static const Color sage = Color(0xFF8A9A86);
// 배경으로 쓰는 sage green 색에 "sage"라는 이름을 붙여요.
// static const = 모든 곳에서 똑같고, 절대 안 바뀌는 값이에요.

  static const Color ink = Color(0xFF2C302E);
// 글자색(짙은 숯색)에 "ink"라는 이름을 붙여요. 순수한 검정보다 눈이 편해요.

  // Each upcoming row is 44px tall, so 2 rows are visible at once.
  static const double _rowHeight = 44;
// 다음 일정 한 줄의 높이는 44px이에요. double은 소수점이 있을 수 있는 숫자예요.

  static const int _visibleRows = 2;
// 한 번에 보이는 줄 수는 2개예요. int는 정수예요. (이 숫자를 바꾸면 보이는 개수가 바뀌어요)

  // Placeholder data. Replace with SQLite data later.
  final List<TaskStep> _steps = const [
// 임시 할 일 목록이에요. List<TaskStep> = "TaskStep 카드들을 줄 세운 것".
// 나중에 SQLite에서 읽어온 진짜 데이터로 바꿀 자리예요.

    TaskStep(time: '14:30', title: 'Sit at your desk and open the assignment file'),
    TaskStep(time: '15:00', title: 'Research for 10 minutes'),
    TaskStep(time: '16:00', title: 'Stretch for a few minutes'),
    TaskStep(time: '17:00', title: 'Reply to one email'),
    TaskStep(time: '18:00', title: 'Dinner and rest'),
    TaskStep(time: '19:30', title: 'Write down one thing for tomorrow'),
// 카드 6장이에요. 번호는 0부터 시작해서 0~5번이에요. voice는 안 채웠어요 (비어 있어도 되니까요).
  ];

  final ScrollController _scroll = ScrollController();
// 다음 일정 목록의 스크롤을 조종하는 리모컨이에요. 스크롤바와 목록이 같은 리모컨을 써야 둘이 같이 움직여요.

  int _index = 0;
// 지금 몇 번째 할 일인지 가리키는 손가락이에요. 처음엔 0번.

  String _now = '';
// 화면에 보여줄 현재 시각 글자예요. 처음엔 비어 있다가 _tick이 채워요.

  Timer? _clock;
// 시계를 움직이는 타이머를 담는 칸이에요. ?는 "아직 없을 수도 있어요"예요.

  TaskStep? get _current => _index < _steps.length ? _steps[_index] : null;
// "지금 할 일"을 알려주는 계산이에요.
// _index가 6보다 작으면 → _steps[_index] 카드를 줘요. 아니면(전부 끝) → null(없음)을 줘요.
// 예: _index=1이면 "Research for 10 minutes" 카드.

  List<TaskStep> get _upcoming => _steps.skip(_index + 1).toList();
// "다음 일정들"이에요. skip(_index+1) = 손가락 번호 + 1개를 건너뛰고 나머지 전부, toList() = 다시 줄로 만들어요.
// 예: _index=0이면 [1][2][3][4][5] 다섯 장.

  @override
  void initState() {
// 이 화면이 처음 만들어질 때 딱 한 번 실행돼요.
    super.initState();
// 부모가 해야 할 시작 준비를 먼저 해요. (꼭 맨 위에 적어요)
    _tick();
// 바로 한 번 시각을 읽어요. 안 하면 15초 동안 시각이 빈칸이에요.
    _clock = Timer.periodic(const Duration(seconds: 15), (_) => _tick());
// 15초마다 _tick을 실행하는 타이머를 켜요. (_)는 "타이머가 주는 값인데 안 쓸 거예요"라는 뜻이에요.
  }

  @override
  void dispose() {
// 이 화면이 사라질 때 한 번 실행돼요. 정리하는 곳이에요.
    _clock?.cancel();
// 타이머를 꺼요. ?. 은 "있을 때만"이에요. 안 끄면 화면이 없는데도 타이머가 계속 돌아요.
    _scroll.dispose();
// 스크롤 리모컨을 반납해요.
    super.dispose();
// 부모의 정리도 해요. (꼭 맨 아래에 적어요)
  }

  void _tick() {
// "지금 시각을 읽어서 화면에 반영해 줘" 함수예요.
    final d = DateTime.now();
// 지금 날짜+시간을 가져와서 d라고 불러요.
    final h = d.hour.toString().padLeft(2, '0');
// 시(hour)를 글자로 바꾸고, 두 자리가 되도록 앞에 0을 채워요. 9 → "09", 14 → "14".
    final m = d.minute.toString().padLeft(2, '0');
// 분도 똑같이. 5 → "05".
    setState(() => _now = '$h:$m');
// _now를 "14:05" 같은 글자로 바꾸고, "화면 다시 그려!"라고 알려요 (setState).
// '$h:$m' 은 글자 안에 변수 값을 끼워 넣는 방법이에요.
  }

  void _complete() {
// Done! 버튼을 눌렀을 때 실행돼요.
    if (_current != null) setState(() => _index++);
// 지금 할 일이 있으면(null이 아니면) 손가락을 한 칸 앞으로(_index++) 옮기고 화면을 다시 그려요.
  }

  void _remindLater() {
// Remind me 버튼을 눌렀을 때 실행돼요.
    final current = _current;
// 지금 할 일을 current에 복사해요.
    if (current == null) return;
// 할 일이 없으면 아무것도 안 하고 끝내요.
    Navigator.of(context).push(
// 화면 쌓기 도구(Navigator)에 "새 화면을 위에 올려줘"라고 시켜요.
      MaterialPageRoute(
// 화면이 옆에서 밀려 들어오는 이동 방식이에요.
        builder: (_) => ReminderScreen(taskTitle: current.title),
// 올릴 화면은 ReminderScreen이고, 지금 할 일의 제목을 같이 넘겨요. (재알림 화면에 "Up next"로 보여요)
      ),
    );
  }

  void _simplify() {
    // TODO: replace the current step with a smaller micro-step.
// Make it easier 버튼이에요. 아직 비어 있어서 눌러도 아무 일도 안 일어나요. TODO = "나중에 할 일".
  }

  @override
  Widget build(BuildContext context) {
// 화면을 그리는 함수예요. 값이 바뀔 때(setState)마다 다시 실행돼요.
    final current = _current;
// 지금 할 일을 current에 담아요.

    return Scaffold(
// Scaffold: 한 화면의 기본 뼈대예요 (배경, 본문 자리).
      backgroundColor: sage,
// 배경색은 sage green.
      body: SafeArea(
// SafeArea: 폰 맨 위 노치(카메라 구멍)나 아래 바에 안 가려지게 안쪽으로 들여 줘요.
        child: Padding(
// Padding: 가장자리 여백이에요.
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
// 왼쪽 20, 위 16, 오른쪽 20, 아래 16.
          child: Column(
// Column: 부품들을 위에서 아래로 쌓아요.
            crossAxisAlignment: CrossAxisAlignment.stretch,
// 가로로는 꽉 차게 늘려요.
            children: [
              _buildHeader(),
// ① 맨 위: Pace. 로고 + 진행바
              const SizedBox(height: 18),
// 빈 공간 18px.
              _buildNowPanel(current),
// ② 뿌연 흰 패널: 지금 시각 + 지금 할 일
              const SizedBox(height: 18),
              _buildUpcoming(),
// ③ 다음 일정 2개(스크롤)
              const Spacer(),
// Spacer: 남는 공간을 전부 차지해서 아래 버튼을 맨 아래로 밀어 내려요.
              _buildActions(current != null),
// ④ 버튼들. 할 일이 있을 때만(true) 버튼이 눌려요.
            ],
          ),
        ),
      ),
    );
  }

  // Pace. logo + daily progress bar
  Widget _buildHeader() {
// 머리 부분을 만들어 주는 함수예요.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
// 왼쪽 정렬.
      children: [
        const Text(
          'Pace.',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
// 글자 "Pace."를 20 크기, 굵게(700), 흰색으로.
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
// 가로로 길쭉한 진행바예요.
          value: _index / _steps.length,
// 얼마나 찼는지(0~1). 예: _index=2 → 2/6 = 0.33 → 33% 찼어요.
          minHeight: 6,
// 두께 6px.
          borderRadius: BorderRadius.circular(3),
// 모서리를 둥글게.
          backgroundColor: Colors.white.withAlpha(71),
// 빈 부분 색: 흰색을 투명도 71/255(약 28%)로 흐리게.
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
// 찬 부분 색: 항상 흰색. (색이 안 변하는 고정값이라는 뜻이에요)
        ),
      ],
    );
  }

  // Frosted panel with a soft, hazy edge
  Widget _buildNowPanel(TaskStep? current) {
// 지금 할 일 패널을 만들어요. current가 null(없음)일 수도 있어서 TaskStep? 이에요.
    return Container(
// Container: 색, 모서리, 테두리를 줄 수 있는 상자예요.
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
// 상자 안쪽 여백: 좌우 22, 위아래 28.
      decoration: BoxDecoration(
// 상자 꾸미기.
        color: Colors.white.withAlpha(140),
// 배경: 흰색을 투명도 140/255(약 55%)로. 그래서 "뿌연 흰색"이에요.
        borderRadius: BorderRadius.circular(28),
// 둥근 모서리 28.
        border: Border.all(color: Colors.white.withAlpha(110), width: 1.5),
// 얇은 반투명 테두리(두께 1.5).
        boxShadow: [
// 그림자 목록. 여기서는 그림자 색을 흰색으로 해서 "빛 번짐(glow)" 효과를 내요.
          BoxShadow(
            color: Colors.white.withAlpha(90),
            blurRadius: 28,
            spreadRadius: 6,
          ),
// 첫 번째 번짐: blurRadius는 얼마나 흐릿한지, spreadRadius는 얼마나 넓게 퍼지는지예요.
          BoxShadow(
            color: Colors.white.withAlpha(60),
            blurRadius: 60,
            spreadRadius: 12,
          ),
// 두 번째, 더 넓고 더 연한 번짐. 두 겹이라 테두리가 안개처럼 보여요.
        ],
      ),
      child: current == null
// 안에 들어갈 내용: 할 일이 없으면(전부 끝) 아래 글자, 있으면 : 뒤의 Column.
          ? const Text(
              "You're all done for today",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: ink),
// 가운데 정렬, 24 크기, 굵게, ink 색.
            )
          : Column(
              children: [
                Text(
                  _now,
// 현재 시각 글자 ("14:30").
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    height: 1,
// 줄 높이 1배 (위아래 공백 없이 딱 붙게).
                    fontFeatures: [FontFeature.tabularFigures()],
// 숫자 폭을 전부 똑같이 맞춰요. 안 하면 "1"이 좁아서 시계가 15초마다 살짝 흔들려요.
                  ),
                ),
                const SizedBox(height: 10),
                Text('Do this now',
                    style: TextStyle(fontSize: 14, color: ink.withAlpha(153))),
// 작은 라벨 글자. ink 색을 투명도 60%로 흐리게. (계산이 들어가서 const를 못 붙여요)
                const SizedBox(height: 14),
                Text(
                  current.title,
// 지금 할 일 제목. 예: "Sit at your desk and open the assignment file".
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    height: 1.35,
// 줄 높이 1.35배. 두 줄로 넘어가도 읽기 편해요.
                  ),
                ),
              ],
            ),
    );
  }

  // Shows only the next 2 steps; scroll to see more. Centered text.
  Widget _buildUpcoming() {
    final items = _upcoming;
// 다음 일정들을 items에 담아요. 예: _index=0이면 5장.
    if (items.isEmpty) return const SizedBox.shrink();
// 하나도 없으면 "크기 0인 빈 부품"을 돌려주고 끝내요. (마지막 할 일일 때)

    final textStyle = TextStyle(fontSize: 14, color: Colors.white.withAlpha(140));
// 다음 일정 글자 스타일을 한 번만 만들어서 아래에서 같이 써요. 흰색 55% = 흐리게.

    return ScrollbarTheme(
// 스크롤바 모양을 정하는 부품이에요.
      data: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(4),
// 스크롤바 두께 4px. WidgetStatePropertyAll은 "눌렀든 안 눌렀든 항상 같은 값"이에요.
        radius: const Radius.circular(2),
// 둥글게.
        thumbColor: WidgetStatePropertyAll(Colors.white.withAlpha(102)),
// 스크롤바 막대 색: 흰색 40%.
      ),
      child: SizedBox(
// SizedBox: 크기를 정해 주는 상자예요.
        height: _rowHeight * _visibleRows,
// 높이 = 44 × 2 = 88px. 그래서 딱 2줄만 보이고, 나머지는 스크롤해야 보여요.
        child: Scrollbar(
// 스크롤바를 붙여요.
          controller: _scroll,
// 아까 만든 리모컨을 연결해요 (목록과 같은 걸로).
          thumbVisibility: true,
// 스크롤바를 항상 보이게 해요.
          child: ListView.builder(
// 줄이 많을 때 쓰는 스크롤 목록이에요. 보이는 줄만 만들어서 가벼워요.
            controller: _scroll,
// 같은 리모컨.
            itemExtent: _rowHeight,
// 한 줄 높이를 44로 고정해요.
            padding: const EdgeInsets.symmetric(horizontal: 12),
// 좌우 여백 12 (스크롤바와 글자가 안 겹치게).
            itemCount: items.length,
// 줄 개수 = 다음 일정 개수.
            itemBuilder: (context, i) {
// i번째 줄을 어떻게 그릴지 알려주는 함수예요. i는 0, 1, 2...
              final s = items[i];
// i번째 다음 일정 카드.
              return Center(
// 가운데에 놓아요.
                child: Row(
// Row: 부품들을 왼쪽에서 오른쪽으로 놓아요.
                  mainAxisAlignment: MainAxisAlignment.center,
// 가운데로 모아요.
                  children: [
                    Text(s.time, style: textStyle),
// 시간 글자 ("15:00").
                    const SizedBox(width: 12),
// 시간과 제목 사이 간격 12.
                    Flexible(
// 공간이 모자라면 줄어들 수 있게 해요.
                      child: Text(
                        s.title,
                        style: textStyle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
// 한 줄까지만.
                        overflow: TextOverflow.ellipsis,
// 넘치면 끝을 "..."으로 줄여요.
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Bottom buttons
  Widget _buildActions(bool enabled) {
// 버튼 3개를 만들어요. enabled가 true면 눌리고, false면 흐려져요.
    return Column(
      children: [
        SizedBox(
          height: 64,
          width: double.infinity,
// 높이 64, 가로는 최대한 넓게.
          child: ElevatedButton(
// 눌리는 버튼이에요.
            onPressed: enabled ? _complete : null,
// 눌렀을 때 실행할 함수. enabled면 _complete, 아니면 null → null이면 버튼이 자동으로 흐려지고 안 눌려요.
            style: ElevatedButton.styleFrom(
// 버튼 모양 설정.
              backgroundColor: const Color(0xFFFDFBF7),
// 버튼 바탕: 따뜻한 크림색.
              foregroundColor: ink,
// 버튼 글자색.
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// 둥근 모서리 20.
              textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
// 글자 20, 굵게.
            ),
            child: const Text('Done!'),
// 버튼 안 글자.
          ),
        ),
        const SizedBox(height: 10),
        Row(
// 작은 버튼 두 개를 나란히.
          children: [
            Expanded(child: _secondaryButton('Remind me in 30 min', enabled ? _remindLater : null)),
// Expanded: 가로 공간을 똑같이 나눠 가져요. 첫 번째 작은 버튼.
            const SizedBox(width: 10),
            Expanded(child: _secondaryButton('Make it easier', enabled ? _simplify : null)),
// 두 번째 작은 버튼.
          ],
        ),
      ],
    );
  }

  Widget _secondaryButton(String label, VoidCallback? onPressed) {
// 작은 버튼 2개가 같은 모양이라 한 번만 만들어 두고 재사용해요. label=글자, onPressed=눌렀을 때 할 일(없을 수도 있음).
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withAlpha(102),
// 바탕: 반투명 흰색(40%).
          foregroundColor: ink,
          elevation: 0,
// 그림자 없애요 (납작하게).
          padding: const EdgeInsets.symmetric(horizontal: 8),
// 좌우 여백 8 (글자가 긴 버튼이라 좁게).
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontSize: 14),
        ),
        child: Text(label, textAlign: TextAlign.center),
// 버튼 글자. 두 줄이 돼도 가운데 정렬.
      ),
    );
  }
}
// _FocusScreenState 끝.
