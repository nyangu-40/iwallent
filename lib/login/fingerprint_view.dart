import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_status_bar.dart';
import '../home/home_page.dart';

class FingerprintView extends StatefulWidget {
  const FingerprintView({super.key});

  @override
  State<FingerprintView> createState() => _FingerprintViewState();
}

class _FingerprintViewState extends State<FingerprintView> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    // Delay slightly to ensure transition finishes before system dialog pops up
    Future.delayed(const Duration(milliseconds: 500), () {
      _authenticate();
    });
  }

  Future<void> _authenticate() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool isDeviceSupported = await auth.isDeviceSupported();

      if (canAuthenticateWithBiometrics && isDeviceSupported) {
        bool authenticated = await auth.authenticate(
          localizedReason: 'Scan your fingerprint to unlock your wallet',
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
            useErrorDialogs: true,
          ),
        );

        if (authenticated) {
          _fetchUserAndNavigate();
        }
      } else {
        _showError("Biometrics not available on this device");
      }
    } catch (e) {
      debugPrint("Auth Error: $e");
    }
  }

  // Once fingerprint matches, we get the data from Firestore
  Future<void> _fetchUserAndNavigate() async {
    setState(() => _isAuthenticating = true);
    try {
      // For fingerprint, we typically use a saved phone number from local storage.
      // For this example, we'll fetch a test user.
      // You should replace '0999000000' with the actual user's saved phone.
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('0999000000')
          .get();

      if (doc.exists) {
        var userData = doc.data() as Map<String, dynamic>;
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
      }
    } catch (e) {
      _showError("Database error: $e");
    } finally {
      setState(() => _isAuthenticating = false);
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
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          const AppStatusBar(isSpeaking: false, isListening: false),
          Expanded(
            child: _isAuthenticating
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Login with fingerprint",
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      const SizedBox(height: 60),
                      GestureDetector(
                        onTap: _authenticate,
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.fingerprint,
                            size: 80,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "Touch the fingerprint sensor",
                        style: TextStyle(fontSize: 14, color: Colors.black45),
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
                color: Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.volume_up, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
