import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final textColor =
    isDark ? Colors.white : const Color(0xFF111111);
    final subTextColor =
    isDark ? const Color(0xFFAAAAAA) : const Color(0xFF888888);
    final cardColor = isDark ? surfaceDark : surfaceLight;
    final variantColor = isDark ? surfaceVariant : softGray;
    final borderColor =
    isDark ? const Color(0xFF3D3D3D) : const Color(0xFFDDDDDD);

    InputDecoration inputDeco(String label, IconData icon,
        {Widget? suffix}) =>
        InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: subTextColor),
          filled: true,
          fillColor: variantColor,
          prefixIcon: Icon(icon, color: subTextColor, size: 20),
          suffixIcon: suffix,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
            const BorderSide(color: primaryRed, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: borderColor),
          ),
        );

    return Scaffold(
      backgroundColor: isDark ? bgDark : bgLight,
      body: Stack(
        children: [
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [darkRed, primaryRed],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.white),
                      ),
                      Text('Create Account',
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Join MindfulMoney',
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: textColor)),
                        Text('Start tracking your finances today',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: subTextColor)),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _nameCtrl,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: inputDeco(
                              'Full Name', Icons.person_outline),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: inputDeco(
                              'Email', Icons.email_outlined),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: inputDeco(
                            'Password',
                            Icons.lock_outlined,
                            suffix: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: subTextColor,
                                size: 20,
                              ),
                              onPressed: () => setState(
                                      () => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: inputDeco(
                            'Confirm Password',
                            Icons.lock_outline,
                            suffix: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: subTextColor,
                                size: 20,
                              ),
                              onPressed: () => setState(() =>
                              _obscureConfirm =
                              !_obscureConfirm),
                            ),
                          ),
                        ),
                        if (auth.error.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: lightRed, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(auth.error,
                                    style: GoogleFonts.poppins(
                                        color: lightRed,
                                        fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryRed,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14)),
                            ),
                            onPressed: auth.isLoading
                                ? null
                                : () async {
                              if (_nameCtrl.text.isEmpty ||
                                  _emailCtrl.text.isEmpty ||
                                  _passCtrl.text.isEmpty ||
                                  _confirmCtrl.text.isEmpty) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(_snackBar(
                                    'Please fill all fields'));
                                return;
                              }
                              if (_passCtrl.text !=
                                  _confirmCtrl.text) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(_snackBar(
                                    'Passwords do not match!'));
                                return;
                              }
                              final success =
                              await auth.signUp(
                                  _nameCtrl.text,
                                  _emailCtrl.text,
                                  _passCtrl.text);
                              if (success && mounted) {
                                Navigator
                                    .pushReplacementNamed(
                                    context,
                                    '/dashboard');
                              }
                            },
                            child: auth.isLoading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : Text('Sign Up',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryRed,
                              side: const BorderSide(
                                  color: primaryRed),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14)),
                            ),
                            onPressed: () =>
                                Navigator.pop(context),
                            child: Text('Back to Login',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  SnackBar _snackBar(String msg) => SnackBar(
    content: Text(msg, style: GoogleFonts.poppins()),
    backgroundColor: primaryRed,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12)),
  );
}