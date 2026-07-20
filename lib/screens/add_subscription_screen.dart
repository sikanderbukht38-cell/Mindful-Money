import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/subscription.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';
import '../utils/logo_helper.dart';

class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState
    extends State<AddSubscriptionScreen> {
  final _searchCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _billingCtrl = TextEditingController();

  List<AppSuggestion> _suggestions = [];
  AppSuggestion? _selectedApp;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    _billingCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _suggestions = searchApps(query);
      if (_selectedApp != null &&
          _selectedApp!.name.toLowerCase() !=
              query.toLowerCase()) {
        _selectedApp = null;
        _categoryCtrl.clear();
      }
    });
  }

  void _onSuggestionTap(AppSuggestion app) {
    setState(() {
      _selectedApp = app;
      _searchCtrl.text = app.name;
      _categoryCtrl.text = app.category;
      _suggestions = [];
    });
  }

  Widget _logoWidget(String domain, {double size = 32}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: getLogoUrl(domain),
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholder: (_, __) => Container(
          width: size,
          height: size,
          color: primaryRed.withOpacity(0.1),
        ),
        errorWidget: (_, __, ___) => Container(
          width: size,
          height: size,
          color: primaryRed.withOpacity(0.1),
          alignment: Alignment.center,
          child: const Icon(Icons.apps, color: primaryRed,
              size: 16),
        ),
      ),
    );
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

    InputDecoration inputDeco(String label) => InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(color: subTextColor),
      filled: true,
      fillColor: variantColor,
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
                Text('Add Subscription',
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
                    Text('Search App',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                    Text('Type to search from 100+ apps',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: subTextColor)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchCtrl,
                      style:
                      GoogleFonts.poppins(color: textColor),
                      onChanged: _onSearchChanged,
                      decoration:
                      inputDeco('e.g. Netflix, Spotify...')
                          .copyWith(
                        prefixIcon: _selectedApp != null
                            ? Padding(
                          padding: const EdgeInsets.all(8),
                          child: _logoWidget(
                              _selectedApp!.domain,
                              size: 28),
                        )
                            : Icon(Icons.search,
                            color: subTextColor),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.clear,
                              color: subTextColor),
                          onPressed: () {
                            setState(() {
                              _searchCtrl.clear();
                              _suggestions = [];
                              _selectedApp = null;
                              _categoryCtrl.clear();
                            });
                          },
                        )
                            : null,
                      ),
                    ),
                    if (_suggestions.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: variantColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          children: _suggestions
                              .asMap()
                              .entries
                              .map((entry) {
                            final app = entry.value;
                            final isLast = entry.key ==
                                _suggestions.length - 1;
                            return Column(
                              children: [
                                ListTile(
                                  leading: _logoWidget(
                                      app.domain,
                                      size: 32),
                                  title: Text(app.name,
                                      style: GoogleFonts.poppins(
                                          color: textColor,
                                          fontSize: 14,
                                          fontWeight:
                                          FontWeight.w500)),
                                  subtitle: Text(app.category,
                                      style: GoogleFonts.poppins(
                                          color: subTextColor,
                                          fontSize: 12)),
                                  onTap: () =>
                                      _onSuggestionTap(app),
                                ),
                                if (!isLast)
                                  Divider(
                                      height: 1,
                                      color: borderColor),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    if (_selectedApp != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: primaryRed.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: primaryRed.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Text('📂',
                                style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 8),
                            Text(
                              'Category: ${_selectedApp!.category}',
                              style: GoogleFonts.poppins(
                                  color: primaryRed,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_selectedApp == null &&
                        _searchCtrl.text.isNotEmpty &&
                        _suggestions.isEmpty) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _categoryCtrl,
                        style:
                        GoogleFonts.poppins(color: textColor),
                        decoration: inputDeco('Category'),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      style:
                      GoogleFonts.poppins(color: textColor),
                      decoration:
                      inputDeco('Monthly Price (Rs.)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _billingCtrl,
                      keyboardType: TextInputType.number,
                      style:
                      GoogleFonts.poppins(color: textColor),
                      decoration:
                      inputDeco('Billing Date (1-31)'),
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
                          final name =
                          _searchCtrl.text.trim();
                          final category =
                              _selectedApp?.category ??
                                  _categoryCtrl.text.trim();
                          final price =
                              double.tryParse(_priceCtrl.text) ??
                                  0;
                          final billing =
                              int.tryParse(_billingCtrl.text) ??
                                  1;
                          if (name.isNotEmpty && price > 0) {
                            // Assign correct package names for tracking logic
                            String pkg = name.toLowerCase().replaceAll(' ', '_');
                            if (name.toLowerCase().contains('spotify')) {
                              pkg = 'com.spotify.music';
                            } else if (name.toLowerCase().contains('chatgpt')) {
                              pkg = 'com.openai.chatgpt';
                            }

                            await context
                                .read<FinanceProvider>()
                                .addSubscription(
                              Subscription(
                                name: name,
                                packageName: pkg,
                                price: price,
                                billingDate: billing,
                                category: category,
                              ),
                            );
                            if (mounted) Navigator.pop(context);
                          }
                        },
                        child: Text('Add Subscription',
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