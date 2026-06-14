import 'package:flutter/material.dart';

class RevenueFilter extends StatelessWidget {
  const RevenueFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'today', label: Text('Heute')),
          ButtonSegment(value: 'week', label: Text('Woche')),
          ButtonSegment(value: 'all', label: Text('Alle')),
        ],
        selected: const {'today'},
        onSelectionChanged: (_) {},
      ),
    );
  }
}
