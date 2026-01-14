import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class RegistrationView extends StatefulWidget {
  final Function(String, String, String) onNext;
  const RegistrationView({super.key, required this.onNext});

  @override
  State<RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<RegistrationView> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  int _currentStep = 0;
  bool _isListening = false;
  bool _isConfirming = false; // New state to track if we are in Yes/No mode

  @override
  void initState() {
    super.initState();
    _initVoiceSystem();
  }

  void _initVoiceSystem() async {
    await _speech.initialize();
    // Standardizing TTS for better response
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5); // Slightly slower for clarity
    _askCurrentField();
  }

  Future<void> _speak(String text) async {
    // Force stop any current listening to prevent hardware conflicts
    if (_speech.isListening) await _speech.stop();
    await _tts.speak(text);
  }

  Future<void> _askCurrentField() async {
    String message = "";
    switch (_currentStep) {
      case 0:
        message = "Please spell your name, letter by letter.";
        break;
      case 1:
        message = "Please say your National ID number.";
        break;
      case 2:
        message = "Please say your nine digit phone number.";
        break;
    }

    await _speak(message);
    _tts.setCompletionHandler(() => _startListeningLoop());
  }

  void _startListeningLoop() async {
    if (!mounted) return;

    bool available = await _speech.initialize(
      onError: (val) => _handleVoiceError(),
      onStatus: (status) => debugPrint("Status: $status"),
    );

    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        listenFor: const Duration(seconds: 10), // Timeout if user is silent
        pauseFor: const Duration(seconds: 3), // Auto-stop after 3s of silence
        onResult: (result) {
          if (result.finalResult) {
            setState(() => _isListening = false);
            String input = result.recognizedWords.toLowerCase();

            if (_isConfirming) {
              _handleConfirmation(input);
            } else {
              _processFieldInput(input);
            }
          }
        },
      );
    }
  }

  void _processFieldInput(String input) {
    setState(() {
      if (_currentStep == 0) {
        // Name: Remove spaces and "space" words
        _nameController.text =
            input.replaceAll(' ', '').replaceAll('space', '').toUpperCase();
      } else if (_currentStep == 1) {
        // ID: Keep letters and numbers
        _idController.text = input.toUpperCase().replaceAll(' ', '');
      } else if (_currentStep == 2) {
        // Phone: Strictly digits
        _phoneController.text = input.replaceAll(RegExp(r'\D'), '');
      }
    });
    _askForConfirmation();
  }

  void _askForConfirmation() async {
    _isConfirming = true;
    String val = _currentStep == 0
        ? _nameController.text
        : _currentStep == 1
            ? _idController.text
            : _phoneController.text;

    // Split name letters for clearer verification
    String readable = _currentStep == 0 ? val.split('').join(' ') : val;
    await _speak("I heard $readable. Is this correct? Say Yes or No.");
    _tts.setCompletionHandler(() => _startListeningLoop());
  }

  void _handleConfirmation(String input) {
    _isConfirming = false;
    // Fuzzy matching: checking for intent rather than exact word
    bool isYes = input.contains("yes") ||
        input.contains("yeah") ||
        input.contains("correct") ||
        input.contains("true");
    bool isNo = input.contains("no") ||
        input.contains("wrong") ||
        input.contains("retry") ||
        input.contains("false");

    if (isYes) {
      _moveToNextStep();
    } else if (isNo) {
      _speak("Okay, let's try again.");
      _askCurrentField();
    } else {
      // If it heard something else, ask again
      _speak("I didn't catch that. Please say yes or no.");
      _tts.setCompletionHandler(() => _startListeningLoop());
    }
  }

  void _moveToNextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _askCurrentField();
    } else {
      _speak("All details saved. Moving to the next step.");
      widget.onNext(
          _nameController.text, _idController.text, _phoneController.text);
    }
  }

  void _handleVoiceError() {
    setState(() => _isListening = false);
    _speak("I'm having trouble hearing you. Tap the microphone to try again.");
  }

  @override
  Widget build(BuildContext context) {
    // Keep your existing build UI, it is very effective.
    // Ensure the Icon button uses _startListeningLoop() if the user taps it manually.
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: Text("Registration Step ${_currentStep + 1}"),
          backgroundColor: Colors.white,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            _buildDisplayField("NAME", _nameController.text, _currentStep == 0),
            _buildDisplayField(
                "NATIONAL ID", _idController.text, _currentStep == 1),
            _buildDisplayField(
                "PHONE NUMBER", _phoneController.text, _currentStep == 2),
            const Spacer(),
            _buildMicUI(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildMicUI() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _startListeningLoop(),
          child: CircleAvatar(
            radius: 45,
            backgroundColor:
                _isListening ? Colors.redAccent : Colors.blueAccent,
            child: Icon(_isListening ? Icons.mic : Icons.mic_none,
                color: Colors.white, size: 40),
          ),
        ),
        const SizedBox(height: 10),
        Text(_isListening ? "LISTENING..." : "TAP TO SPEAK"),
      ],
    );
  }

  Widget _buildDisplayField(String label, String value, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isActive ? Colors.blue[50] : Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
            color: isActive ? Colors.blueAccent : Colors.grey[200]!, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey)),
              const SizedBox(height: 5),
              Text(value.isEmpty ? "..." : value,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2)),
            ],
          ),
          if (isActive)
            const Icon(Icons.record_voice_over, color: Colors.blueAccent),
        ],
      ),
    );
  }
}
