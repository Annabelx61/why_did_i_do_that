class CheckIn {
  final DateTime dateTime;
  final String session;

  final int mood;
  final int energy;
  final int stress;
  final int focus;

  final String? sleep;
  final String? location;
  final String? whoAmIWith;
  final String? trigger;
  final String? response;

  const CheckIn({
    required this.dateTime,
    required this.session,
    required this.mood,
    required this.energy,
    required this.stress,
    required this.focus,
    this.sleep,
    this.location,
    this.whoAmIWith,
    this.trigger,
    this.response,
  });

  // Converts the Dart object into data Firestore can store.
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
    };
  }

  // Recreates a Dart object from a Firestore document.
  factory CheckIn.fromMap(Map<String, dynamic> map) {
    return CheckIn(
      dateTime: DateTime.parse(map['dateTime'] as String),
      session: map['session'] as String,
      mood: (map['mood'] as num).toInt(),
      energy: (map['energy'] as num).toInt(),
      stress: (map['stress'] as num).toInt(),
      focus: (map['focus'] as num).toInt(),
      sleep: map['sleep'] as String?,
      location: map['location'] as String?,
      whoAmIWith: map['whoAmIWith'] as String?,
      trigger: map['trigger'] as String?,
      response: map['response'] as String?,
    );
  }
}