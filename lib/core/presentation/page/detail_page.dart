import 'package:flutter/material.dart';

class DetailPage extends StatelessWidget {
  final String query;
  const DetailPage({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Details for: $query',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          SizedBox(height: 20),
          // Simulate some long content
          for (int i = 0; i < 50; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text('Item $i detail for $query'),
            ),
        ],
      ),
    );
  }
}
