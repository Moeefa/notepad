import 'package:flutter/material.dart';

class AudioMessage extends StatelessWidget {
  final String duration;

  const AudioMessage({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 12,
          backgroundColor: Colors.grey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 16,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 20,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 2),
                  itemBuilder: (context, index) {
                    final height = [4.0, 6.0, 8.0, 10.0, 12.0, 8.0, 6.0, 4.0];
                    return Container(
                      width: 2,
                      height: height[index % height.length],
                      color: Colors.grey[300],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          duration,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.play_arrow, size: 16),
      ],
    );
  }
}
