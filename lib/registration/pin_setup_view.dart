import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class PinSetupView extends StatefulWidget {
  final Function(String) onComplete;

  const PinSetupView({super.key, required this.onComplete});

  @override
  State<PinSetupView> createState() => _PinSetupViewState();
}

class _PinSetupViewState extends State<PinSetupView> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  String _pin = "";
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _startVoicePinFlow();
  }

  // Hands-free initiation
  Future<void> _startVoicePinFlow() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speak(
        "Security PIN Setup. Please say your four digit PIN clearly, or use the large buttons on screen.");

    _tts.setCompletionHandler(() {
      _listenForPin();
    });
  }

  void _listenForPin() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            setState(() {
              _isListening = false;
              // Converts spoken words like "one two three four" to "1234"
              String processed =
                  result.recognizedWords.replaceAll(RegExp(r'\D'), '');
              if (processed.length == 4) {
                _pin = processed;
                _confirmPinVoice();
              } else if (processed.isNotEmpty) {
                _tts.speak(
                    "I heard $processed, which is not 4 digits. Please try again.");
                _listenForPin();
              }
            });
          }
        },
      );
    }
  }

  Future<void> _confirmPinVoice() async {
    await _tts.speak(
        "I heard ${_pin.split('').join(' ')}. Is this correct? Say Yes or No.");

    _tts.setCompletionHandler(() async {
      await _speech.initialize();
      _speech.listen(onResult: (result) {
        if (result.finalResult) {
          String choice = result.recognizedWords.toLowerCase();
          if (choice.contains("yes")) {
            _tts.speak(
                "PIN confirmed. Now, let's set up your security questions.");
            widget.onComplete(_pin);
          } else {
            setState(() => _pin = "");
            _tts.speak("Okay, please say your four digit PIN again.");
            _listenForPin();
          }
        }
      });
    });
  }

  // Keep your Manual Press logic for people who prefer tapping
  void _handlePress(String digit) async {
    if (_pin.length < 4) {
      HapticFeedback.heavyImpact();
      await _tts.speak(digit);
      setState(() => _pin += digit);
      if (_pin.length == 4) {
        _confirmPinVoice();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text("SET YOUR PIN",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2)),
            const SizedBox(height: 20),

            // Visual feedback (Dots)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 25,
                  height: 25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _pin.length > index
                        ? Colors.blueAccent
                        : Colors.grey[300],
                    border: Border.all(color: Colors.blueAccent, width: 2),
                  ),
                );
              }),
            ),

            const Spacer(),

            // Mic Indicator for Hands-Free mode
            if (_isListening)
              const Column(
                children: [
                  Icon(Icons.mic, color: Colors.red, size: 50),
                  Text("LISTENING...",
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold)),
                ],
              ),

            const Spacer(),

            // Large Keypad for Physical Tapping
            Expanded(
              flex: 5,
              child: GridView.count(
                crossAxisCount: 3,
                padding: const EdgeInsets.all(20),
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                children: [
                  ...["1", "2", "3", "4", "5", "6", "7", "8", "9"]
                      .map((d) => _buildKey(d)),
                  _buildKey("Clear", isAction: true),
                  _buildKey("0"),
                  _buildKey("Back", isAction: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKey(String label, {bool isAction = false}) {
    return GestureDetector(
      onTap: () {
        if (label == "Clear") {
          setState(() => _pin = "");
          _tts.speak("Cleared");
        } else if (label == "Back") {
          if (_pin.isNotEmpty) {
            setState(() => _pin = _pin.substring(0, _pin.length - 1));
            _tts.speak("Deleted");
          }
        } else {
          _handlePress(label);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isAction ? Colors.grey[200] : Colors.blueAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                fontSize: isAction ? 18 : 32,
                fontWeight: FontWeight.bold,
                color: isAction ? Colors.black87 : Colors.white)),
      ),
    );
  }
}
