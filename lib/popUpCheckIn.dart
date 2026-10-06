import 'package:flutter/material.dart';

class PopUpCheckIn extends StatefulWidget {
  const PopUpCheckIn({super.key});

  @override
  State<PopUpCheckIn> createState() => _PopUpCheckInState();
}

class _PopUpCheckInState extends State<PopUpCheckIn> {
  // 1–5 sliders
  int mood = 3;
  int energy = 3;
  int stress = 3;
  int focus = 3;

  // Dropdown values
  String? sleep;
  String? location;
  String? whoAmIWith;
  String? trigger;
  String? response;

  final List<String> sleepOptions = [
    'Below 4 hours',
    '4-6 hours',
    '6-8 hours',
    '8-10 hours',
    '10+ hours',
  ];

  final List<String> locationOptions = [
    'In transit',
    'Private living space',
    'Quiet public space',
    'Work/ school zone',
    'Lively/ crowded space',
    'Outdoors/ nature',
    'Waiting area',
  ];

  final List<String> peopleOptions = [
    'Alone',
    'Family',
    'Partner',
    'Friend',
    'Colleague / coworker',
    'Stranger',
  ];

  final List<String> triggerOptions = [
    'Studying',
    'Working',
    'Playing',
    'Socializing',
    'Alone',
    'Scrolling',
    'Thinking/ ruminating',
    'Conflict',
    'Something went wrong',
    'Nothing particular',
    'Other',
  ];

  final List<String> responseOptions = [
    'Work',
    'Avoid',
    'Sleep',
    'Eat',
    'Scroll',
    'Talk to someone',
    'Exercise',
    'Quit',
    'Continue',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Check-In'),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // MOOD 

            _buildSlider(
              label: 'How are you feeling?',
              value: mood,
              onChanged: (value) {
                setState(() {
                  mood = value;
                });
              },
            ),

            _buildSlider(
              label: 'Mental energy',
              value: energy,
              onChanged: (value) {
                setState(() {
                  energy = value;
                });
              },
            ),

            _buildSlider(
              label: 'How stressed are you?',
              value: stress,
              onChanged: (value) {
                setState(() {
                  stress = value;
                });
              },
            ),

            _buildSlider(
              label: 'Can you concentrate?',
              value: focus,
              onChanged: (value) {
                setState(() {
                  focus = value;
                });
              },
            ),

            const SizedBox(height: 12),

            // SLEEP 

            _buildDropdown(
              label: 'How much did you sleep?',
              value: sleep,
              items: sleepOptions,
              onChanged: (value) {
                setState(() {
                  sleep = value;
                });
              },
            ),

            const SizedBox(height: 12),

            // CONTEXT

            _buildDropdown(
              label: 'Where are you?',
              value: location,
              items: locationOptions,
              onChanged: (value) {
                setState(() {
                  location = value;
                });
              },
            ),

            const SizedBox(height: 12),

            _buildDropdown(
              label: 'Who are you with?',
              value: whoAmIWith,
              items: peopleOptions,
              onChanged: (value) {
                setState(() {
                  whoAmIWith = value;
                });
              },
            ),

            const SizedBox(height: 12),

            // TRIGGER 

            _buildDropdown(
              label: 'What was happening immediately before?',
              value: trigger,
              items: triggerOptions,
              onChanged: (value) {
                setState(() {
                  trigger = value;
                });
              },
            ),

            const SizedBox(height: 12),

            // RESPONSE

            _buildDropdown(
              label: 'What do you feel like doing?',
              value: response,
              items: responseOptions,
              onChanged: (value) {
                setState(() {
                  response = value;
                });
              },
            ),
          ],
        ),
      ),

      // BUTTONS

      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: () {
            // For now, print the values.
            print('Mood: $mood');
            print('Energy: $energy');
            print('Stress: $stress');
            print('Focus: $focus');
            print('Sleep: $sleep');
            print('Context: $location');
            print('With: $whoAmIWith');
            print('Trigger: $trigger');
            print('Response: $response');

            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }

  // SLIDER

  Widget _buildSlider({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $value',
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),

        Slider(
          min: 1,
          max: 5,
          divisions: 4,
          value: value.toDouble(),
          label: value.toString(),
          onChanged: (double newValue) {
            onChanged(newValue.round());
          },
        ),

        const SizedBox(height: 8),
      ],
    );
  }

  // DROPDOWN

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,

      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),

      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),

      onChanged: onChanged,
    );
  }
}