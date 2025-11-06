import '../models/chore.dart';

class TasksConfig {
  static List<Chore> getDefaultChores() {
    return [
      Chore(title: 'Exercise'),
      Chore(title: 'Brush your teeth'),
      Chore(title: 'Morning routine'),
      Chore(title: 'Look at the phone just 30 mins'),
    ];
  }

  static List<String> getTaskNames() {
    return [
      'Exercise',
      'Brush your teeth',
      'Morning routine',
      'Look at the phone just 30 mins',
    ];
  }
}
