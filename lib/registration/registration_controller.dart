import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'registration_view.dart';
import 'pin_setup_view.dart';
import 'security_qa_view.dart';
import '../home/home_page.dart';

class RegistrationController extends StatefulWidget {
  const RegistrationController({super.key});

  @override
  State<RegistrationController> createState() => _RegistrationControllerState();
}

class _RegistrationControllerState extends State<RegistrationController> {
  final PageController _pageController = PageController();

  // Data storage for Firebase
  String fullName = "";
  String nationalId = "";
  String phoneNumber = "";
  String userPin = "";
  Map<String, String> securityAnswers = {};

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // Final step: Save to Firebase
  Future<void> _finalizeRegistration() async {
    try {
      // Show a loading spinner
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Save user to Firestore using Phone as the Document ID
      await FirebaseFirestore.instance
          .collection('users')
          .doc(phoneNumber)
          .set({
        'name': fullName,
        'nationalId': nationalId,
        'phone': phoneNumber,
        'pin': userPin,
        'securityQuestions': securityAnswers,
        'balance': 0.0, // Initializing balance to zero
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context); // Remove loading spinner

        // --- THE FIX: PASS ALL REQUIRED PARAMETERS ---
        // Since HomePage now requires phone, name, and balance, we provide them here.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              userPhone: phoneNumber,
              userName: fullName, // Now passing the name collected in Step 1
              balance: 0.0, // Initializing with the starting balance
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint("Firebase Error: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // STEP 1: Voice Identity
          RegistrationView(
            onNext: (name, id, phone) {
              setState(() {
                fullName = name;
                nationalId = id;
                phoneNumber = phone;
              });
              _nextPage();
            },
          ),

          // STEP 2: Hands-Free Voice PIN Setup
          PinSetupView(
            onComplete: (pin) {
              setState(() {
                userPin = pin;
              });
              _nextPage();
            },
          ),

          // STEP 3: Voice Security Questions
          SecurityQuestionsView(
            onComplete: (answers) {
              setState(() {
                securityAnswers = answers;
              });
              _finalizeRegistration();
            },
          ),
        ],
      ),
    );
  }
}
