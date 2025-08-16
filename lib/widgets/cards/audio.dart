import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/audio_message.dart';

class AudioCard extends StatelessWidget {
  const AudioCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black.withOpacity(0.02)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12.0),
        child: Column(
          children: [
            AudioMessage(duration: '01:09'),
            SizedBox(height: 12),
            AudioMessage(duration: '00:36'),
          ],
        ),
      ),
    );
  }
}
