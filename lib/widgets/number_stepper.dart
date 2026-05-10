import 'package:flutter/material.dart';

class NumberStepper extends StatelessWidget {

  final int value;
  final Function(int) onChanged;

  const NumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {

    return Row(
      children: [

        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () {
            if (value > 0) {
              onChanged(value - 1);
            }
          },
        ),

        Text(
          value.toString(),
          style: const TextStyle(fontSize: 18),
        ),

        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            onChanged(value + 1);
          },
        ),

      ],
    );
  }
}