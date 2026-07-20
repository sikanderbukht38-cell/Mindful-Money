import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense.dart';
import '../models/subscription.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Expenses ─────────────────────────────────────
  CollectionReference _expensesRef(String uid) =>
      _db.collection('users').doc(uid).collection('expenses');

  CollectionReference _subscriptionsRef(String uid) =>
      _db.collection('users').doc(uid).collection('subscriptions');

  DocumentReference _settingsRef(String uid) =>
      _db.collection('users').doc(uid);

  // ─── Expense CRUD ──────────────────────────────────
  Future<void> addExpense(String uid, Expense expense) async {
    await _expensesRef(uid).doc(expense.id).set(expense.toJson());
  }

  Future<void> deleteExpense(String uid, String expenseId) async {
    await _expensesRef(uid).doc(expenseId).delete();
  }

  Stream<List<Expense>> expensesStream(String uid) {
    return _expensesRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) =>
        Expense.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  // ─── Subscription CRUD ────────────────────────────
  Future<void> addSubscription(
      String uid, Subscription subscription) async {
    await _subscriptionsRef(uid)
        .doc(subscription.id)
        .set(subscription.toJson());
  }

  Future<void> deleteSubscription(
      String uid, String subscriptionId) async {
    await _subscriptionsRef(uid).doc(subscriptionId).delete();
  }

  Future<void> updateSubscription(
      String uid, Subscription subscription) async {
    await _subscriptionsRef(uid)
        .doc(subscription.id)
        .update(subscription.toJson());
  }

  Stream<List<Subscription>> subscriptionsStream(String uid) {
    return _subscriptionsRef(uid).snapshots().map((snap) => snap.docs
        .map((doc) =>
        Subscription.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  // ─── Budget ───────────────────────────────────────
  Future<void> saveBudget(String uid, double budget) async {
    await _settingsRef(uid).set(
      {'monthlyBudget': budget},
      SetOptions(merge: true),
    );
  }

  Stream<double> budgetStream(String uid) {
    return _settingsRef(uid).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return (data['monthlyBudget'] ?? 0).toDouble();
      }
      return 0.0;
    });
  }
}