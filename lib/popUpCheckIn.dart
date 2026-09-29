import 'package:flutter/material.dart';

class popUpCheckIn extends StatefulWidget {
  const popUpCheckIn({super.key});

  @override
  State<popUpCheckIn> createState() => _popUpCheckInState();
}

class _popUpCheckInState extends State<popUpCheckIn> {
  final TextEditingController sleepController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Check-In'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: sleepController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'How many hours did you sleep?',
              hintText: 'for example: 8',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            print(sleepController.text);
            Navigator.of(context).pop();
          },
          child: const Text('Save'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}