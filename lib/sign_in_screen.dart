import 'package:ariston/home_page.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'create_account_screen.dart';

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

  void goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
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
      goHome();
    } else {
      showMessage(result['message'] ?? 'Could not sign in');
    }
  }

  Future<void> handleGoogleSignIn() async {
    setState(() => isGoogleLoading = true);
    final result = await authService.signInWithGoogle();
    if (!mounted) return;
    setState(() => isGoogleLoading = false);

    if (result['success'] == true) {
      goHome();
    } else {
      showMessage(result['message'] ?? 'Google sign in failed');
    }
  }

  InputDecoration inputStyle(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF4F6FB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF003FB1), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final small = size.width < 360;
    final horizontal = (size.width * 0.07).clamp(20.0, 40.0);
    final gap = size.height < 650 ? 14.0 : 20.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ariston',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF003FB1)),
                  ),
                  SizedBox(height: gap + 8),
                  Text(
                    'Welcome Back',
                    style: TextStyle(fontSize: small ? 22 : 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Log in to continue your academic journey',
                    style: TextStyle(fontSize: 14, color: Color(0xFF5A6178)),
                  ),
                  SizedBox(height: gap + 4),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: isGoogleLoading ? null : handleGoogleSignIn,
                      icon: isGoogleLoading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.g_mobiledata, size: 30, color: Colors.black),
                      label: Text(
                        isGoogleLoading ? 'Signing in...' : 'Sign in with Google',
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE4E7F0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFE4E7F0))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFA7ABBD)),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFE4E7F0))),
                    ],
                  ),
                  SizedBox(height: gap),
                  const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: inputStyle('you@example.com'),
                  ),
                  SizedBox(height: gap - 4),
                  const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: inputStyle(
                      'Enter your password',
                      suffix: IconButton(
                        icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => hidePassword = !hidePassword),
                      ),
                    ),
                  ),
                  SizedBox(height: gap + 4),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : handleSignIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003FB1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  SizedBox(height: gap),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text('New to Ariston? ', style: TextStyle(fontSize: 13, color: Color(0xFF5A6178))),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const CreateAccountScreen()),
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(fontSize: 13, color: Color(0xFF003FB1), fontWeight: FontWeight.w700),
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