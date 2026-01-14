import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'login/phone_voice_view.dart'; // Ensure this path is correct

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _statusText = "Initializing...";

  @override
  void initState() {
    super.initState();
    _announceAndListen();
  }

  // 1. Voice Announcement
  Future<void> _announceAndListen() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);

    String welcomeMsg =
        "Welcome to i-Wallet. To access your account, say Login. To create a new account, say Register.";

    setState(() => _statusText = "Announcing...");
    await _tts.speak(welcomeMsg);

    // Wait for the speech to finish before turning on the Mic
    _tts.setCompletionHandler(() {
      if (mounted) _startListening();
    });
  }

  // 2. Optimized Automatic Listening
  void _startListening() async {
    bool available = await _speech.initialize(
      onError: (val) => setState(() => _isListening = false),
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );

    if (available) {
      setState(() {
        _isListening = true;
        _statusText = "Listening for your command...";
      });

      _speech.listen(
        onResult: (result) {
          String command = result.recognizedWords.toLowerCase();

          // FAST RECOGNITION: Check for keywords even before the user stops talking
          if (command.contains("login") || command.contains("one")) {
            _stopAndNavigate(const PhoneVoiceView());
          } else if (command.contains("register") || command.contains("two")) {
            // Replace with your actual Register view if needed
            Navigator.pushNamed(context, '/register');
          }
        },
        partialResults: true, // This makes the app respond much faster
        listenMode: stt.ListenMode.confirmation,
      );
    }
  }

  // Helper to stop mic and move to next page
  void _stopAndNavigate(Widget destination) {
    _speech.stop();
    setState(() => _isListening = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("iwallet",
                  style: TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w300,
                      fontFamily: 'serif')),
              const SizedBox(height: 40),
              Icon(Icons.account_balance_wallet,
                  size: 140,
                  color: _isListening ? Colors.blueAccent : Colors.grey),
              const SizedBox(height: 50),

              Text(_statusText,
                  style: const TextStyle(
                      color: Colors.blueGrey, fontWeight: FontWeight.w500)),
              const SizedBox(height: 50),

              // Visual cues
              _buildChoice("1", "LOGIN",
                  isSelected: _statusText.contains("Login") || _isListening),
              const SizedBox(height: 20),
              _buildChoice("2", "REGISTER",
                  isSelected: _statusText.contains("Register")),

              const Spacer(),

              // Manual override button
              GestureDetector(
                onTap: _startListening,
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor:
                      _isListening ? Colors.redAccent : Colors.blueAccent,
                  child: Icon(_isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white, size: 35),
                ),
              ),
              const SizedBox(height: 10),
              const Text("TAP TO SPEAK",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoice(String num, String label, {bool isSelected = false}) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
            color: isSelected ? Colors.blueAccent : Colors.transparent),
      ),
      child: Row(
        children: [
          CircleAvatar(
              radius: 15,
              backgroundColor: Colors.black87,
              child: Text(num, style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 20),
          Text(label,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
