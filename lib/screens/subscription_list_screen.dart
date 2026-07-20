import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/logo_helper.dart';
import '../theme.dart';

class SubscriptionListScreen extends StatelessWidget {
  const SubscriptionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinanceProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final subs = p.allSubscriptions;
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
                    Text('My Subscriptions',
                        style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(
                      'Rs. ${p.totalMonthlySpend.toStringAsFixed(0)}/month',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: subs.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📱',
                      style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text('No subscriptions yet!',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor)),
                  Text(
                      'Add your first subscription from dashboard',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: subTextColor)),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              itemCount: subs.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final sub = subs[index];
                final logoUrl = getLogoUrlByName(sub.name);
                final suggestion =
                p.getCancelSuggestion(sub);
                final costPerUse = p.getCostPerUse(
                    sub.price, sub.timesUsed);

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
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      logoUrl != null
                          ? ClipRRect(
                        borderRadius:
                        BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: logoUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                          placeholder: (_, __) =>
                              _letterBox(sub.name),
                          errorWidget:
                              (_, __, ___) =>
                              _letterBox(sub.name),
                        ),
                      )
                          : _letterBox(sub.name),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(sub.name,
                                style: GoogleFonts.poppins(
                                    fontWeight:
                                    FontWeight.w600,
                                    fontSize: 14,
                                    color: textColor)),
                            Text(sub.category,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: subTextColor)),
                            Text(
                                'Billing: ${sub.billingDate} of each month',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: mutedColor)),
                            const SizedBox(height: 4),
                            Text(suggestion,
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: sub.timesUsed == 0
                                        ? lightRed
                                        : const Color(
                                        0xFF4CAF50))),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                    'Used: ${sub.timesUsed}x',
                                    style:
                                    GoogleFonts.poppins(
                                        fontSize: 11,
                                        color:
                                        subTextColor)),
                                const SizedBox(width: 8),
                                Text(costPerUse,
                                    style:
                                    GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: lightRed)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _SmallBtn(
                                  label: '+ Used',
                                  color: const Color(
                                      0xFF4CAF50),
                                  onTap: () =>
                                      p.updateSubscription(
                                          sub.copyWith(
                                              timesUsed: sub
                                                  .timesUsed +
                                                  1)),
                                ),
                                const SizedBox(width: 6),
                                _SmallBtn(
                                  label: '- Undo',
                                  color: lightRed,
                                  onTap: () =>
                                      p.updateSubscription(
                                          sub.copyWith(
                                              timesUsed: sub
                                                  .timesUsed >
                                                  0
                                                  ? sub.timesUsed -
                                                  1
                                                  : 0)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rs. ${sub.price.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: primaryRed),
                          ),
                          Text('/month',
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: mutedColor)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () =>
                                p.deleteSubscription(sub),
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

  Widget _letterBox(String name) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: primaryRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: primaryRed),
      ),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SmallBtn(
      {required this.label,
        required this.color,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: color)),
      ),
    );
  }
}