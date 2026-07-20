import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../models/subscription.dart';
import '../services/firestore_service.dart';

class FinanceProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  String? _userId;
  List<Expense> _expenses = [];
  List<Subscription> _subscriptions = [];
  double _monthlyBudget = 0;

  StreamSubscription? _expenseSub;
  StreamSubscription? _subscriptionSub;
  StreamSubscription? _budgetSub;

  List<Expense> get allExpenses => _expenses;
  List<Subscription> get allSubscriptions => _subscriptions;
  double get monthlyBudget => _monthlyBudget;
  double get totalExpenses =>
      _expenses.fold(0, (sum, e) => sum + e.amount);
  double get totalMonthlySpend => _subscriptions
      .where((s) => s.isActive)
      .fold(0, (sum, s) => sum + s.price);

  void updateUser(String userId) {
    if (_userId == userId) return;
    _userId = userId;
    _cancelSubscriptions();
    if (userId.isNotEmpty) {
      _listenToExpenses();
      _listenToSubscriptions();
      _listenToBudget();
    } else {
      _expenses = [];
      _subscriptions = [];
      _monthlyBudget = 0;
      notifyListeners();
    }
  }

  void _listenToExpenses() {
    _expenseSub = _firestoreService
        .expensesStream(_userId!)
        .listen((expenses) {
      _expenses = expenses;
      notifyListeners();
    });
  }

  void _listenToSubscriptions() {
    _subscriptionSub = _firestoreService
        .subscriptionsStream(_userId!)
        .listen((subs) {
      _subscriptions = subs;
      notifyListeners();
    });
  }

  void _listenToBudget() {
    _budgetSub = _firestoreService
        .budgetStream(_userId!)
        .listen((budget) {
      _monthlyBudget = budget;
      notifyListeners();
    });
  }

  void _cancelSubscriptions() {
    _expenseSub?.cancel();
    _subscriptionSub?.cancel();
    _budgetSub?.cancel();
  }

  // ─── Expense Functions ─────────────────────────────
  Future<void> addExpense(Expense expense) async {
    if (_userId == null) return;
    await _firestoreService.addExpense(_userId!, expense);
  }

  Future<void> deleteExpense(Expense expense) async {
    if (_userId == null) return;
    await _firestoreService.deleteExpense(_userId!, expense.id);
  }

  // ─── Subscription Functions ────────────────────────
  Future<void> addSubscription(Subscription subscription) async {
    if (_userId == null) return;
    await _firestoreService.addSubscription(_userId!, subscription);
  }

  Future<void> deleteSubscription(Subscription subscription) async {
    if (_userId == null) return;
    await _firestoreService.deleteSubscription(_userId!, subscription.id);
  }

  Future<void> updateSubscription(Subscription subscription) async {
    if (_userId == null) return;
    await _firestoreService.updateSubscription(_userId!, subscription);
  }

  // Increments usage count for a subscription based on app launch
  Future<void> incrementUsageByPackage(String packageName) async {
    if (_userId == null) return;
    try {
      // Find sub by package name OR by common name (Spotify/ChatGPT)
      final subIndex = _subscriptions.indexWhere((s) {
        bool matchesPackage = s.packageName == packageName;
        bool matchesName = false;
        if (packageName == 'com.spotify.music') matchesName = s.name.toLowerCase().contains('spotify');
        if (packageName == 'com.openai.chatgpt') matchesName = s.name.toLowerCase().contains('chatgpt');
        return matchesPackage || matchesName;
      });

      if (subIndex != -1) {
        final sub = _subscriptions[subIndex];
        final updatedSub = sub.copyWith(timesUsed: sub.timesUsed + 1);
        await _firestoreService.updateSubscription(_userId!, updatedSub);
        debugPrint('Usage incremented for ${sub.name}');
      }
    } catch (e) {
      debugPrint('Error incrementing usage: $e');
    }
  }

  bool isSubscribedTo(String appNamePart) {
    return _subscriptions.any((s) => s.name.toLowerCase().contains(appNamePart.toLowerCase()));
  }

  // ─── Budget ────────────────────────────────────────
  Future<void> setBudget(double amount) async {
    if (_userId == null) return;
    await _firestoreService.saveBudget(_userId!, amount);
  }

  double getBudgetProgress() {
    if (_monthlyBudget <= 0) return 0;
    return (totalExpenses / _monthlyBudget).clamp(0.0, 1.0);
  }

  int getBudgetLevel() {
    if (_monthlyBudget <= 0) return 0;
    final percent = (totalExpenses / _monthlyBudget) * 100;
    if (percent >= 100) return 3;
    if (percent >= 80) return 2;
    return 1;
  }

  String getBudgetStatus() {
    if (_monthlyBudget <= 0) return 'No budget set';
    final remaining = _monthlyBudget - totalExpenses;
    final percent =
    ((totalExpenses / _monthlyBudget) * 100).toInt();
    if (remaining < 0) {
      return '🔴 OVER BUDGET by Rs. ${(-remaining).toStringAsFixed(0)}!';
    }
    if (percent >= 80) return '⚠️ WARNING! $percent% of budget used';
    return 'Rs. ${remaining.toStringAsFixed(0)} remaining of Rs. ${_monthlyBudget.toStringAsFixed(0)}';
  }

  // ─── Smart Features ────────────────────────────────
  String getClutterScore(int count) {
    if (count <= 3) return '🟢 LOW — Good digital hygiene!';
    if (count <= 6) return '🟡 MEDIUM — Consider reviewing';
    return '🔴 HIGH — Too many subscriptions!';
  }

  int getClutterLevel(int count) {
    if (count <= 3) return 1;
    if (count <= 6) return 2;
    return 3;
  }

  String getCostPerUse(double price, int timesUsed) {
    if (timesUsed <= 0) return 'No usage recorded';
    return 'Rs. ${(price / timesUsed).toStringAsFixed(2)} per use';
  }

  String getCancelSuggestion(Subscription sub) {
    if (sub.timesUsed == 0) {
      return '⚠️ Never used this month! Consider cancelling.';
    }
    if (sub.timesUsed <= 2 && sub.price >= 500) {
      return '⚠️ Low usage for Rs. ${sub.price.toStringAsFixed(0)}/month.';
    }
    if (sub.price >= 1000 && sub.timesUsed <= 3) {
      return '⚠️ Expensive with low usage.';
    }
    return '✅ Good value for money!';
  }

  // ─── Analytics ─────────────────────────────────────
  Map<String, double> getExpensesByCategory() {
    final Map<String, double> result = {};
    for (final expense in _expenses) {
      final cat = expense.category
          .replaceAll(RegExp(r'[^\w\s&]'), '')
          .trim();
      result[cat] = (result[cat] ?? 0) + expense.amount;
    }
    return result;
  }

  Map<String, double> getMonthlyTotals() {
    final Map<String, double> result = {};
    for (final expense in _expenses) {
      final month = expense.date.substring(0, 7);
      result[month] = (result[month] ?? 0) + expense.amount;
    }
    return result;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}