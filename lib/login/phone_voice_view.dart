import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../home/home_page.dart';

class PhoneVoiceView extends StatefulWidget {
  const PhoneVoiceView({super.key});

  @override
  State<PhoneVoiceView> createState() => _PhoneVoiceViewState();
}

class _PhoneVoiceViewState extends State<PhoneVoiceView> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _isListening = false;
  bool _isSearching = false;
  bool _awaitingConfirmation = false; // New state for the confirmation loop

  String _phoneNumber = "";
  String _vPin = "";
  String _userName = "";
  double _userBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _startVoiceFlow();
  }

  void _startVoiceFlow() async {
    await _speech.initialize();
    await _tts.setLanguage("en-US");
    await _tts.speak("Please say your nine digit phone number.");
    _tts.setCompletionHandler(() => _toggleListening());
  }

  // --- Step 1: Repeat number and ask for confirmation ---
  void _confirmPhoneNumber() async {
    setState(() => _isListening = false);
    _speech.stop();

    // Speak numbers individually for clarity (e.g., "0 7 7...")
    String spacedPhone = _phoneNumber.split('').join(' ');
    await _tts.speak(
        "I heard $spacedPhone. Is this correct? Say Yes to continue or No to try again.");

    _tts.setCompletionHandler(() {
      setState(() => _awaitingConfirmation = true);
      _toggleListening();
    });
  }

  // --- Step 2: Search Firebase (Now called after "Yes") ---
  Future<void> _findUserInFirebase(String phone) async {
    setState(() {
      _isSearching = true;
      _awaitingConfirmation = false;
    });

    try {
      DocumentSnapshot doc =
          await FirebaseFirestore.instance.collection('users').doc(phone).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _userName = data['name'] ?? "User";
          _userBalance = (data['balance'] ?? 0.0).toDouble();
          _isSearching = false;
        });
        await _tts.speak("Hello $_userName. Please say your four digit P I N.");
        _tts.setCompletionHandler(() => _toggleListening());
      } else {
        setState(() {
          _isSearching = false;
          _phoneNumber = "";
        });
        await _tts.speak(
            "User not found. Let's try again. Say your nine digit phone number.");
        _tts.setCompletionHandler(() => _toggleListening());
      }
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _verifyAndLogin() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_phoneNumber)
        .get();
    if (doc.exists && doc['pin'].toString() == _vPin) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (context) => HomePage(
                userPhone: _phoneNumber,
                userName: _userName,
                balance: _userBalance)),
        (route) => false,
      );
    } else {
      await _tts.speak("Incorrect P I N. Say your four digit P I N again.");
      setState(() => _vPin = "");
      _tts.setCompletionHandler(() => _toggleListening());
    }
  }

  void _toggleListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (val) {
          String words = val.recognizedWords.toLowerCase();

          setState(() {
            // Logic A: Confirmation Handling (Yes/No)
            if (_awaitingConfirmation) {
              if (words.contains("yes")) {
                _speech.stop();
                _findUserInFirebase(_phoneNumber);
              } else if (words.contains("no")) {
                _speech.stop();
                _phoneNumber = "";
                _awaitingConfirmation = false;
                _tts.speak(
                    "Okay. Please say your nine digit phone number again.");
                _tts.setCompletionHandler(() => _toggleListening());
              }
              return;
            }

            // Logic B: Capturing Digits
            String digits = words.replaceAll(RegExp(r'\D'), '');
            _processIncomingDigits(digits);

            // Trigger Confirmation after 9 digits
            if (_phoneNumber.length == 9 &&
                _userName.isEmpty &&
                !_awaitingConfirmation) {
              _confirmPhoneNumber();
            }

            // Trigger Login after 4 digit PIN
            if (_phoneNumber.length == 9 && _vPin.length == 4) {
              _speech.stop();
              _isListening = false;
              _verifyAndLogin();
            }
          });
        },
        partialResults: true,
      );
    }
  }

  void _processIncomingDigits(String digits) {
    if (_phoneNumber.length < 9) {
      _phoneNumber = digits.length > 9 ? digits.substring(0, 9) : digits;
    } else {
      // If phone is set, the next digits are the PIN
      String remaining = digits.replaceFirst(_phoneNumber, "");
      _vPin = remaining.length > 4 ? remaining.substring(0, 4) : remaining;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: const Text("Voice Login"),
          backgroundColor: Colors.white,
          elevation: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_userName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text("Welcome back, $_userName",
                    style: const TextStyle(
                        fontSize: 20,
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold)),
              ),
            _buildDigitRow("PHONE NUMBER", 9, _phoneNumber, true),
            const SizedBox(height: 40),
            _buildDigitRow(_phoneNumber.length < 9 ? "SAY PHONE" : "SAY PIN", 4,
                _vPin, false),
            const SizedBox(height: 60),
            _buildMicUI(),
          ],
        ),
      ),
    );
  }

  Widget _buildMicUI() {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: _isListening ? Colors.redAccent : Colors.blueAccent,
          child: Icon(_isListening ? Icons.stop : Icons.mic,
              color: Colors.white, size: 35),
        ),
        const SizedBox(height: 10),
        Text(
          _awaitingConfirmation
              ? "SAY YES OR NO"
              : (_isListening ? "LISTENING..." : "TAP TO START"),
          style: TextStyle(
              color: _isListening ? Colors.redAccent : Colors.blueAccent,
              fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDigitRow(String label, int length, String value, bool isPhone) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(length, (index) {
            String char =
                value.length > index ? (isPhone ? value[index] : "*") : "";
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 30,
              height: 40,
              decoration: BoxDecoration(
                color: char.isEmpty ? Colors.grey[100] : Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color:
                        char.isEmpty ? Colors.grey[300]! : Colors.blueAccent),
              ),
              alignment: Alignment.center,
              child: Text(char,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            );
          }),
        ),
      ],
    );
  }
}
