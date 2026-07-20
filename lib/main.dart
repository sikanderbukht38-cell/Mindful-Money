import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'providers/finance_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/expense_list_screen.dart';
import 'screens/add_subscription_screen.dart';
import 'screens/subscription_list_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/news_screen.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, FinanceProvider>(
          create: (_) => FinanceProvider(),
          update: (_, auth, finance) {
            finance!.updateUser(auth.userId);
            return finance;
          },
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MindfulMoneyApp(),
    ),
  );
}

class MindfulMoneyApp extends StatelessWidget {
  const MindfulMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'MindfulMoney',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeProvider.themeMode,
      home: authProvider.isLoggedIn
          ? const DashboardScreen()
          : const LoginScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignupScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/add_expense': (_) => const AddExpenseScreen(),
        '/expense_list': (_) => const ExpenseListScreen(),
        '/add_subscription': (_) => const AddSubscriptionScreen(),
        '/subscription_list': (_) => const SubscriptionListScreen(),
        '/analytics': (_) => const AnalyticsScreen(),
        '/news': (_) => const NewsScreen(),
      },
    );
  }
}