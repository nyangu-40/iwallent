import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_status_bar.dart';
import '../home/home_page.dart';

class PassphraseView extends StatefulWidget {
  const PassphraseView({super.key});

  @override
  State<PassphraseView> createState() => _PassphraseViewState();
}

class _PassphraseViewState extends State<PassphraseView> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isVerifying = false;
  String _recognizedText = "";

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (val) {
          setState(() {
            _recognizedText = val.recognizedWords.toLowerCase();
          });

          // We trigger verification only when the speech engine stops
          // or identifies a final result to prevent constant DB calls.
          if (val.finalResult) {
            _verifyPassphraseInFirestore(_recognizedText);
          }
        },
      );
    }
  }

  // --- Firestore Passphrase Verification ---
  Future<void> _verifyPassphraseInFirestore(String spokenPhrase) async {
    setState(() {
      _isVerifying = true;
      _isListening = false;
    });

    try {
      // Replace '0999000000' with your logic to fetch the specific user
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('0999000000')
          .get();

      if (doc.exists) {
        var userData = doc.data() as Map<String, dynamic>;
        String secret = (userData['passphrase'] ?? "").toString().toLowerCase();

        if (spokenPhrase.contains(secret) && secret.isNotEmpty) {
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(
                userPhone: userData['phone'] ?? "",
                userName: userData['name'] ?? "User",
                balance: (userData['balance'] ?? 0.0).toDouble(),
              ),
            ),
            (route) => false,
          );
        } else {
          _showError("Incorrect phrase. Please try again.");
          _startListening(); // Restart listening for another attempt
        }
      }
    } catch (e) {
      _showError("Connection Error: $e");
    } finally {
      setState(() => _isVerifying = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
          onPressed: () {
            _speech.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          const AppStatusBar(isSpeaking: false, isListening: true),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Passphrase",
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
                const SizedBox(height: 60),

                // Microphone UI
                _isVerifying
                    ? const CircularProgressIndicator()
                    : Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color:
                              _isListening ? Colors.blue[50] : Colors.grey[100],
                          shape: BoxShape.circle,
                          boxShadow: [
                            if (_isListening)
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.2),
                                blurRadius: 20,
                                spreadRadius: 5,
                              )
                          ],
                        ),
                        child: Icon(
                          Icons.mic,
                          size: 60,
                          color: _isListening ? Colors.blue : Colors.black87,
                        ),
                      ),

                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    _recognizedText.isEmpty
                        ? "Say your secret phrase..."
                        : '"$_recognizedText"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.black54),
              onPressed: () {
                // Future TTS instructions could go here
              },
            ),
          ),
        ],
      ),
    );
  }
}
