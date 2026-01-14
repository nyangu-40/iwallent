import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../login/fingerprint_view.dart'; // Ensure this import points to your Fingerprint file

class HomePage extends StatefulWidget {
  final String userPhone;
  final String userName;
  final double balance;

  const HomePage({
    super.key,
    required this.userPhone,
    required this.userName,
    required this.balance,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final FlutterTts _tts = FlutterTts();
  DateTime? _pausedTime;

  @override
  void initState() {
    super.initState();
    // Register the observer to track app lifecycle (minimize/maximize)
    WidgetsBinding.instance.addObserver(this);
    _welcomeUser();
  }

  @override
  void dispose() {
    // Unregister observer when the widget is destroyed
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // --- LIFECYCLE MONITOR (THE SLEEP TIMER) ---
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // 1. Record the exact time the app was closed/minimized
      _pausedTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      // 2. When the user returns, check how long they were gone
      if (_pausedTime != null) {
        final durationAway = DateTime.now().difference(_pausedTime!);

        // 3. If away for more than 120 minutes (2 hours), force Fingerprint
        if (durationAway.inMinutes >= 120) {
          _lockAppWithBiometrics();
        }
      }
    }
  }

  void _lockAppWithBiometrics() {
    // Push the Fingerprint view on top of the Home Page
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FingerprintView()),
    );
  }

  Future<void> _welcomeUser() async {
    await _tts.speak(
        "Welcome back, ${widget.userName}. Your current balance is ${widget.balance} Kwacha. Tap an icon to choose an action.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text("HOME",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              // --- TOP PROFILE CARD ---
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10)
                  ],
                ),
                child: Column(
                  children: [
                    Text(widget.userName,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0xFFE8E4E1),
                      child: Icon(Icons.person, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    const Text("Balance",
                        style: TextStyle(fontSize: 16, color: Colors.grey)),
                    Text("MK ${widget.balance}",
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- ACTION GRID ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildActionItem(Icons.account_balance_wallet_outlined,
                            "Send Money", "1"),
                        _buildActionItem(Icons.atm_outlined, "Withdraw", "2"),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildActionItem(
                            Icons.phone_android_outlined, "Airtime", "3"),
                        _buildActionItem(
                            Icons.assignment_outlined, "History", "4"),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label, String number) {
    return InkWell(
      onTap: () => _tts.speak("Selected $label"),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.blueAccent),
            const SizedBox(height: 10),
            Text(label,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text(number,
                style: const TextStyle(
                    color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
