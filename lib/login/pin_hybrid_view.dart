import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_status_bar.dart';
import '../home/home_page.dart';

class PinHybridView extends StatefulWidget {
  const PinHybridView({super.key});

  @override
  State<PinHybridView> createState() => _PinHybridViewState();
}

class _PinHybridViewState extends State<PinHybridView> {
  int _currentCount = 0;
  String _confirmedPin = "";
  final int _maxPinLength = 4;
  bool _isVerifying = false;

  // --- Firestore PIN Verification ---
  Future<void> _verifyPinAndLogin() async {
    setState(() => _isVerifying = true);
    try {
      // In a real app, '0999000000' would be retrieved from local storage (SharedPreferences)
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('0999000000')
          .get();

      if (doc.exists) {
        var userData = doc.data() as Map<String, dynamic>;

        if (userData['pin'] == _confirmedPin) {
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
          _showError("Incorrect PIN. Please try again.");
          setState(() => _confirmedPin = ""); // Reset PIN on failure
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

  void _incrementCount() {
    setState(() {
      if (_currentCount < 9) {
        _currentCount++;
      } else {
        _currentCount = 0;
      }
    });
  }

  void _confirmDigit() {
    if (_confirmedPin.length < _maxPinLength) {
      setState(() {
        _confirmedPin += _currentCount.toString();
        _currentCount = 0;
      });
    }

    if (_confirmedPin.length == _maxPinLength) {
      _verifyPinAndLogin();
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
      body: Column(
        children: [
          const AppStatusBar(isSpeaking: false, isListening: false),
          Expanded(
            child: _isVerifying
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Login with PIN",
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      const SizedBox(height: 30),

                      // PIN Digit Slots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_maxPinLength, (index) {
                          String digit = "";
                          if (index < _confirmedPin.length)
                            digit = "*"; // Hide for security
                          return _buildDigitBox(digit);
                        }),
                      ),

                      const SizedBox(height: 40),

                      // Large Tap Area
                      GestureDetector(
                        onTap: _incrementCount,
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "$_currentCount",
                            style: const TextStyle(
                              fontSize: 120,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text(
                        "TAP TO COUNT",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black45),
                      ),

                      const SizedBox(height: 40),

                      // NEXT Button
                      SizedBox(
                        width: 200,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _confirmDigit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text(
                            "NEXT",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          // Bottom Speaker Icon
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.grey[200], shape: BoxShape.circle),
              child: const Icon(Icons.volume_up, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitBox(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: 50,
      height: 60,
      decoration: BoxDecoration(
        color: text.isEmpty ? Colors.grey[100] : Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: text.isEmpty ? Colors.grey[300]! : Colors.blueAccent),
      ),
      alignment: Alignment.center,
      child: Text(text,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    );
  }
}
