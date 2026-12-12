import 'package:ariston/home_page.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'create_account_screen.dart';
import 'package:ariston/session.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  final authService = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool isGoogleLoading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void goHome(String username) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => HomeScreen(username: username)),
      (route) => false,
    );
  }

  Future<void> handleSignIn() async {
    if (emailController.text.trim().isEmpty || passwordController.text.isEmpty) {
      showMessage('Enter your email and password');
      return;
    }
    setState(() => isLoading = true);
    final result = await authService.loginUser(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    if (!mounted) return;
    setState(() => isLoading = false);

    if (result['success'] == true) {
      Session.token = result['token'];
      goHome(result['username'] ?? 'Student');
    } else {
      showMessage(result['message'] ?? 'Could not sign in');
    }
  }

  Future<void> handleGoogleSignIn() async {
    debugPrint('1. Google button tapped.');
    setState(() => isGoogleLoading = true);
    final result = await authService.signInWithGoogle();
    debugPrint('2. Result: $result');
    if (!mounted) return;
    setState(() => isGoogleLoading = false);

    if (result['success'] == true) {
      debugPrint('3. Going to homepage');
      Session.token = result['token'];
      goHome(result['username'] ?? 'Student');
    } else {
      showMessage(result['message'] ?? 'Google sign in failed');
    }
  }

  InputDecoration inputStyle(String label, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 14),
      floatingLabelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 14),
      suffixIcon: suffix,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC4C8D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFC4C8D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF003FB1), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final small = size.width < 360;
    final horizontal = (size.width * 0.07).clamp(20.0, 40.0);
    final gap = size.height < 650 ? 20.0 : 26.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.school, color: Color(0xFF003FB1), size: 24),
                      SizedBox(width: 6),
                      Text(
                        'Ariston',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF003FB1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: small ? 24 : 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Log in to continue your academic journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF5A6178)),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isGoogleLoading ? null : handleGoogleSignIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003FB1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: isGoogleLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  child: Image.asset('assets/images/google_logo.png', height: 16, width: 16),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Sign in with Google',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFE4E7F0))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFA7ABBD)),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFE4E7F0))),
                    ],
                  ),
                  SizedBox(height: gap),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: inputStyle('Email'),
                  ),
                  SizedBox(height: gap),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: inputStyle(
                      'Password',
                      suffix: IconButton(
                        icon: Icon(
                          hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20,
                          color: const Color(0xFF5A6178),
                        ),
                        onPressed: () => setState(() => hidePassword = !hidePassword),
                      ),
                    ),
                  ),
                  SizedBox(height: gap + 8),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : handleSignIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003FB1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Sign In', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text('New to Ariston? ', style: TextStyle(fontSize: 12, color: Color(0xFF5A6178))),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const CreateAccountScreen()),
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(fontSize: 12, color: Color(0xFF003FB1), fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}