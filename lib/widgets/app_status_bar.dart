import 'package:flutter/material.dart';

class AppStatusBar extends StatelessWidget {
  final bool isSpeaking;
  final bool isListening;

  const AppStatusBar({
    super.key,
    this.isSpeaking = false,
    this.isListening = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      color: Colors.blueGrey[900],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Speaking Indicator
          Row(
            children: [
              Icon(
                Icons.volume_up,
                color: isSpeaking ? Colors.greenAccent : Colors.white24,
              ),
              const SizedBox(width: 8),
              Text(
                isSpeaking ? "APP IS SPEAKING" : "SILENT",
                style: TextStyle(
                  color: isSpeaking ? Colors.greenAccent : Colors.white24,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          // Listening Indicator
          Row(
            children: [
              Text(
                isListening ? "LISTENING..." : "MIC OFF",
                style: TextStyle(
                  color: isListening ? Colors.redAccent : Colors.white24,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.mic,
                color: isListening ? Colors.redAccent : Colors.white24,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
