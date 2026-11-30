import 'package:ariston/home_page.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'sign_in_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => CreateAccountScreenState();
}

class CreateAccountScreenState extends State<CreateAccountScreen> {
  final authService = AuthService();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool isGoogleLoading = false;
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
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


  Future<void> handleGetStarted() async {
    final name = usernameController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || email.isEmpty || passwordController.text.isEmpty) {
      showMessage('Fill in all the fields');
      return;
    }
    if (name.length > 20) {
      showMessage('Username can be at most 20 characters');
      return;
    }
    if (passwordController.text != confirmPasswordController.text) {
      showMessage('Passwords do not match');
      return;
    }

    setState(() => isLoading = true);
    final result = await authService.registerUser(
      name: name,
      email: email,
      password: passwordController.text,
    );
    if (!mounted) return;
    setState(() => isLoading = false);

    if (result['success'] == true) {
      goHome();
    } else {
      showMessage(result['message'] ?? 'Could not create account');
    }
  }

  Future<void> handleGoogleSignUp() async {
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

  InputDecoration inputStyle(String hint, {Widget? suffix, String? helper}) {
    return InputDecoration(
      hintText: hint,
      helperText: helper,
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
    final gap = size.height < 650 ? 12.0 : 16.0;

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
                  SizedBox(height: gap + 12),
                  Text(
                    'Create Account',
                    style: TextStyle(fontSize: small ? 22 : 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Begin your journey to academic excellence.',
                    style: TextStyle(fontSize: 14, color: Color(0xFF5A6178)),
                  ),
                  SizedBox(height: gap + 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: isGoogleLoading ? null : handleGoogleSignUp,
                      icon: isGoogleLoading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.g_mobiledata, size: 30, color: Colors.black),
                      label: Text(
                        isGoogleLoading ? 'Signing up...' : 'Sign up with Google',
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE4E7F0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: gap + 4),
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
                  SizedBox(height: gap + 4),
                  const Text('Username', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: usernameController,
                    maxLength: 20,
                    decoration: inputStyle('Choose a username', helper: 'maximum of 15-20 characters').copyWith(counterText: ''),
                  ),
                  SizedBox(height: gap - 6),
                  const Text('Email', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: inputStyle('you@example.com'),
                  ),
                  SizedBox(height: gap),
                  const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: inputStyle(
                      'Create a password',
                      suffix: IconButton(
                        icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => hidePassword = !hidePassword),
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  const Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: hideConfirmPassword,
                    decoration: inputStyle(
                      'Re-enter your password',
                      suffix: IconButton(
                        icon: Icon(hideConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword),
                      ),
                    ),
                  ),
                  SizedBox(height: gap + 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : handleGetStarted,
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
                          : const Text('Get Started', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  SizedBox(height: gap),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text('Already have an account? ', style: TextStyle(fontSize: 13, color: Color(0xFF5A6178))),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const SignInScreen()),
                          ),
                          child: const Text(
                            'Sign In',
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