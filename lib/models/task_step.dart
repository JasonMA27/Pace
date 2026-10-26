// One micro-step in the daily plan.
class TaskStep {
  final String time; // "HH:mm" - 24 hour time (1:30pm = 13:30)
  final String title; // task name
  final String? voice; // line read aloud by TTS later? 

  const TaskStep({required this.time, required this.title, this.voice});
}
