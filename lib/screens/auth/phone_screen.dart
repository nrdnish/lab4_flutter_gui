import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../base/res/styles/app_styles.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _phone = TextEditingController(text: '+60');
  final _code = TextEditingController();
  String? _verificationId;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _signIn(AuthCredential credential) async {
    try {
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Sign-in failed');
    }
  }

  Future<void> _sendCode() async {
    setState(() => _loading = true);
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: _phone.text.replaceAll(' ', ''),
      verificationCompleted: _signIn,
      verificationFailed: (e) => _showError(e.message ?? 'Verification failed'),
      codeSent: (id, _) {
        if (!mounted) return;
        setState(() {
          _verificationId = id;
          _loading = false;
        });
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<void> _verify() async {
    setState(() => _loading = true);
    await _signIn(PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: _code.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final codeSent = _verificationId != null;
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: const Text('Phone Sign In'),
        backgroundColor: AppStyles.bgColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: codeSent ? _code : _phone,
              key: ValueKey(codeSent),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: codeSent ? 'OTP code' : 'Phone number',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: codeSent ? _verify : _sendCode,
              child: Text(codeSent ? 'Verify' : 'Send Code'),
            ),
          ],
        ),
      ),
    );
  }
}