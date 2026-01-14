import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'face_id_view.dart';
import 'fingerprint_view.dart';
import 'phone_voice_view.dart';
import 'pin_hybrid_view.dart';
import 'security_qa_view.dart';

class LoginController extends StatefulWidget {
  const LoginController({super.key}); // Keep const here is fine

  @override
  State<LoginController> createState() => _LoginControllerState();
}

class _LoginControllerState extends State<LoginController> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _recognizedWords = 'Say "Login" or a number';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    // Optional: Start listening automatically when entering the menu
    // _listen();
  }

  void _handleNavigation(String command) {
    String input = command.toLowerCase();

    // FAST REDIRECTS
    if (input.contains("login") ||
        input.contains("3") ||
        input.contains("voice")) {
      _stopAndNavigate(const PhoneVoiceView());
    } else if (input.contains("1") || input.contains("fingerprint")) {
      _stopAndNavigate(const FingerprintView());
    } else if (input.contains("2") || input.contains("face")) {
      _stopAndNavigate(const FaceIdView());
    } else if (input.contains("4") || input.contains("pin")) {
      _stopAndNavigate(const PinHybridView());
    } else if (input.contains("5") || input.contains("security")) {
      _stopAndNavigate(const SecurityQAView());
    }
  }

  void _stopAndNavigate(Widget page) {
    _speech.stop();
    setState(() => _isListening = false);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onError: (val) => setState(() => _isListening = false),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _recognizedWords = val.recognizedWords;

              // IMMEDIATE RECOGNITION (Partial Results)
              String words = _recognizedWords.toLowerCase();
              if (words.contains("login") ||
                  words.contains("3") ||
                  words.contains("fingerprint") ||
                  words.contains("1")) {
                _handleNavigation(words);
              }
            });
          },
          partialResults: true,
          listenMode: stt.ListenMode.confirmation, // Faster for short commands
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("LOGIN OPTIONS",
            style:
                TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildMenuTile("1", "Fingerprint", Icons.fingerprint, Colors.orange),
          _buildMenuTile("2", "Face Unlock", Icons.face, Colors.purple),
          _buildMenuTile("3", "Voice Login", Icons.mic_none, Colors.blue),
          _buildMenuTile("4", "PIN", Icons.lock_outline, Colors.green),
          _buildMenuTile(
              "5", "Security Question", Icons.help_outline, Colors.teal),
          const Spacer(),

          // Feedback Area
          Container(
            padding: const EdgeInsets.all(20),
            child: Text(_recognizedWords,
                style: TextStyle(
                    color: _isListening ? Colors.blue : Colors.grey,
                    fontSize: 16)),
          ),

          GestureDetector(
            onTap: _listen,
            child: CircleAvatar(
              radius: 35,
              backgroundColor:
                  _isListening ? Colors.red.shade100 : Colors.blue.shade50,
              child: Icon(_isListening ? Icons.mic : Icons.mic_none,
                  color: _isListening ? Colors.red : Colors.blueAccent),
            ),
          ),
          const SizedBox(height: 10),
          Text(_isListening ? "LISTENING..." : "TAP MIC TO SELECT",
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
      String number, String title, IconData icon, Color color) {
    return ListTile(
      leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Text(number, style: TextStyle(color: color))),
      title: Text(title),
      trailing: Icon(icon, color: color),
      onTap: () => _handleNavigation(number),
    );
  }
}
