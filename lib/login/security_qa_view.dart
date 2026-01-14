import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_status_bar.dart';
import '../home/home_page.dart';

class SecurityQAView extends StatefulWidget {
  const SecurityQAView({super.key});

  @override
  State<SecurityQAView> createState() => _SecurityQAViewState();
}

class _SecurityQAViewState extends State<SecurityQAView> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final TextEditingController _answerController = TextEditingController();

  bool _isListening = false;
  bool _isLoading = false;
  String _securityQuestion = "Loading question...";
  String _correctAnswer = "";
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _fetchSecurityData();
  }

  // --- Step 1: Fetch Question from Firestore ---
  Future<void> _fetchSecurityData() async {
    setState(() => _isLoading = true);
    try {
      // Replace with your logic to get the current user's phone number
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('0999000000')
          .get();

      if (doc.exists) {
        _userData = doc.data() as Map<String, dynamic>;
        setState(() {
          _securityQuestion =
              _userData?['security_question'] ?? "No question set.";
          _correctAnswer = _userData?['security_answer'] ?? "";
        });
      }
    } catch (e) {
      debugPrint("Firestore Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- Step 2: Verify Answer and Login ---
  void _verifyAndSubmit() {
    String userAnswer = _answerController.text.trim().toLowerCase();

    if (userAnswer == _correctAnswer.toLowerCase()) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(
            userPhone: _userData?['phone'] ?? "",
            userName: _userData?['name'] ?? "User",
            balance: (_userData?['balance'] ?? 0.0).toDouble(),
          ),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Incorrect answer. Please try again.")),
      );
    }
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            _answerController.text = val.recognizedWords;
            if (val.finalResult) _isListening = false;
          }),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black54),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const AppStatusBar(isSpeaking: false, isListening: true),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Security Question",
                            style:
                                TextStyle(fontSize: 18, color: Colors.black54)),
                        const SizedBox(height: 40),
                        Text(
                          _securityQuestion,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                        ),
                        const SizedBox(height: 40),
                        TextField(
                          controller: _answerController,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[100],
                            hintText: "Your answer...",
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 40),
                        GestureDetector(
                          onTap: _listen,
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: _isListening
                                ? Colors.red[50]
                                : Colors.grey[100],
                            child: Icon(Icons.mic,
                                size: 30,
                                color:
                                    _isListening ? Colors.red : Colors.black87),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                            _isListening ? "Listening..." : "Tap mic to speak"),
                        const SizedBox(height: 50),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _verifyAndSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30)),
                            ),
                            child: const Text("SUBMIT",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 18)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Footer Icon
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child:
                      Icon(Icons.volume_up, color: Colors.grey[300], size: 30),
                ),
              ],
            ),
    );
  }
}
