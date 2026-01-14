import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SecurityQuestionsView extends StatefulWidget {
  final Function(Map<String, String>) onComplete;

  const SecurityQuestionsView({super.key, required this.onComplete});

  @override
  State<SecurityQuestionsView> createState() => _SecurityQuestionsViewState();
}

class _SecurityQuestionsViewState extends State<SecurityQuestionsView> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  final List<String> _questions = [
    "What is your favorite color?",
    "What is the name of your home village?",
    "What was the name of your first school?"
  ];

  final Map<String, String> _answers = {};
  int _currentQuestionIndex = 0;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _startQAProcess();
  }

  Future<void> _startQAProcess() async {
    await Future.delayed(const Duration(milliseconds: 800));
    _askQuestion();
  }

  Future<void> _askQuestion() async {
    String question = _questions[_currentQuestionIndex];
    await _tts.speak("Question number ${_currentQuestionIndex + 1}: $question");

    _tts.setCompletionHandler(() {
      _listenForAnswer();
    });
  }

  void _listenForAnswer() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            setState(() {
              _isListening = false;
              String answer = result.recognizedWords;
              _confirmAnswer(answer);
            });
          }
        },
      );
    }
  }

  Future<void> _confirmAnswer(String answer) async {
    await _tts.speak("I heard $answer. Is this correct? Say Yes or No.");

    _tts.setCompletionHandler(() async {
      await _speech.initialize();
      _speech.listen(onResult: (result) {
        if (result.finalResult) {
          String choice = result.recognizedWords.toLowerCase();
          if (choice.contains("yes")) {
            _answers[_questions[_currentQuestionIndex]] = answer;
            _nextStep();
          } else {
            _tts.speak("Let's try that question again.");
            _askQuestion();
          }
        }
      });
    });
  }

  void _nextStep() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _askQuestion();
    } else {
      _tts.speak("Security questions complete. Finalizing your registration.");
      widget.onComplete(_answers);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Security Questions"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.security,
              size: 80,
              color: Colors.blueAccent.withOpacity(0.5),
            ),
            const SizedBox(height: 30),
            Text(
              "Question ${_currentQuestionIndex + 1} of 3",
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Text(
              _questions[_currentQuestionIndex],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            // Large visual mic indicator
            CircleAvatar(
              radius: 50,
              backgroundColor: _isListening ? Colors.red : Colors.blueAccent,
              child: Icon(
                _isListening ? Icons.mic : Icons.volume_up,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _isListening ? "LISTENING..." : "SPEAKING...",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
