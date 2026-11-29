
class CheckIn {
  final DateTime dateTime;
  final String session;

  final int mood;
  final int energy;
  final int stress;
  final int focus;

  final String? sleep;
  final List<String> location;
  final List<String> whoAmIWith;
  final List<String> trigger;
  final List<String> response;
  final List<String> hydration;
  final List<String> exercise;
  final List<String> nutrition;

  final String? reflection;

  const CheckIn({
    required this.dateTime,
    required this.session,
    required this.mood,
    required this.energy,
    required this.stress,
    required this.focus,
    this.sleep,
    this.location = const [],
    this.whoAmIWith = const [],
    this.trigger = const [],
    this.response = const [],
    this.hydration = const [],
    this.exercise = const [],
    this.nutrition = const [],
    this.reflection,
  });

  Map<String, dynamic> toMap() {
    return {
      'dateTime': dateTime.toIso8601String(),
      'session': session,
      'mood': mood,
      'energy': energy,
      'stress': stress,
      'focus': focus,
      'sleep': sleep,
      'location': location,
      'whoAmIWith': whoAmIWith,
      'trigger': trigger,
      'response': response,
      'hydration': hydration,
      'exercise': exercise,
      'nutrition': nutrition,
      'reflection': reflection,
    };
  }

  factory CheckIn.fromMap(Map<String, dynamic> map) {
    return CheckIn(
      dateTime: DateTime.parse(map['dateTime'] as String),
      session: map['session'] as String,
      mood: (map['mood'] as num).toInt(),
      energy: (map['energy'] as num).toInt(),
      stress: (map['stress'] as num).toInt(),
      focus: (map['focus'] as num).toInt(),
      sleep: map['sleep'] as String?,
      location: _readSelections(map['location']),
      whoAmIWith: _readSelections(map['whoAmIWith']),
      trigger: _readSelections(map['trigger']),
      response: _readSelections(map['response']),
      hydration: _readSelections(map['hydration']),
      exercise: _readSelections(map['exercise']),
      nutrition: _readSelections(map['nutrition']),
      reflection: map['reflection'] as String?,
    );
  }

  static List<String> _readSelections(Object? value) {
    if (value is String) return [value];
    if (value is List) return value.whereType<String>().toList();
    return const [];
  }
}
