import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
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

    return Scaffold(
      backgroundColor: isDark ? bgDark : bgLight,
      body: Stack(
        children: [
          Container(
            height: 280,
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
                children: [
                  const SizedBox(height: 32),
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20)
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                          Container(color: Colors.white24, child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 40)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('MindfulMoney',
                      style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  Text('Track. Save. Thrive.',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 32),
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
                        Text('Welcome Back',
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: textColor)),
                        Text('Login to your account',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: subTextColor)),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: GoogleFonts.poppins(
                                color: subTextColor),
                            filled: true,
                            fillColor: variantColor,
                            prefixIcon: Icon(Icons.email_outlined,
                                color: subTextColor, size: 20),
                            border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: primaryRed, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                              borderSide:
                              BorderSide(color: borderColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          style:
                          GoogleFonts.poppins(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: GoogleFonts.poppins(
                                color: subTextColor),
                            filled: true,
                            fillColor: variantColor,
                            prefixIcon: Icon(Icons.lock_outlined,
                                color: subTextColor, size: 20),
                            suffixIcon: IconButton(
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
                            border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                  color: primaryRed, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                              borderSide:
                              BorderSide(color: borderColor),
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
                              final success =
                              await auth.login(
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
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text('Login',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // ─── Login with Google (Email on phone) ───
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textColor,
                              side: BorderSide(color: borderColor),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: Image.network('https://www.google.com/favicon.ico', height: 18),
                            label: Text('Login with Email',
                                style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
                            onPressed: auth.isLoading ? null : () async {
                              final success = await auth.loginWithGoogle();
                              if (success && mounted) {
                                Navigator.pushReplacementNamed(context, '/dashboard');
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Biometric login button
                        FutureBuilder<bool>(
                          future: auth.isBiometricAvailable(),
                          builder: (context, snap) {
                            if (snap.data == true &&
                                auth.biometricsEnabled) {
                              return Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: OutlinedButton.icon(
                                      style:
                                      OutlinedButton.styleFrom(
                                        foregroundColor: primaryRed,
                                        side: const BorderSide(
                                            color: primaryRed),
                                        shape:
                                        RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius
                                                .circular(
                                                14)),
                                      ),
                                      icon: const Icon(
                                          Icons.fingerprint),
                                      label: Text(
                                          'Login with Biometrics',
                                          style: GoogleFonts.poppins(
                                              fontSize: 15,
                                              fontWeight:
                                              FontWeight.w600)),
                                      onPressed: () async {
                                        final success = await auth
                                            .authenticateWithBiometrics();
                                        if (success && mounted) {
                                          Navigator
                                              .pushReplacementNamed(
                                              context,
                                              '/dashboard');
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              );
                            }
                            return const SizedBox();
                          },
                        ),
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
                            onPressed: () {
                              auth.clearError();
                              Navigator.pushNamed(
                                  context, '/signup');
                            },
                            child: Text('Create Account',
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => context
                        .read<ThemeProvider>()
                        .toggleTheme(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? surfaceVariant : softGray,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDark
                                ? Icons.light_mode
                                : Icons.dark_mode,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDark ? 'Light Mode' : 'Dark Mode',
                            style: GoogleFonts.poppins(
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1A1A1A),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('MindfulMoney v2.0',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: subTextColor)),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
