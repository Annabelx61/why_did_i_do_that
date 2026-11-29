import 'package:flutter_test/flutter_test.dart';
import 'package:why_did_i_do_that/Services/check_in.dart';

void main() {
  test('reads previous single-value selections as lists', () {
    final checkIn = CheckIn.fromMap({
      'dateTime': '2026-01-02T03:04:05.000',
      'session': 'Morning',
      'mood': 3,
      'energy': 4,
      'stress': 2,
      'focus': 5,
      'location': 'Outdoors / nature',
      'trigger': 'Ruminating',
    });

    expect(checkIn.location, ['Outdoors / nature']);
    expect(checkIn.trigger, ['Ruminating']);
    expect(checkIn.response, isEmpty);
    expect(checkIn.reflection, isNull);
  });

  test('round-trips multiple selections and reflection', () {
    final checkIn = CheckIn(
      dateTime: DateTime(2026, 1, 2),
      session: 'Morning',
      mood: 3,
      energy: 4,
      stress: 2,
      focus: 5,
      trigger: const ['Ruminating', 'Socializing'],
      reflection: 'I felt more grounded after writing this down.',
    );

    final restored = CheckIn.fromMap(checkIn.toMap());

    expect(restored.trigger, ['Ruminating', 'Socializing']);
    expect(restored.reflection, checkIn.reflection);
  });
}
