import 'package:flutter/material.dart';

class VoiceIndicator extends StatelessWidget {
  final bool isListening;
  const VoiceIndicator({super.key, required this.isListening});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor:
                isListening ? Colors.blue.withOpacity(0.2) : Colors.grey[200],
            child: Icon(
              Icons.mic,
              size: 40,
              color: isListening ? Colors.blue : Colors.black54,
            ),
          ),
          if (isListening)
            const Text("Listening...",
                style: TextStyle(fontSize: 12, color: Colors.blue)),
        ],
      ),
    );
  }
}
