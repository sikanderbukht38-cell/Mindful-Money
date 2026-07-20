import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const List<Color> _chartColors = [
    Color(0xFFE53935),
    Color(0xFF7B1FA2),
    Color(0xFF1976D2),
    Color(0xFF00897B),
    Color(0xFFE65100),
    Color(0xFFF57F17),
    Color(0xFF558B2F),
    Color(0xFF00838F),
    Color(0xFFAD1457),
    Color(0xFF4527A0),
    Color(0xFF00695C),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinanceProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final textColor =
    isDark ? Colors.white : const Color(0xFF111111);
    final subTextColor =
    isDark ? const Color(0xFFAAAAAA) : const Color(0xFF888888);
    final cardColor = isDark ? surfaceDark : surfaceLight;

    final categoryData = p.getExpensesByCategory();
    final monthlyData = p.getMonthlyTotals();
    final totalExpenses = p.totalExpenses;
    final totalSubs = p.totalMonthlySpend;

    return Scaffold(
      backgroundColor: isDark ? bgDark : bgLight,
      body: Column(
        children: [
          // Header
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
                Text('Analytics',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Summary Row ──────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          label: 'Total Spent',
                          value:
                          'Rs. ${totalExpenses.toStringAsFixed(0)}',
                          icon: Icons.trending_up,
                          color: primaryRed,
                          cardColor: cardColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          label: 'Monthly Subs',
                          value:
                          'Rs. ${totalSubs.toStringAsFixed(0)}',
                          icon: Icons.subscriptions_outlined,
                          color: const Color(0xFF7B1FA2),
                          cardColor: cardColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          label: 'Transactions',
                          value:
                          '${p.allExpenses.length} expenses',
                          icon: Icons.receipt_long_outlined,
                          color: const Color(0xFF1976D2),
                          cardColor: cardColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          label: 'Subscriptions',
                          value:
                          '${p.allSubscriptions.length} active',
                          icon: Icons.style_outlined,
                          color: const Color(0xFF00897B),
                          cardColor: cardColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ─── Pie Chart ────────────────────────
                  if (categoryData.isNotEmpty) ...[
                    Text('Spending by Category',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: isDark
                            ? []
                            : [
                          BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.05),
                              blurRadius: 10)
                        ],
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 220,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 50,
                                sections: categoryData.entries
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final i = entry.key;
                                  final cat = entry.value;
                                  final percent = totalExpenses > 0
                                      ? (cat.value /
                                      totalExpenses *
                                      100)
                                      .toStringAsFixed(1)
                                      : '0';
                                  return PieChartSectionData(
                                    color: _chartColors[
                                    i % _chartColors.length],
                                    value: cat.value,
                                    title: '$percent%',
                                    radius: 60,
                                    titleStyle: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Legend
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: categoryData.entries
                                .toList()
                                .asMap()
                                .entries
                                .map((entry) {
                              final i = entry.key;
                              final cat = entry.value;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: _chartColors[
                                      i % _chartColors.length],
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    cat.key.length > 12
                                        ? '${cat.key.substring(0, 12)}...'
                                        : cat.key,
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: subTextColor),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ─── Bar Chart ────────────────────────
                  if (monthlyData.isNotEmpty) ...[
                    Text('Monthly Spending',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: isDark
                            ? []
                            : [
                          BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.05),
                              blurRadius: 10)
                        ],
                      ),
                      child: SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: monthlyData.values.isEmpty
                                ? 100
                                : monthlyData.values.reduce(
                                    (a, b) => a > b ? a : b) *
                                1.2,
                            barGroups: monthlyData.entries
                                .toList()
                                .asMap()
                                .entries
                                .map((entry) {
                              return BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.value,
                                    color: primaryRed,
                                    width: 16,
                                    borderRadius:
                                    BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            }).toList(),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final keys = monthlyData.keys.toList();
                                    final index = value.toInt();
                                    if (index >= 0 && index < keys.length) {
                                      return Text(
                                        keys[index].substring(5),
                                        style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            color: subTextColor),
                                      );
                                    }
                                    return const SizedBox();
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 50,
                                  getTitlesWidget: (value, meta) =>
                                      Text(
                                        'Rs.${value.toInt()}',
                                        style: GoogleFonts.poppins(
                                            fontSize: 9,
                                            color: subTextColor),
                                      ),
                                ),
                              ),
                              topTitles: const AxisTitles(
                                  sideTitles:
                                  SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles:
                                  SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(
                              getDrawingHorizontalLine: (value) =>
                                  FlLine(
                                    color: isDark
                                        ? Colors.white12
                                        : Colors.black12,
                                    strokeWidth: 1,
                                  ),
                            ),
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ─── Smart Insights ───────────────────
                  Text('Smart Insights',
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor)),
                  const SizedBox(height: 12),
                  _insightCard(
                    context,
                    icon: '💡',
                    title: 'Subscription Health',
                    message: p.getClutterScore(
                        p.allSubscriptions.length),
                    cardColor: cardColor,
                    textColor: textColor,
                    subTextColor: subTextColor,
                  ),
                  const SizedBox(height: 8),
                  if (categoryData.isNotEmpty)
                    _insightCard(
                      context,
                      icon: '📊',
                      title: 'Top Spending Category',
                      message: () {
                        final top = categoryData.entries.reduce((a, b) => a.value > b.value ? a : b);
                        return '${top.key} — Rs. ${top.value.toStringAsFixed(0)}';
                      }(),
                      cardColor: cardColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),
                  const SizedBox(height: 8),
                  _insightCard(
                    context,
                    icon: '💰',
                    title: 'Total Monthly Commitment',
                    message:
                    'Rs. ${(p.totalExpenses + p.totalMonthlySpend).toStringAsFixed(0)} (expenses + subscriptions)',
                    cardColor: cardColor,
                    textColor: textColor,
                    subTextColor: subTextColor,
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

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8)
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: subTextColor)),
                Text(value,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightCard(
      BuildContext context, {
        required String icon,
        required String title,
        required String message,
        required Color cardColor,
        required Color textColor,
        required Color subTextColor,
      }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8)
        ],
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                Text(message,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: subTextColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}