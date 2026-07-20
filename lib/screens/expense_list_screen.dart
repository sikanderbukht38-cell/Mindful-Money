import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  String _getEmoji(String category) {
    if (category.contains('Food')) return '🍔';
    if (category.contains('Transport')) return '🚗';
    if (category.contains('Shopping')) return '🛍️';
    if (category.contains('Health')) return '💊';
    if (category.contains('Education')) return '📚';
    if (category.contains('Entertainment')) return '🎬';
    if (category.contains('Bills')) return '💡';
    if (category.contains('Rent')) return '🏠';
    if (category.contains('Travel')) return '✈️';
    if (category.contains('Gym')) return '💪';
    return '💰';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinanceProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final expenses = p.allExpenses;
    final textColor =
    isDark ? Colors.white : const Color(0xFF111111);
    final subTextColor =
    isDark ? const Color(0xFFAAAAAA) : const Color(0xFF888888);
    final cardColor = isDark ? surfaceDark : surfaceLight;
    final mutedColor =
    isDark ? const Color(0xFF777777) : const Color(0xFFAAAAAA);

    return Scaffold(
      backgroundColor: isDark ? bgDark : bgLight,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [darkRed, primaryRed],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(8, 48, 24, 20),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Expenses',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text('${expenses.length} transactions',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: expenses.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💸',
                      style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('No expenses yet!',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor)),
                  Text(
                      'Add your first expense from dashboard',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: subTextColor)),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              itemCount: expenses.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark
                        ? []
                        : [
                      BoxShadow(
                          color: Colors.black
                              .withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: primaryRed.withOpacity(0.08),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                            _getEmoji(expense.category),
                            style: const TextStyle(
                                fontSize: 22)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(expense.title,
                                style: GoogleFonts.poppins(
                                    fontWeight:
                                    FontWeight.w600,
                                    fontSize: 14,
                                    color: textColor)),
                            Text(expense.category,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: subTextColor)),
                            Text(expense.date,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: mutedColor)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rs. ${expense.amount.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: primaryRed),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () =>
                                p.deleteExpense(expense),
                            child: Icon(
                                Icons.delete_outline,
                                color: mutedColor,
                                size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}