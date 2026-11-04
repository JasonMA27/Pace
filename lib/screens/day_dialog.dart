import 'package:flutter/material.dart';
// 화면 부품 상자.

import '../data/task_store.dart';
// 할 일 저장 창구.

import '../logic/category_guess.dart';
// 글을 보고 카테고리를 추측하는 함수.

import '../logic/ladders.dart';
// 카테고리 목록과 화면용 이름.

import '../models/task_step.dart';
// 할 일 카드 양식.

// 캘린더에서 날짜를 누르면 뜨는 그날의 팝업 
// 뒤에 캘린더 화면이 어둡게(희미하게) 보이고, 왼쪽 위 뒤로 가기 버튼을 누르면 닫힘
// 캘린더 파일에서는 이 함수 하나만 부르면 돰: showDayDialog(context, 날짜)
Future<void> showDayDialog(BuildContext context, DateTime day) {
  return showDialog<void>(
// 화면 위에 팝업을 띄움.
    context: context,
    barrierColor: Colors.black.withAlpha(110),
// 팝업 뒤쪽을 검은색 43%로 덮어요. 그래서 캘린더가 희미하게 보임. 숫자를 줄이면 더 선명해짐.
    builder: (_) => _DayDialog(day: day),
  );
}

class _DayDialog extends StatefulWidget {
  final DateTime day;
// 어느 날짜의 팝업인지.
  const _DayDialog({required this.day});

  @override
  State<_DayDialog> createState() => _DayDialogState();
}

class _DayDialogState extends State<_DayDialog> {
  static const Color sage = Color(0xFF8A9A86);
  static const Color ink = Color(0xFF2C302E);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
// 달 이름, 요일 이름 목록. 번호로 꺼내 씀.

  final TextEditingController _controller = TextEditingController();
// 입력칸의 글을 읽어 오는 리모컨.

  List<TaskStep> _tasks = [];
// 이 날짜에 이미 저장된 할 일들.

  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
// 새 할 일의 시간. 처음엔 09:00.

  String _category = 'other';
// 새 할 일의 카테고리. 처음엔 other.

  bool _pickedByUser = false;
// 사용자가 칩을 직접 눌렀는지. 눌렀으면 그 뒤로는 추측으로 덮어쓰지 않음.

  @override
  void initState() {
    super.initState();
    _load();
// 팝업이 열리면 저장된 할 일을 불러옴.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await TaskStore.tasksOn(widget.day);
// 창구에서 이 날짜의 할 일을 받아 옴. (기다려야 해서 await)
    if (!mounted) return;
// 기다리는 사이에 팝업이 닫혔으면 아무것도 안 함.
    setState(() => _tasks = list);
  }

  String get _timeText {
    final h = _time.hour.toString().padLeft(2, '0');
    final m = _time.minute.toString().padLeft(2, '0');
    return '$h:$m';
// "09:05" 모양 글자.
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _add() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    await TaskStore.add(
      widget.day,
      TaskStep(time: _timeText, title: title, category: _category),
    );
// 창구에 저장.
    _controller.clear();
    setState(() {
      _category = 'other';
      _pickedByUser = false;
// 다음 할 일을 위해 입력칸과 카테고리를 처음 상태로 돌려놓음.
    });
    await _load();
// 목록을 다시 불러와서 방금 추가한 게 보이게 함.
  }

  Future<void> _changeCategory(TaskStep step, String category) async {
    if (step.id == null) return;
    await TaskStore.updateCategory(widget.day, step.id!, category);
// 저장된 할 일의 카테고리를 바꾼다.
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.day;
    final dateText = '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';
// 예) "Tue, Oct 20". weekday는 월요일=1이라서 1을 빼서 목록 번호로 씀.
    final hasText = _controller.text.trim().isNotEmpty;
    final unsure = hasText && _category == 'other';
// 글은 썼는데 카테고리가 other면 잘 모르겠어요 상태. 안내 글을 보여줌.

    return Dialog(
      backgroundColor: const Color(0xFFFDFBF7),
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
// 큰 화면(크롬)에서 너무 넓어지지 않게 함.
        child: SingleChildScrollView(
// 내용이 길어지거나 키보드가 올라오면 스크롤이 됨.
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
// 뒤로 가기: 팝업을 닫으면 캘린더 화면이 다시 보임.
                    icon: const Icon(Icons.arrow_back, color: ink),
                    tooltip: 'Back',
                  ),
                  Text(dateText,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700, color: ink)),
                ],
              ),
              const SizedBox(height: 8),
              if (_tasks.isEmpty)
// 할 일이 없으면 안내 글, 있으면 아래 목록.
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('No tasks yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: ink.withAlpha(153))),
                )
              else
                for (final s in _tasks) _buildTaskRow(s),
// 저장된 할 일을 한 줄씩 보여줌
              const Divider(height: 28),
              TextField(
                controller: _controller,
                style: const TextStyle(fontSize: 20, color: ink),
                decoration: const InputDecoration(
                  hintText: 'What do you want to do?',
                  hintStyle: TextStyle(fontSize: 20),
                ),
                onChanged: (text) {
                  setState(() {
                    if (!_pickedByUser) _category = guessCategory(text);
// 글이 바뀔 때마다 카테고리를 추측해서 칩을 미리 골라둠. 모르겠으면 other.
                  });
                },
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categories)
                    ChoiceChip(
                      label: Text(categoryLabels[c]!, style: const TextStyle(fontSize: 16)),
                      selected: _category == c,
                      selectedColor: sage.withAlpha(120),
                      onSelected: (_) => setState(() {
                        _category = c;
                        _pickedByUser = true;
// 사용자가 직접 고침. 이 뒤로는 추측이 덮어쓰지 않음.
                      }),
                    ),
                ],
              ),
              if (unsure)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Not sure about this one. Pick a category if you like.',
                      style: TextStyle(fontSize: 15, color: ink.withAlpha(153))),
// 잘 모르겠을 때만 보이는 안내 글.
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _pickTime,
                    child: Text('Time  $_timeText',
                        style: const TextStyle(fontSize: 18, color: ink)),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: hasText ? _add : null,
// 글이 없으면 Add 버튼이 흐려짐.
                    style: ElevatedButton.styleFrom(
                      backgroundColor: sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: const Text('Add', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskRow(TaskStep s) {
// 저장된 할 일 한 줄: 시간 + 제목 + 카테고리(눌러서 바꾸기).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(s.time, style: TextStyle(fontSize: 18, color: ink.withAlpha(153))),
          const SizedBox(width: 12),
          Expanded(
            child: Text(s.title, style: const TextStyle(fontSize: 20, color: ink)),
          ),
          PopupMenuButton<String>(
// 누르면 카테고리 목록이 뜨는 버튼.
            tooltip: 'Change category',
            onSelected: (c) => _changeCategory(s, c),
// 하나를 고르면 그 카테고리로 바꿈.
            itemBuilder: (_) => [
              for (final c in categories)
                PopupMenuItem(
                  value: c,
                  child: Text(categoryLabels[c]!, style: const TextStyle(fontSize: 18)),
                ),
            ],
            child: Chip(
              label: Text(categoryLabels[s.category] ?? 'Other',
                  style: const TextStyle(fontSize: 14)),
              backgroundColor: sage.withAlpha(80),
              side: BorderSide.none,
            ),
          ),
        ],
      ),
    );
  }
}
