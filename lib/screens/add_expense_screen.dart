import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/expense.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _category = '';

  final List<Map<String, String>> _categories = [
    {'emoji': '🍔', 'label': 'Food & Dining'},
    {'emoji': '🚗', 'label': 'Transport'},
    {'emoji': '🛍️', 'label': 'Shopping'},
    {'emoji': '💊', 'label': 'Health'},
    {'emoji': '📚', 'label': 'Education'},
    {'emoji': '🎬', 'label': 'Entertainment'},
    {'emoji': '💡', 'label': 'Bills & Utilities'},
    {'emoji': '🏠', 'label': 'Rent'},
    {'emoji': '✈️', 'label': 'Travel'},
    {'emoji': '💪', 'label': 'Gym & Fitness'},
    {'emoji': '💰', 'label': 'Other'},
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                Text('Add Expense',
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isDark
                      ? []
                      : [
                    BoxShadow(
                        color:
                        Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expense Details',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleCtrl,
                      style:
                      GoogleFonts.poppins(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Title',
                        labelStyle: GoogleFonts.poppins(
                            color: subTextColor),
                        filled: true,
                        fillColor: variantColor,
                        border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: primaryRed, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          BorderSide(color: borderColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      style:
                      GoogleFonts.poppins(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Amount (Rs.)',
                        labelStyle: GoogleFonts.poppins(
                            color: subTextColor),
                        filled: true,
                        fillColor: variantColor,
                        border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: primaryRed, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          BorderSide(color: borderColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Select Category',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: subTextColor)),
                    const SizedBox(height: 10),
                    GridView.count(
                      shrinkWrap: true,
                      physics:
                      const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.2,
                      children: _categories.map((cat) {
                        final value =
                            '${cat['emoji']} ${cat['label']}';
                        final isSelected = _category == value;
                        return GestureDetector(
                          onTap: () => setState(
                                  () => _category = value),
                          child: AnimatedContainer(
                            duration:
                            const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryRed
                                  : variantColor,
                              borderRadius:
                              BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? primaryRed
                                    : borderColor,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${cat['emoji']} ${cat['label']}',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : textColor,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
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
                        onPressed: () async {
                          final amount = double.tryParse(
                              _amountCtrl.text) ??
                              0;
                          if (_titleCtrl.text.isNotEmpty &&
                              amount > 0 &&
                              _category.isNotEmpty) {
                            await context
                                .read<FinanceProvider>()
                                .addExpense(
                              Expense(
                                title: _titleCtrl.text.trim(),
                                amount: amount,
                                category: _category,
                                date: DateTime.now()
                                    .toString()
                                    .substring(0, 10),
                              ),
                            );
                            if (mounted) Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(
                              content: Text(
                                  'Please fill all fields and select a category',
                                  style: GoogleFonts.poppins()),
                              backgroundColor: primaryRed,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12)),
                            ));
                          }
                        },
                        child: Text('Save Expense',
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
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}