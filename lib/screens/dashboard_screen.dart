import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:external_app_launcher/external_app_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../services/currency_service.dart';
import '../models/subscription.dart';
import '../theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  final CurrencyService _currencyService = CurrencyService();
  Map<String, double> _rates = {};
  String _selectedCurrency = 'USD';
  bool _loadingRates = false;

  // Track app usage for automatic recording
  String? _pendingTrackPackage;
  DateTime? _launchTimestamp;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadRates();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkUsageTracking();
    }
  }

  void _checkUsageTracking() {
    if (_pendingTrackPackage != null && _launchTimestamp != null) {
      final duration = DateTime.now().difference(_launchTimestamp!);
      // Record as 1 use if spent more than 15 seconds in the app
      if (duration.inSeconds >= 15) {
        context.read<FinanceProvider>().incrementUsageByPackage(_pendingTrackPackage!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF4CAF50),
              content: Text(
                "Usage recorded for ${_pendingTrackPackage == 'com.spotify.music' ? 'Spotify' : 'ChatGPT'}!",
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      _pendingTrackPackage = null;
      _launchTimestamp = null;
    }
  }

  Future<void> _launchAndTrack(String packageName) async {
    _pendingTrackPackage = packageName;
    _launchTimestamp = DateTime.now();
    
    try {
      await LaunchApp.openApp(
        androidPackageName: packageName,
        iosUrlScheme: packageName == 'com.spotify.music' ? 'spotify://' : 'chatgpt://',
        openStore: true,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not launch app: $e")),
        );
      }
      _pendingTrackPackage = null;
      _launchTimestamp = null;
    }
  }

  Future<void> _loadRates() async {
    if (!mounted) return;
    setState(() => _loadingRates = true);
    _rates = await _currencyService.getRates();
    if (!mounted) return;
    setState(() => _loadingRates = false);
  }

  // ─── Image Picking Logic ──────────────────────────
  Future<void> _pickProfileImage(AuthProvider auth) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      await auth.updateProfile(photoUrl: image.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile photo updated!")),
        );
      }
    }
  }

  void _triggerTestNotification(FinanceProvider p) {
    if (p.allSubscriptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No subscriptions found to track!")),
      );
      return;
    }

    DateTime now = DateTime.now();
    Subscription? closest;
    int minDays = 32;

    for (var sub in p.allSubscriptions) {
      if (!sub.isActive) continue;
      DateTime billingDate = DateTime(now.year, now.month, sub.billingDate);
      if (billingDate.isBefore(now)) {
        billingDate = DateTime(now.year, now.month + 1, sub.billingDate);
      }
      int days = billingDate.difference(now).inDays;
      if (days < minDays) {
        minDays = days;
        closest = sub;
      }
    }

    if (closest != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: primaryRed,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 70),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("🔔 PAYMENT ALERT",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
              Text("You have to pay for ${closest.name} in $minDays days. Amount: Rs. ${closest.price.toStringAsFixed(0)}",
                  style: GoogleFonts.poppins(fontSize: 12)),
            ],
          ),
        ),
      );
    }
  }

  void _showPersonalInfoDialog(BuildContext context, AuthProvider auth) {
    final nameCtrl = TextEditingController(text: auth.userName);
    final ageCtrl = TextEditingController(text: auth.age > 0 ? auth.age.toString() : '');
    final countryCtrl = TextEditingController(text: auth.country);
    String selectedStatus = auth.status.isEmpty ? 'Job' : auth.status;

    final isDark = context.read<ThemeProvider>().isDark;
    final textColor = isDark ? Colors.white : Colors.black;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? surfaceDark : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Edit Personal Info", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: GoogleFonts.poppins(color: textColor),
                  decoration: const InputDecoration(labelText: "Your Name", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(color: textColor),
                  decoration: const InputDecoration(labelText: "Age", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: countryCtrl,
                  style: GoogleFonts.poppins(color: textColor),
                  decoration: const InputDecoration(labelText: "Country", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  dropdownColor: isDark ? surfaceDark : Colors.white,
                  style: GoogleFonts.poppins(color: textColor),
                  decoration: const InputDecoration(labelText: "Status", border: OutlineInputBorder()),
                  items: ['Job', 'Student', 'House wife', 'Old'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedStatus = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryRed),
              onPressed: () async {
                await auth.updateProfile(
                  name: nameCtrl.text,
                  age: int.tryParse(ageCtrl.text) ?? 0,
                  country: countryCtrl.text,
                  status: selectedStatus,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text("Save"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinanceProvider>();
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final textColor = isDark ? Colors.white : const Color(0xFF111111);
    final subTextColor = isDark ? const Color(0xFFAAAAAA) : const Color(0xFF888888);
    final cardColor = isDark ? surfaceDark : surfaceLight;
    final bgColor = isDark ? bgDark : bgLight;

    final rate = _rates[_selectedCurrency] ?? 0;
    final convertedExpenses = _currencyService.convert(p.totalExpenses, rate);
    final convertedSubs = _currencyService.convert(p.totalMonthlySpend, rate);

    final hasSpotify = p.isSubscribedTo('spotify');
    final hasChatGPT = p.isSubscribedTo('chatgpt');

    return Scaffold(
      backgroundColor: bgColor,
      endDrawer: Drawer(
        backgroundColor: bgColor,
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [darkRed, primaryRed],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _pickProfileImage(auth),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            backgroundImage: auth.user?.photoURL != null
                                ? (auth.user!.photoURL!.startsWith('http')
                                ? NetworkImage(auth.user!.photoURL!) as ImageProvider
                                : FileImage(File(auth.user!.photoURL!)))
                                : null,
                            child: auth.user?.photoURL == null
                                ? Text(auth.userName.isNotEmpty ? auth.userName[0].toUpperCase() : 'U',
                                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white))
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.camera_alt, size: 14, color: primaryRed),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(auth.userName,
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    if (auth.status.isNotEmpty)
                      Text(auth.status, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.person_outline, color: textColor),
              title: Text('Personal Information', style: GoogleFonts.poppins(color: textColor)),
              subtitle: auth.country.isNotEmpty ? Text("${auth.country}, ${auth.age} yrs", style: GoogleFonts.poppins(fontSize: 10, color: subTextColor)) : null,
              onTap: () {
                Navigator.pop(context);
                _showPersonalInfoDialog(context, auth);
              },
            ),
            SwitchListTile(
              secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: textColor),
              title: Text('Dark Mode', style: GoogleFonts.poppins(color: textColor)),
              value: isDark,
              activeThumbColor: primaryRed,
              onChanged: (val) => context.read<ThemeProvider>().toggleTheme(),
            ),
            ListTile(
              leading: Icon(Icons.notifications_active_outlined, color: textColor),
              title: Text('Test Notification', style: GoogleFonts.poppins(color: textColor)),
              subtitle: Text('Check upcoming bills', style: GoogleFonts.poppins(fontSize: 10, color: subTextColor)),
              onTap: () {
                Navigator.pop(context);
                _triggerTestNotification(p);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: primaryRed),
              title: Text('Logout',
                  style: GoogleFonts.poppins(color: primaryRed, fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.pop(context);
                await auth.logout();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header ──────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [darkRed, primaryRed],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, ${auth.userName} 👋',
                          style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
                      Text('MindfulMoney',
                          style: GoogleFonts.poppins(
                              fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('Track. Save. Thrive.',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                    ],
                  ),
                  Builder(
                    builder: (context) => GestureDetector(
                      onTap: () => Scaffold.of(context).openEndDrawer(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.menu, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ─── Smart Launch Section ─────────────────
            if (hasSpotify || hasChatGPT)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Smart Launch & Track',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (hasSpotify)
                      Expanded(
                        child: _appLaunchButton(
                          label: 'Spotify',
                          icon: Icons.music_note,
                          color: const Color(0xFF1DB954),
                          onPressed: () => _launchAndTrack('com.spotify.music'),
                        ),
                      ),
                      if (hasSpotify && hasChatGPT) const SizedBox(width: 12),
                      if (hasChatGPT)
                      Expanded(
                        child: _appLaunchButton(
                          label: 'ChatGPT',
                          icon: Icons.chat_bubble_outline,
                          color: const Color(0xFF10A37F),
                          onPressed: () => _launchAndTrack('com.openai.chatgpt'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Stay in the app for 15s+ to record usage automatically',
                      style: GoogleFonts.poppins(fontSize: 10, color: subTextColor)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ─── Currency Selector ────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text('Convert to:', style: GoogleFonts.poppins(fontSize: 13, color: subTextColor)),
                  const SizedBox(width: 10),
                  ...['USD', 'EUR', 'GBP', 'SAR', 'AED'].map((currency) => GestureDetector(
                    onTap: () => setState(() => _selectedCurrency = currency),
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _selectedCurrency == currency ? primaryRed : cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: _selectedCurrency == currency
                                ? primaryRed
                                : const Color(0xFF3D3D3D)),
                      ),
                      child: Text(currency,
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _selectedCurrency == currency ? Colors.white : textColor)),
                    ),
                  )),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ─── Summary Cards ────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total Expenses',
                      value: 'Rs. ${p.totalExpenses.toStringAsFixed(0)}',
                      subValue: _loadingRates
                          ? 'Loading...'
                          : rate > 0
                          ? _currencyService.formatConverted(convertedExpenses, _selectedCurrency)
                          : '',
                      iconColor: primaryRed,
                      iconBg: primaryRed.withValues(alpha: 0.1),
                      cardColor: cardColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _summaryCard(
                      icon: Icons.subscriptions_outlined,
                      label: 'Monthly Subs',
                      value: 'Rs. ${p.totalMonthlySpend.toStringAsFixed(0)}',
                      subValue: _loadingRates
                          ? 'Loading...'
                          : rate > 0
                          ? _currencyService.formatConverted(convertedSubs, _selectedCurrency)
                          : '',
                      iconColor: const Color(0xFF7B1FA2),
                      iconBg: const Color(0xFF7B1FA2).withValues(alpha: 0.1),
                      cardColor: cardColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ─── Clutter Score ────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _clutterBgColor(p.getClutterLevel(p.allSubscriptions.length), isDark),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Digital Clutter Score',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : const Color(0xFF555555))),
                          const SizedBox(height: 4),
                          Text(
                            p.getClutterScore(p.allSubscriptions.length),
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : const Color(0xFF1A1A1A)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${p.allSubscriptions.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: _clutterTextColor(p.getClutterLevel(p.allSubscriptions.length), isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ─── Budget Card ──────────────────────────
            _buildBudgetCard(context, p, cardColor, textColor, isDark),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Actions',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w800, color: textColor)),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 1,
                    child: _actionTile(
                      context,
                      label: 'Add\nExpense',
                      imageUrl: 'https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?q=80&w=600',
                      route: '/add_expense',
                      height: 212,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        _actionTile(
                          context,
                          label: 'Expenses',
                          imageUrl: 'https://images.unsplash.com/photo-1554224154-26032ffc0d07?q=80&w=600',
                          route: '/expense_list',
                          height: 100,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _actionTile(
                          context,
                          label: 'Add Sub',
                          imageUrl: 'https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?q=80&w=600',
                          route: '/add_subscription',
                          height: 100,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _actionTile(
                      context,
                      label: 'Subscriptions',
                      imageUrl: 'https://images.unsplash.com/photo-1508873535684-277a3cbcc4e8?q=80&w=600',
                      route: '/subscription_list',
                      height: 100,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _actionTile(
                      context,
                      label: 'Analytics',
                      imageUrl: 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?q=80&w=600',
                      route: '/analytics',
                      height: 100,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _actionTile(
                context,
                label: 'Finance News',
                imageUrl: 'https://images.unsplash.com/photo-1450101499163-c8848c66ca85?q=80&w=600',
                route: '/news',
                height: 110,
                isDark: isDark,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _appLaunchButton({required String label, required IconData icon, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color.withValues(alpha: 0.3))),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
      onPressed: onPressed,
    );
  }

  Widget _actionTile(BuildContext context, {required String label, required String imageUrl, required String route, required double height, required bool isDark}) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: isDark ? surfaceDark : surfaceLight, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                  errorWidget: (context, url, error) => Container(color: primaryRed.withValues(alpha: 0.1), child: const Icon(Icons.image_not_supported)),
                ),
              ),
              Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: 0.7), Colors.black.withValues(alpha: 0.1), Colors.transparent])))),
              Padding(padding: const EdgeInsets.all(16), child: Text(label.toUpperCase(), style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1, shadows: [const Shadow(blurRadius: 4, color: Colors.black54, offset: Offset(0, 2))]))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({required IconData icon, required String label, required String value, required String subValue, required Color iconColor, required Color iconBg, required Color cardColor, required Color textColor, required Color subTextColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: iconColor, size: 20)),
          const SizedBox(height: 10),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: subTextColor)),
          Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
          if (subValue.isNotEmpty) Text(subValue, style: GoogleFonts.poppins(fontSize: 11, color: primaryRed)),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, FinanceProvider p, Color cardColor, Color textColor, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _budgetBgColor(p.getBudgetLevel(), isDark), borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monthly Budget', style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white70 : const Color(0xFF555555))),
                GestureDetector(
                  onTap: () => _showBudgetDialog(context, p, isDark),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
                    child: Text(p.monthlyBudget > 0 ? 'Edit' : 'Set Budget', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1A1A1A))),
                  ),
                ),
              ],
            ),
            if (p.monthlyBudget > 0) ...[
              const SizedBox(height: 10),
              ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: p.getBudgetProgress(), minHeight: 8, backgroundColor: isDark ? Colors.white24 : Colors.black12, valueColor: AlwaysStoppedAnimation<Color>(p.getBudgetLevel() == 3 ? Colors.redAccent : p.getBudgetLevel() == 2 ? const Color(0xFFFFC107) : const Color(0xFF4CAF50)))),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: Text(p.getBudgetStatus(), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1A1A1A)))),
            ] else Align(alignment: Alignment.centerLeft, child: Text("Tap 'Set Budget' to track your spending", style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white60 : const Color(0xFF888888)))),
          ],
        ),
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, FinanceProvider p, bool isDark) {
    final ctrl = TextEditingController();
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subTextColor = isDark ? const Color(0xFFB0B0B0) : const Color(0xFF666666);
    final cardColor = isDark ? surfaceDark : surfaceLight;
    final variantColor = isDark ? surfaceVariant : softGray;
    final borderColor = isDark ? const Color(0xFF3D3D3D) : const Color(0xFFDDDDDD);
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: cardColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), title: Text('Set Monthly Budget', style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.w700)), content: TextField(controller: ctrl, keyboardType: TextInputType.number, style: GoogleFonts.poppins(color: textColor), decoration: InputDecoration(labelText: 'Amount (Rs.)', labelStyle: GoogleFonts.poppins(color: subTextColor), filled: true, fillColor: variantColor, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryRed, width: 2)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins(color: subTextColor))), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: primaryRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: () { final amt = double.tryParse(ctrl.text) ?? 0; if (amt > 0) { p.setBudget(amt); Navigator.pop(context); } }, child: Text('Save', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))]));
  }

  Color _clutterBgColor(int level, bool isDark) => isDark ? (level == 1 ? const Color(0xFF1B5E20) : level == 2 ? const Color(0xFF4A3000) : const Color(0xFF4A0A0A)) : (level == 1 ? const Color(0xFFE8F5E9) : level == 2 ? const Color(0xFFFFF8E1) : const Color(0xFFFFEBEE));
  Color _clutterTextColor(int level, bool isDark) => isDark ? (level == 1 ? const Color(0xFF4CAF50) : level == 2 ? const Color(0xFFFFC107) : primaryRed) : (level == 1 ? const Color(0xFF2E7D32) : level == 2 ? const Color(0xFFF57F17) : const Color(0xFFC62828));
  Color _budgetBgColor(int level, bool isDark) => isDark ? (level == 3 ? const Color(0xFF4A0A0A) : level == 2 ? const Color(0xFF4A3000) : level == 1 ? const Color(0xFF1B5E20) : surfaceDark) : (level == 3 ? const Color(0xFFFFEBEE) : level == 2 ? const Color(0xFFFFF8E1) : level == 1 ? const Color(0xFFE8F5E9) : surfaceLight);
}
