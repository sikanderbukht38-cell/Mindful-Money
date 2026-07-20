import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final LocalAuthentication _localAuth = LocalAuthentication();

  User? _user;
  bool _biometricsEnabled = false;
  bool _isLoading = false;
  String _error = '';

  // Additional Personal Info
  int _age = 0;
  String _country = '';
  String _status = 'Job'; // Default status

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get biometricsEnabled => _biometricsEnabled;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get userId => _user?.uid ?? '';
  String get userName => _user?.displayName ?? _user?.email?.split('@')[0] ?? 'User';
  String get userEmail => _user?.email ?? '';

  int get age => _age;
  String get country => _country;
  String get status => _status;

  AuthProvider() {
    _auth.authStateChanges().listen((user) {
      _user = user;
      if (user != null) {
        _loadPersonalInfo();
      }
      notifyListeners();
    });
    _loadBiometricPref();
  }

  Future<void> _loadBiometricPref() async {
    final prefs = await SharedPreferences.getInstance();
    _biometricsEnabled = prefs.getBool('biometrics_enabled') ?? false;
    notifyListeners();
  }

  Future<void> _loadPersonalInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _age = prefs.getInt('user_age') ?? 0;
    _country = prefs.getString('user_country') ?? '';
    _status = prefs.getString('user_status') ?? 'Job';
    notifyListeners();
  }

  // ─── Update Profile ───────────────────────────────
  Future<void> updateProfile({
    String? name,
    String? photoUrl,
    int? age,
    String? country,
    String? status,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (name != null) await _user?.updateDisplayName(name);
      if (photoUrl != null) await _user?.updatePhotoURL(photoUrl);
      
      if (age != null) {
        _age = age;
        await prefs.setInt('user_age', age);
      }
      if (country != null) {
        _country = country;
        await prefs.setString('user_country', country);
      }
      if (status != null) {
        _status = status;
        await prefs.setString('user_status', status);
      }

      await _user?.reload();
      _user = _auth.currentUser;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update profile: $e';
      notifyListeners();
    }
  }

  // ─── Google Login ─────────────────────────────────
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return false; // User cancelled the sign-in
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      // Successfully signed in. Personal info like name/photo is automatically
      // available in _auth.currentUser after credential sign-in.
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Google Sign-In failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Email/Password Login ─────────────────────────
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Signup ───────────────────────────────────────
  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await cred.user?.updateDisplayName(name.trim());
      await cred.user?.reload();
      _user = _auth.currentUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Logout ───────────────────────────────────────
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }

  // ─── Biometrics ───────────────────────────────────
  Future<bool> isBiometricAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to access MindfulMoney',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> toggleBiometrics(bool value) async {
    _biometricsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometrics_enabled', value);
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email already registered';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'invalid-email':
        return 'Invalid email address';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'invalid-credential':
        return 'Invalid email or password';
      default:
        return 'Something went wrong. Try again';
    }
  }
}
