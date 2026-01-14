import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_status_bar.dart';
import '../home/home_page.dart';

class FaceIdView extends StatefulWidget {
  const FaceIdView({super.key});

  @override
  State<FaceIdView> createState() => _FaceIdViewState();
}

class _FaceIdViewState extends State<FaceIdView> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Auto-trigger face scan after a short delay
    Future.delayed(const Duration(milliseconds: 800), () {
      _authenticateFace();
    });
  }

  Future<void> _authenticateFace() async {
    try {
      bool authenticated = await auth.authenticate(
        localizedReason: 'Align your face with the camera to unlock',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated) {
        _fetchUserAndNavigate();
      }
    } catch (e) {
      debugPrint("Face ID Error: $e");
    }
  }

  // Fetch data from Firebase once Face ID is confirmed
  Future<void> _fetchUserAndNavigate() async {
    setState(() => _isProcessing = true);
    try {
      // Replace '0999000000' with your logic to get the locally saved user phone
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Failed: $e")),
      );
    } finally {
      setState(() => _isProcessing = false);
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
            child: _isProcessing
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Log in with Face ID",
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      const SizedBox(height: 50),

                      // Scanning Frame
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black12, width: 2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.face_retouching_natural_outlined,
                              size: 100,
                              color: Colors.black87,
                            ),
                            ..._buildScannerCorners(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),
                      const Text(
                        "Align your face with the camera.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.black45),
                      ),
                    ],
                  ),
          ),

          // Bottom volume icon
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: InkWell(
              onTap: _authenticateFace,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.volume_up, color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildScannerCorners() {
    return [
      Positioned(top: 20, left: 20, child: _corner(top: true, left: true)),
      Positioned(top: 20, right: 20, child: _corner(top: true, left: false)),
      Positioned(bottom: 20, left: 20, child: _corner(top: false, left: true)),
      Positioned(
          bottom: 20, right: 20, child: _corner(top: false, left: false)),
    ];
  }

  Widget _corner({required bool top, required bool left}) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(width: 3) : BorderSide.none,
          bottom: !top ? const BorderSide(width: 3) : BorderSide.none,
          left: left ? const BorderSide(width: 3) : BorderSide.none,
          right: !left ? const BorderSide(width: 3) : BorderSide.none,
        ),
      ),
    );
  }
}
