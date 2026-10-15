import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
// 앞 파일과 같은 3개예요. 타이머, 숫자 폭 맞추기, 화면 부품.

class ReminderScreen extends StatefulWidget {
// 재알림 화면 부품이에요. 남은 시간이 계속 바뀌어서 StatefulWidget이에요.

  final String taskTitle;
// 이 화면이 받아서 보여줄 "다음 할 일 제목"이에요. Focus Screen에서 넘겨줘요.

  const ReminderScreen({super.key, required this.taskTitle});
// 만들 때 taskTitle을 꼭 줘야 해요 (required).

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
// 기억 상자 만들기.
}

class _ReminderScreenState extends State<ReminderScreen> {
  static const Color sage = Color(0xFF8A9A86);
  static const Color ink = Color(0xFF2C302E);
// 앞 파일과 같은 색 이름이에요.

  // Change to Duration(seconds: 10) while testing.
  static const Duration _total = Duration(minutes: 30);
// 전체 시간 30분. Duration은 "시간 길이"를 담는 종류예요. 테스트할 때는 seconds: 10으로 바꾸면 10초 만에 끝나서 편해요.

  late Duration _remaining;
// 남은 시간. late는 "지금은 비워 두지만 쓰기 전에 꼭 채울게요"라는 약속이에요. (아래 initState에서 채워요)

  Timer? _timer;
// 1초마다 움직이는 타이머를 담는 칸.

  bool get _finished => _remaining <= Duration.zero;
// 끝났는지 알려주는 계산이에요. 남은 시간이 0 이하면 true. bool은 "맞다/아니다" 값이에요.

  @override
  void initState() {
// 화면이 만들어질 때 한 번 실행.
    super.initState();
    _remaining = _total;
// 남은 시간을 30분으로 채워요.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
// 1초마다 아래 중괄호 안을 실행해요.
      if (_finished) return;
// 이미 끝났으면 아무것도 안 해요.
      setState(() => _remaining -= const Duration(seconds: 1));
// 남은 시간에서 1초를 빼고, 화면을 다시 그려요.
      if (_finished) {
// 빼고 나서 0이 됐다면
        _timer?.cancel();
// 타이머를 꺼요 (더 돌 필요 없으니까).
        // TODO: fire a local notification + TTS nudge here.
// 나중에 여기서 진짜 알림 + 음성을 보낼 자리예요. 지금은 비어 있어요.
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
// 화면이 닫힐 때 타이머를 꺼요. (안 끄면 화면이 없는데도 계속 돌아요)
    super.dispose();
  }

  String get _timeText {
// 남은 시간을 "28:30" 같은 글자로 만들어 줘요.
    final m = _remaining.inMinutes.toString().padLeft(2, '0');
// 남은 시간을 "분"으로 (1710초 → 28), 두 자리로 맞춰요.
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
// 남은 "초"를 60으로 나눈 나머지 (1710 % 60 = 30). 두 자리로.
    return '$m:$s';
// "28:30"
  }

  double get _progress =>
      _remaining.inSeconds / _total.inSeconds; // 1.0 -> 0.0
// 링이 얼마나 남았는지(0~1). 1710 / 1800 = 0.95. 처음엔 1.0, 끝나면 0.0이에요.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sage,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
// 앞 화면과 같은 뼈대예요 (배경, 안전 영역, 여백, 세로 쌓기).
            children: [
              const Text(
                'Pace.',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
// 맨 위 로고 글자.
              const Spacer(),
// 남는 공간 (위쪽).
              _buildTimerPanel(),
// 가운데 패널.
              const Spacer(),
// 남는 공간 (아래쪽). Spacer가 위아래로 2개라서 패널이 가운데 와요.
              _buildActions(),
// 아래 버튼 2개.
            ],
          ),
        ),
      ),
    );
  }

  // Frosted panel with the countdown ring
  Widget _buildTimerPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(140),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withAlpha(110), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withAlpha(90),
            blurRadius: 28,
            spreadRadius: 6,
          ),
          BoxShadow(
            color: Colors.white.withAlpha(60),
            blurRadius: 60,
            spreadRadius: 12,
          ),
        ],
      ),
// 여기까지 Focus Screen의 뿌연 패널과 똑같은 꾸미기예요 (반투명 흰색, 둥근 모서리, 테두리, 빛 번짐 2겹).
      child: Column(
        children: [
          Text(
            _finished ? "It's time to start" : 'Take a breather',
// 끝났으면 "It's time to start", 아니면 "Take a breather". 이게 시간이 0이 되면 글자가 바뀌는 부분이에요.
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            height: 220,
// 링 영역 크기 220×220.
            child: Stack(
// Stack: 부품들을 겹쳐서 쌓아요 (링 위에 숫자 글자).
              alignment: Alignment.center,
// 겹친 것들을 가운데 맞춰요.
              children: [
                SizedBox.expand(
// 부모 크기(220×220)만큼 꽉 채워요.
                  child: CircularProgressIndicator(
// 동그란 링 진행 표시예요.
                    value: _progress,
// 링이 얼마나 찼는지 (1.0 → 0.0으로 줄어요).
                    strokeWidth: 8,
// 링 두께.
                    strokeCap: StrokeCap.round,
// 링 끝을 둥글게.
                    backgroundColor: Colors.white.withAlpha(120),
// 링의 빈 부분 색 (반투명 흰색).
                    valueColor: const AlwaysStoppedAnimation<Color>(sage),
// 링의 찬 부분 색 (sage green).
                  ),
                ),
                Text(
                  _timeText,
// 가운데 "28:30" 글자.
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    fontFeatures: [FontFeature.tabularFigures()],
// 숫자 폭을 똑같이 해서, 1초마다 숫자가 바뀌어도 글자가 흔들리지 않아요.
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Up next',
            style: TextStyle(fontSize: 14, color: ink.withAlpha(153)),
          ),
          const SizedBox(height: 6),
          Text(
            widget.taskTitle,
// 다음 할 일 제목. widget.은 "내 부모 부품(ReminderScreen)이 가진 값"을 꺼내는 방법이에요.
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ink,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        SizedBox(
          height: 64,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
// 누르면 이 화면을 닫고 이전 화면(Focus Screen)으로 돌아가요. pop = "맨 위 화면 꺼내기".
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFDFBF7),
              foregroundColor: ink,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              textStyle:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            child: const Text("I'm ready, start now"),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
// 이 버튼도 똑같이 이전 화면으로 돌아가요.
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withAlpha(102),
              foregroundColor: ink,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              textStyle: const TextStyle(fontSize: 14),
            ),
            child: const Text('Cancel reminder'),
          ),
        ),
      ],
    );
  }
}
