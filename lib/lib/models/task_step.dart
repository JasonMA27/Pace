// One micro-step in the daily plan.
class TaskStep {
  final String time; // "HH:mm"
  final String title;
  final String? voice; // line read aloud by TTS later? 

  const TaskStep({required this.time, required this.title, this.voice});
}
