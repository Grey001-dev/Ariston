import 'package:ariston/home_page.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'sign_in_screen.dart';
import 'package:ariston/session.dart';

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

  void goHome(String username) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => HomeScreen(username: username,)),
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
      Session.token = result['token'];
      goHome(result['username'] ?? name);
    } else {
      showMessage(result['message'] ?? 'Could not create account');
    }
  }

  InputDecoration inputStyle(String label, {Widget? suffix, Widget? helper}) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 14),
      floatingLabelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 14),
      suffixIcon: suffix,
      helper: helper,
      counterText: '',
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
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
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
                          'Create Account',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: small ? 24 : 28, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Begin your journey to academic excellence.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Color(0xFF5A6178)),
                        ),
                        const SizedBox(height: 32),
                        TextField(
                          controller: usernameController,
                          maxLength: 20,
                          decoration: inputStyle(
                            'Username',
                            helper: const Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'maximum of 15-20 characters',
                                style: TextStyle(fontSize: 9, color: Color(0xFF5A6178)),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: gap - 8),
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
                        SizedBox(height: gap),
                        TextField(
                          controller: confirmPasswordController,
                          obscureText: hideConfirmPassword,
                          decoration: inputStyle(
                            'Confirm Password',
                            suffix: IconButton(
                              icon: Icon(
                                hideConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 20,
                                color: const Color(0xFF5A6178),
                              ),
                              onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword),
                            ),
                          ),
                        ),
                        SizedBox(height: gap + 12),                        
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : handleGetStarted,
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
                                : const Text('Get Started', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text('Already have an account? ', style: TextStyle(fontSize: 12, color: Color(0xFF5A6178))),
                              GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                                ),
                                child: const Text(
                                  'Sign In',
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
          ],
        ),
      ),
    );
  }
}