import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import 'splash_screen.dart'; // To reuse HangerPainter

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_isLoading) return;
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } on FirebaseAuthException catch (e) {
        setState(() {
          _errorMessage = e.message ?? 'An error occurred during sign in.';
        });
      } catch (e) {
        setState(() {
          _errorMessage = 'An unexpected error occurred. Please try again.';
        });
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Widget _buildErrorBanner() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: MyStyleTheme.spacingUnit * 2),
      padding: const EdgeInsets.symmetric(
        horizontal: MyStyleTheme.spacingUnit * 2,
        vertical: MyStyleTheme.spacingUnit * 1.5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E8), // soft light red
        borderRadius: BorderRadius.circular(MyStyleTheme.buttonRadius),
        border: Border.all(color: const Color(0xFFF8B4B4), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFC81E1E), size: 20),
          const SizedBox(width: MyStyleTheme.spacingUnit * 1.5),
          Expanded(
            child: Text(
              _errorMessage!,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF9B1C1C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyStyleTheme.backgroundIvory,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: MyStyleTheme.screenPadding * 1.5),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: MyStyleTheme.spacingUnit * 6),
                
                // MyStyle Logo Symbol
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: MyStyleTheme.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: MyStyleTheme.textInk.withOpacity(0.03),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(32, 32),
                      painter: HangerPainter(MyStyleTheme.primaryPlum),
                    ),
                  ),
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 2),
                
                // Welcome Texts
                Text(
                  'Welcome Back',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: MyStyleTheme.textInk,
                  ),
                ),
                const SizedBox(height: MyStyleTheme.spacingUnit),
                Text(
                  'Sign in to access your digital wardrobe',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: MyStyleTheme.mutedSlate,
                  ),
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 4),

                // Error Banner
                _buildErrorBanner(),
                
                // Email Field
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(
                      'Email Address',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: MyStyleTheme.textInk,
                      ),
                    ),
                  ),
                ),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'hello@example.com',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Password Field
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(
                      'Password',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: MyStyleTheme.textInk,
                      ),
                    ),
                  ),
                ),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'Enter your password',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 1.5),

                // Forgot Password text placeholder
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password reset link sent to your email.'),
                          backgroundColor: MyStyleTheme.primaryPlum,
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Forgot Password?',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: MyStyleTheme.mutedSlate,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 4),

                // Primary Plum login button
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: MyStyleTheme.white,
                          ),
                        )
                      : const Text('Sign In'),
                ),
                
                const SizedBox(height: MyStyleTheme.spacingUnit * 3),

                // Create account option
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: MyStyleTheme.mutedSlate,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (!_isLoading) {
                          Navigator.of(context).pushNamed('/signup');
                        }
                      },
                      child: Text(
                        'Create account',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: MyStyleTheme.primaryPlum,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: MyStyleTheme.spacingUnit * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
