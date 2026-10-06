import 'package:flutter/material.dart';
import 'package:why_did_i_do_that/popUpCheckIn.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center (
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('How are you doing today?'),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return const PopUpCheckIn();
                },
              );
            },
            child: const Text('Check-In'),
          ),
        ],
      ),
    );
  }
}
