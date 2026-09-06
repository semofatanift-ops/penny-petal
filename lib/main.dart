import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'device_id_stub.dart'
  if (dart.library.html) 'device_id_web.dart';
import 'sound_effects_stub.dart'
  if (dart.library.html) 'sound_effects_web.dart';
import 'download_stub.dart'
  if (dart.library.html) 'download_web.dart';
import 'adsense_stub.dart'
  if (dart.library.html) 'adsense_web.dart';

class ActivityLogger {
  static void log(String type, String name) {
    if (!kIsWeb) return;
    unawaited(_send(type, name));
  }

  static Future<void> _send(String type, String name) async {
    final endpoint = Uri.base.resolve('/api/activity');
    final payload = jsonEncode({
      'type': type,
      'name': name,
      'clientTime': DateTime.now().toUtc().toIso8601String(),
    });
    try {
      await http.post(endpoint, headers: {'content-type': 'application/json'}, body: payload);
    } on Exception catch (error) {
      debugPrint('Activity logging failed: $error');
    }
  }

}

void main() => runApp(const CuteBudgetApp());

class CuteBudgetApp extends StatelessWidget {
  const CuteBudgetApp({super.key});

  static const ink = Color(0xFF403735);
  static const muted = Color(0xFF7D706B);
  static const lavender = Color(0xFF8E77D5);
  static const blush = Color(0xFFFFD7DF);
  static const background = Color(0xFFFFFAF8);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: lavender,
      brightness: Brightness.light,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Penny Petal',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: scheme.copyWith(primary: lavender, onPrimary: Colors.white),
        fontFamily: 'sans',
        textTheme: const TextTheme(
          headlineSmall: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.w800),
          titleLarge: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: ink, fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(color: muted, height: 1.35),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFF6F3),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: lavender, width: 1.5)),
        ),
      ),
      home: kIsWeb ? const PennyPetalWebsite() : const MainNavigation(),
    );
  }
}

class PennyPetalWebsite extends StatelessWidget {
  const PennyPetalWebsite({super.key});

  static const _windowsDownload = '/downloads/penny-petal-windows.zip';
  static const _androidDownload = '/downloads/penny-petal-android.apk';
  static final _featuresKey = GlobalKey();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFFBF7),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _nav(context),
              _hero(context),
              _features(context),
              const CompactAdBanner(),
              _downloadSection(context),
              _footer(context),
            ],
          ),
        ),
      );

  Widget _nav(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Row(
              children: [
                const FlyingMoneyLogo(size: 44),
                const SizedBox(width: 10),
                const Text('Penny Petal', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: CuteBudgetApp.ink)),
                const Spacer(),
                TextButton(onPressed: () => _scrollToFeatures(context), child: const Text('Features')),
                const SizedBox(width: 8),
                FilledButton.icon(onPressed: () => _openApp(context), icon: const Icon(Icons.open_in_new, size: 17), label: const Text('Browse the app')),
              ],
            ),
          ),
        ),
      );

  Widget _hero(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 62, 24, 72),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFFFF0E8), Color(0xFFFFE5EC), Color(0xFFF0E9FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 42,
              children: [
                _reveal(
                  delay: 80,
                  child: SizedBox(
                    width: 520,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: Colors.white.withAlpha(190), borderRadius: BorderRadius.circular(30)), child: const Text('A calmer money ritual', style: TextStyle(color: CuteBudgetApp.lavender, fontWeight: FontWeight.w800))),
                    const SizedBox(height: 20),
                    const Text('Make room for what matters.', style: TextStyle(fontSize: 50, height: 1.02, fontWeight: FontWeight.w900, color: CuteBudgetApp.ink)),
                    const SizedBox(height: 18),
                    const Text('Penny Petal turns everyday spending into a clear, gentle picture. Track your budget, plan payments, and stay in step with your money.', style: TextStyle(fontSize: 18, height: 1.45, color: CuteBudgetApp.muted)),
                    const SizedBox(height: 28),
                    Wrap(spacing: 12, runSpacing: 12, children: [
                      FilledButton.icon(onPressed: () => _openApp(context), icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Browse Penny Petal')),
                      OutlinedButton.icon(onPressed: () => _download(context, _androidDownload), icon: const Icon(Icons.android), label: const Text('Get Android')),
                    ]),
                    const SizedBox(height: 14),
                    const Text('Free to use  •  Works offline  •  Built for real life', style: TextStyle(fontSize: 12, color: CuteBudgetApp.muted)),
                    ]),
                  ),
                ),
                _reveal(delay: 220, child: _dashboardPreview()),
              ],
            ),
          ),
        ),
      );

    Widget _dashboardPreview() => TweenAnimationBuilder<double>(
      tween: Tween(begin: -5, end: 5),
      duration: const Duration(milliseconds: 2600),
      curve: Curves.easeInOut,
      onEnd: () {},
      builder: (context, offset, child) => Transform.translate(offset: Offset(0, offset), child: child),
      child: Container(
        width: 445,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white.withAlpha(225), borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x1F8E77D5), blurRadius: 30, offset: Offset(0, 18))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: CuteBudgetApp.blush, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.local_florist, size: 18)), const SizedBox(width: 9), const Text('March overview', style: TextStyle(fontWeight: FontWeight.w900, color: CuteBudgetApp.ink)), const Spacer(), const Icon(Icons.more_horiz, color: CuteBudgetApp.muted)]),
          const SizedBox(height: 14),
          Container(width: double.infinity, padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFD5DF), Color(0xFFFFE9D8)]), borderRadius: BorderRadius.circular(19)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Remaining salary', style: TextStyle(color: CuteBudgetApp.muted, fontSize: 12, fontWeight: FontWeight.w700)), SizedBox(height: 5), Text('฿ 18,420.00', style: TextStyle(color: CuteBudgetApp.ink, fontSize: 27, fontWeight: FontWeight.w900)), SizedBox(height: 13), ClipRRect(borderRadius: BorderRadius.all(Radius.circular(8)), child: LinearProgressIndicator(value: .72, minHeight: 7, backgroundColor: Colors.white70, color: CuteBudgetApp.lavender))])),
          const SizedBox(height: 12),
          const Text('Recent spending', style: TextStyle(color: CuteBudgetApp.ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _previewExpense(Icons.local_cafe, 'Morning coffee', 'Food & drinks', '฿ 120.00', const Color(0xFFFFE1D4)),
          _previewExpense(Icons.train_outlined, 'City ride', 'Transport', '฿ 65.00', const Color(0xFFE9F3E3)),
        ]),
      ),
      );

  Widget _reveal({required Widget child, required int delay}) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 700 + delay),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, 22 * (1 - value)), child: child),
        ),
        child: child,
      );

  Widget _previewExpense(IconData icon, String title, String category, String amount, Color color) => Container(margin: const EdgeInsets.only(top: 7), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)), child: Row(children: [Icon(icon, size: 19, color: CuteBudgetApp.ink), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: CuteBudgetApp.ink)), Text(category, style: const TextStyle(fontSize: 11, color: CuteBudgetApp.muted))])), Text(amount, style: const TextStyle(fontWeight: FontWeight.w800, color: CuteBudgetApp.ink))]));

    Widget _features(BuildContext context) => Container(
      key: _featuresKey,
        padding: const EdgeInsets.fromLTRB(24, 76, 24, 70),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _reveal(delay: 120, child: const Text('Everything in one soft landing place.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: CuteBudgetApp.ink))),
                const SizedBox(height: 12),
                const Text('Small tools that make the whole month easier to see.', style: TextStyle(fontSize: 16, color: CuteBudgetApp.muted)),
                const SizedBox(height: 28),
                _reveal(
                  delay: 240,
                  child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _feature(context, const FeatureInfo(Icons.local_florist_outlined, 'See your budget', 'Know what is left, what is spent, and where it went.', 'A clear monthly picture', 'Set your take-home pay, add expenses as they happen, and always know what is available for the rest of the month.', ['Monthly overview', 'Savings coach', 'Category breakdown'], Color(0xFFFFD7DF))),
                    _feature(context, const FeatureInfo(Icons.receipt_long_outlined, 'Plan payments', 'Keep installments visible before they become surprises.', 'Make future payments feel manageable', 'Track the total plan, mark each payment as complete, and see the next due date at a glance.', ['Payment progress', 'Due-date reminders', 'Monthly totals'], Color(0xFFE7DFF7))),
                    _feature(context, const FeatureInfo(Icons.calendar_month_outlined, 'Browse by day', 'Find any purchase quickly with a simple expense calendar.', 'Every purchase has a place', 'Move through the month, spot spending days, and open the exact list of purchases for any date.', ['Monthly calendar', 'Daily totals', 'Fast expense entry'], Color(0xFFFFE9D8))),
                    _feature(context, const FeatureInfo(Icons.handshake_outlined, 'Settle shared money', 'Track borrowed and lent money without awkward guesswork.', 'Keep shared money simple', 'Record who owes what, add a note, and mark the moment a shared expense is settled.', ['Borrowed and lent', 'Open or settled status', 'Private notes'], Color(0xFFE9F3E3))),
                  ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _feature(BuildContext context, FeatureInfo info) => SizedBox(
        width: 270,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FeatureDetailPage(info: info))),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFF0E7E3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: info.accent, borderRadius: BorderRadius.circular(13)), child: Icon(info.icon, color: CuteBudgetApp.ink)),
              const SizedBox(height: 18),
              Text(info.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: CuteBudgetApp.ink)),
              const SizedBox(height: 7),
              Text(info.description, style: const TextStyle(height: 1.4, color: CuteBudgetApp.muted)),
              const SizedBox(height: 15),
              const Row(children: [Text('Explore details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: CuteBudgetApp.lavender)), SizedBox(width: 5), Icon(Icons.arrow_forward_rounded, size: 15, color: CuteBudgetApp.lavender)]),
            ]),
          ),
        ),
      );

  Widget _downloadSection(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 56, 24, 66),
        color: const Color(0xFF403735),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 26,
              children: [
                const SizedBox(
                  width: 520,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Take Penny Petal with you.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                      SizedBox(height: 10),
                      Text('Start in your browser, then keep your budget close on Android or Windows.', style: TextStyle(fontSize: 16, height: 1.4, color: Color(0xFFD8CCC8))),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(onPressed: () => _download(context, _windowsDownload), icon: const Icon(Icons.desktop_windows), label: const Text('Windows')),
                    OutlinedButton.icon(onPressed: () => _download(context, _androidDownload), icon: const Icon(Icons.android), label: const Text('Android')),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget _footer(BuildContext context) => const Padding(padding: EdgeInsets.all(28), child: Text('Penny Petal  •  A gentler way to keep track.', style: TextStyle(color: CuteBudgetApp.muted, fontSize: 12)));

  void _openApp(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MainNavigation()));

  void _download(BuildContext context, String path) {
    downloadRelease(path);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Starting your ${path.contains('android') ? 'Android' : 'Windows'} download.')));
  }

  void _scrollToFeatures(BuildContext context) {
    final target = _featuresKey.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 650), curve: Curves.easeOutCubic);
  }
}

class CompactAdBanner extends StatelessWidget {
  const CompactAdBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFFFFFBF7),
        padding: const EdgeInsets.fromLTRB(24, 6, 24, 26),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 728),
            child: const SizedBox(height: 90, child: AdSenseSlot()),
          ),
        ),
      );
}

class FeatureInfo {
  final IconData icon;
  final String title;
  final String description;
  final String headline;
  final String detail;
  final List<String> benefits;
  final Color accent;

  const FeatureInfo(this.icon, this.title, this.description, this.headline, this.detail, this.benefits, this.accent);
}

class FeatureDetailPage extends StatelessWidget {
  final FeatureInfo info;

  const FeatureDetailPage({super.key, required this.info});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFFBF7),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back_rounded), tooltip: 'Back'),
          title: const Text('Penny Petal', style: TextStyle(fontWeight: FontWeight.w900, color: CuteBudgetApp.ink)),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 72),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _animated(0, _featureHero()),
                  const SizedBox(height: 34),
                  _animated(140, Text(info.detail, style: const TextStyle(fontSize: 19, height: 1.5, color: CuteBudgetApp.muted))),
                  const SizedBox(height: 34),
                  _animated(230, Wrap(spacing: 12, runSpacing: 12, children: info.benefits.map((benefit) => _benefit(benefit)).toList())),
                  const SizedBox(height: 36),
                  _animated(320, _demoPanel()),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _featureHero() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(gradient: LinearGradient(colors: [info.accent, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(26)),
        child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 26, children: [
          SizedBox(width: 560, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withAlpha(200), shape: BoxShape.circle), child: Icon(info.icon, color: CuteBudgetApp.ink, size: 25)), const SizedBox(height: 22), Text(info.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: CuteBudgetApp.lavender)), const SizedBox(height: 8), Text(info.headline, style: const TextStyle(fontSize: 42, height: 1.06, fontWeight: FontWeight.w900, color: CuteBudgetApp.ink))])),
          _detailVisual(),
        ]),
      );

  Widget _detailVisual() => Container(width: 210, height: 170, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white.withAlpha(210), borderRadius: BorderRadius.circular(20)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Icon(info.icon, color: CuteBudgetApp.lavender), const Icon(Icons.more_horiz, color: CuteBudgetApp.muted)]), const SizedBox(height: 18), Container(height: 11, decoration: BoxDecoration(color: info.accent, borderRadius: BorderRadius.circular(10))), const SizedBox(height: 10), Container(height: 11, width: 130, decoration: BoxDecoration(color: const Color(0xFFF0E7E3), borderRadius: BorderRadius.circular(10))), const SizedBox(height: 16), Align(alignment: Alignment.centerLeft, child: Text(info.benefits.first, style: const TextStyle(fontWeight: FontWeight.w800, color: CuteBudgetApp.ink)))]));

  Widget _benefit(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF0E7E3))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check_circle, size: 17, color: CuteBudgetApp.lavender), const SizedBox(width: 8), Text(text, style: const TextStyle(fontWeight: FontWeight.w800, color: CuteBudgetApp.ink))]));

  Widget _demoPanel() => Container(width: double.infinity, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF403735), borderRadius: BorderRadius.circular(20)), child: Row(children: [Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: info.accent, borderRadius: BorderRadius.circular(13)), child: Icon(info.icon, color: CuteBudgetApp.ink)), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('A calmer way to ${info.title.toLowerCase()}.', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)), const SizedBox(height: 5), const Text('Open Penny Petal in your browser and try it with your own budget.', style: TextStyle(height: 1.4, color: Color(0xFFD8CCC8)))]))]));

  Widget _animated(int delay, Widget child) => TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: Duration(milliseconds: 650 + delay), curve: Curves.easeOutCubic, builder: (context, value, child) => Opacity(opacity: value, child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child)), child: child);
}

class Expense {
  final String title;
  final String category;
  final double amount;
  final int month;
  final IconData icon;
  final Color color;
  final String logo;
  final DateTime date;

  Expense(this.title, this.category, this.amount, this.month, this.icon, this.color, {this.logo = 'other', DateTime? date}) : date = date ?? DateTime(2000);

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'amount': amount,
        'month': month,
        'logo': logo,
        'date': date.year == 2000 ? null : date.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as String? ?? 'Other';
    final logo = json['logo'] as String? ?? category;
    final parsedDate = DateTime.tryParse(json['date'] as String? ?? '');
    return Expense(
      json['title'] as String? ?? 'Expense',
      category,
      (json['amount'] as num?)?.toDouble() ?? 0,
      (json['month'] as num?)?.toInt() ?? DateTime.now().month,
      _expenseIcon(category, logo),
      const Color(0xFFFFE1D4),
      logo: logo,
      date: parsedDate ?? DateTime(DateTime.now().year, (json['month'] as num?)?.toInt() ?? DateTime.now().month, 1),
    );
  }
}

class BorrowedMoney {
  final String person;
  final double amount;
  final bool isLent;
  final String note;
  final bool settled;

  const BorrowedMoney(this.person, this.amount, this.isLent, this.note, this.settled);

  Map<String, dynamic> toJson() => {
        'person': person,
        'amount': amount,
        'isLent': isLent,
        'note': note,
        'settled': settled,
      };

  factory BorrowedMoney.fromJson(Map<String, dynamic> json) => BorrowedMoney(
        json['person'] as String? ?? 'Someone',
        (json['amount'] as num?)?.toDouble() ?? 0,
        json['isLent'] as bool? ?? false,
        json['note'] as String? ?? '',
        json['settled'] as bool? ?? false,
      );
}

class Installment {
  final String title;
  final double monthlyAmount;
  final int totalMonths;
  int paidMonths;
  final int daysUntilDue;
  final IconData icon;
  final Color color;

  Installment(this.title, this.monthlyAmount, this.totalMonths, this.paidMonths, this.daysUntilDue, this.icon, this.color);

  Map<String, dynamic> toJson() => {
        'title': title,
        'monthlyAmount': monthlyAmount,
        'totalMonths': totalMonths,
        'paidMonths': paidMonths,
        'daysUntilDue': daysUntilDue,
      };

  factory Installment.fromJson(Map<String, dynamic> json) => Installment(
        json['title'] as String? ?? 'Installment',
        (json['monthlyAmount'] as num?)?.toDouble() ?? 0,
        (json['totalMonths'] as num?)?.toInt() ?? 1,
        (json['paidMonths'] as num?)?.toInt() ?? 0,
        (json['daysUntilDue'] as num?)?.toInt() ?? 30,
        Icons.payments_outlined,
        const Color(0xFFE7DFF7),
      );
}

const _expenseLogoIcons = <String, IconData>{
  'food': Icons.local_cafe,
  'shopping': Icons.shopping_bag_outlined,
  'transport': Icons.train_outlined,
  'home': Icons.home_outlined,
  'electricity': Icons.bolt_outlined,
  'water': Icons.water_drop_outlined,
  'other': Icons.star_outline,
};

IconData _expenseIcon(String category, [String? logo]) => _expenseLogoIcons[logo] ?? {
      'Food & drinks': Icons.local_cafe,
      'Shopping': Icons.shopping_bag_outlined,
      'Transport': Icons.train_outlined,
      'Home': Icons.home_outlined,
      'Electricity': Icons.bolt_outlined,
      'Water': Icons.water_drop_outlined,
    }[category] ?? Icons.star_outline;

  String _money(double amount, String currency) => currency == 'THB' ? '฿${amount.toStringAsFixed(2)}' : '$currency ${amount.toStringAsFixed(2)}';

class AppLocale {
    static String language = 'English';

    static String text(String english) => language == 'Arabic' ? _arabic[english] ?? english : english;

    static const _arabic = <String, String>{
      'Budget': 'الميزانية',
      'Payments': 'الدفعات',
      'Daily': 'يومي',
      'Exchange': 'الصرف',
      'Shared': 'مشترك',
      'Global exchange': 'صرف العملات',
      'Daily expenses': 'المصروفات اليومية',
      'Monthly spending': 'الإنفاق الشهري',
      'Borrowed & lent': 'المقترض والمُقرض',
      'Set up Penny Petal': 'إعداد Penny Petal',
      'Choose your currency and app language.': 'اختر العملة ولغة التطبيق.',
      'Currency': 'العملة',
      'Language': 'اللغة',
      'Continue': 'متابعة',
      'From': 'من',
      'To': 'إلى',
      'Amount': 'المبلغ',
      'Supported currencies': 'العملات المدعومة',
      'Borrowed': 'مقترض',
      'Lent': 'مُقرض',
      'Lent to': 'أقرضت إلى',
      'Borrowed from': 'اقترضت من',
      'Settled': 'تمت التسوية',
      'Open': 'مفتوح',
      'Delete record': 'حذف السجل',
      'Person': 'الشخص',
      'Note (optional)': 'ملاحظة (اختياري)',
      'Add record': 'إضافة سجل',
      'No borrowed or lent money yet.': 'لا توجد أموال مقترضة أو مُقرضة بعد.',
      'No expenses in this month yet.': 'لا توجد مصروفات هذا الشهر بعد.',
      'Nothing recorded for this day.': 'لا يوجد شيء مسجل لهذا اليوم.',
      'Choose a day and keep every purchase visible.': 'اختر يوماً واعرض كل مشترياتك.',
      'Quick conversions across everyday currencies.': 'تحويلات سريعة بين العملات اليومية.',
      'Keep shared money clear and easy to settle.': 'تابع الأموال المشتركة وسوِّها بسهولة.',
      'What did you buy?': 'ماذا اشتريت؟',
      'Date': 'التاريخ',
      'Category': 'الفئة',
      'Logo': 'الشعار',
      'Month': 'الشهر',
      'New expense': 'مصروف جديد',
      'Add expense': 'إضافة مصروف',
      'New installment': 'دفعة جديدة',
      'Add payment': 'إضافة دفعة',
      'Previous month': 'الشهر السابق',
      'Next month': 'الشهر التالي',
      'expenses': 'المصروفات',
      'spent this year': 'تم إنفاقه هذا العام',
      'January': 'يناير', 'February': 'فبراير', 'March': 'مارس', 'April': 'أبريل',
      'May': 'مايو', 'June': 'يونيو', 'July': 'يوليو', 'August': 'أغسطس',
      'September': 'سبتمبر', 'October': 'أكتوبر', 'November': 'نوفمبر', 'December': 'ديسمبر',
      'A softer way to stay on top of your money.': 'طريقة ألطف لمتابعة أموالك.',
      'Browse by month': 'تصفح حسب الشهر',
      'No expenses in': 'لا توجد مصروفات في',
      'yet.': 'بعد.',
      'Savings coach': 'مساعد الادخار',
      'No spending recorded yet. Add expenses to get a personalized saving tip.': 'لم يتم تسجيل أي إنفاق بعد. أضف مصروفات للحصول على نصيحة ادخار مخصصة.',
      'Remaining salary': 'الراتب المتبقي',
      'Add expenses to see your monthly breakdown.': 'أضف مصروفات لرؤية تفاصيل إنفاقك الشهري.',
      'My installments': 'دفعاتي',
      'Keep upcoming payments in sight.': 'تابع دفعاتك القادمة بسهولة.',
      'due each month': 'مستحقة كل شهر',
      'No installments yet': 'لا توجد دفعات بعد',
      'Tap + to add your first payment plan.': 'اضغط + لإضافة أول خطة دفع.',
      'payments': 'دفعات',
      'Due in': 'تستحق خلال',
      'days': 'يوماً',
      'Complete': 'مكتمل',
      'Mark paid': 'تحديد كمدفوع',
      'expense calendar': 'تقويم المصروفات',
      'A little view of where your money blooms each month.': 'نظرة على أماكن إنفاق أموالك كل شهر.',
      'Delete expense?': 'حذف المصروف؟',
      'Cancel': 'إلغاء',
      'Delete': 'حذف',
      'Delete installment?': 'حذف الدفعة؟',
      'Payment marked as complete.': 'تم تحديد الدفعة كمكتملة.',
      'Edit': 'تعديل',
      'Edit installment': 'تعديل الدفعة',
      'Edit expense': 'تعديل المصروف',
      'Expense actions': 'إجراءات المصروف',
      'Monthly salary': 'الراتب الشهري',
      'Take-home amount': 'المبلغ المستلم',
      'Save salary': 'حفظ الراتب',
      'What are you paying for?': 'ما الذي تدفع مقابله؟',
      'Monthly amount': 'المبلغ الشهري',
      'Total months': 'إجمالي الأشهر',
      'Save changes': 'حفظ التغييرات',
      'Add shared money': 'إضافة مال مشترك',
      'overview': 'نظرة عامة',
      'Remove': 'إزالة',
      'from your expenses?': 'من مصروفاتك؟',
      'from your payment plans?': 'من خطط الدفع؟',
      'mo': 'شهر',
      'of': 'من',
    };
  }

    String _t(String value) => AppLocale.text(value);

class DeviceData {
  final double salary;
  final List<Expense> expenses;
  final List<Installment> installments;
  final List<BorrowedMoney> borrowedMoney;
  final String currency;
  final String language;
  const DeviceData({required this.salary, required this.expenses, required this.installments, required this.borrowedMoney, this.currency = 'THB', this.language = 'English'});

  Map<String, dynamic> toJson() => {
        'salary': salary,
        'expenses': expenses.map((item) => item.toJson()).toList(),
        'installments': installments.map((item) => item.toJson()).toList(),
        'borrowedMoney': borrowedMoney.map((item) => item.toJson()).toList(),
        'currency': currency,
        'language': language,
      };

  factory DeviceData.fromJson(Map<String, dynamic> json) => DeviceData(
        salary: (json['salary'] as num?)?.toDouble() ?? 3000,
        expenses: ((json['expenses'] as List?) ?? [])
            .whereType<Map>()
            .map((item) => Expense.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
        installments: ((json['installments'] as List?) ?? [])
            .whereType<Map>()
            .map((item) => Installment.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
            borrowedMoney: ((json['borrowedMoney'] as List?) ?? [])
            .whereType<Map>()
            .map((item) => BorrowedMoney.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
            currency: json['currency'] as String? ?? 'THB',
            language: json['language'] as String? ?? 'English',
      );
}

class CloudSyncConfig {
  final bool enabled;
  final String email;

  const CloudSyncConfig({required this.enabled, required this.email});

  factory CloudSyncConfig.empty() => const CloudSyncConfig(enabled: false, email: '');
}

class CloudSyncStorage {
  static const _enabledKey = 'penny_petal_cloud_sync_enabled';
  static const _emailKey = 'penny_petal_cloud_email';

  static Future<CloudSyncConfig> load() async {
    final preferences = await SharedPreferences.getInstance();
    final email = (preferences.getString(_emailKey) ?? '').trim();
    final enabled = preferences.getBool(_enabledKey) ?? false;
    return CloudSyncConfig(enabled: enabled && email.isNotEmpty, email: email);
  }

  static Future<void> save({required bool enabled, required String email}) async {
    final preferences = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim();
    await preferences.setBool(_enabledKey, enabled && normalizedEmail.isNotEmpty);
    await preferences.setString(_emailKey, normalizedEmail);
  }
}

class DeviceDataApi {
  static const _storageKey = 'penny_petal_device_data';
  static const _deviceIdKey = 'penny_petal_device_id';
  static const _apiBaseUrl = String.fromEnvironment('BUDGET_API_URL');

  static Uri? _apiUri(String path) {
    if (kIsWeb) return Uri.base.resolve(path);
    if (_apiBaseUrl.isEmpty) return null;
    final baseUrl = _apiBaseUrl;
    return Uri.parse(baseUrl).resolve(path);
  }

  static Future<Map<String, String>> _deviceHeaders() async {
    final config = await CloudSyncStorage.load();
    final preferences = await SharedPreferences.getInstance();
    var accountId = config.enabled ? config.email.toLowerCase() : getOrCreateDeviceId();
    if (!config.enabled && accountId.isEmpty) {
      accountId = preferences.getString(_deviceIdKey) ?? '';
      if (accountId.isEmpty) {
        accountId = List.generate(24, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0')).join();
        await preferences.setString(_deviceIdKey, accountId);
      }
    }
    return {'x-device-id': accountId};
  }

  static Future<DeviceData?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final localJson = preferences.getString(_storageKey);
    final cloudEnabled = (await CloudSyncStorage.load()).enabled;
    if (!cloudEnabled && localJson != null) {
      try {
        return DeviceData.fromJson(jsonDecode(localJson) as Map<String, dynamic>);
      } on Exception catch (error) {
        debugPrint('Local data load failed: $error');
      }
    }
    try {
      final apiUri = _apiUri('/api/data');
      if (apiUri != null) {
        final response = await http.get(apiUri, headers: await _deviceHeaders());
        if (response.statusCode == 200) {
          final data = DeviceData.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
          await preferences.setString(_storageKey, jsonEncode(data.toJson()));
          return data;
        }
      }
    } on Exception catch (error) {
      debugPrint('Device data load failed: $error');
    }
    if (localJson != null) {
      try {
        return DeviceData.fromJson(jsonDecode(localJson) as Map<String, dynamic>);
      } on Exception catch (error) {
        debugPrint('Local data fallback failed: $error');
      }
    }
    return null;
  }

  static Future<void> save(DeviceData data) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, jsonEncode(data.toJson()));
    try {
      final apiUri = _apiUri('/api/data');
      if (apiUri != null) {
        await http.put(
          apiUri,
          headers: {'content-type': 'application/json', ...await _deviceHeaders()},
          body: jsonEncode(data.toJson()),
        );
      }
    } on Exception catch (error) {
      debugPrint('Device data save failed: $error');
    }
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;
  int selectedMonth = DateTime.now().month;
  double salary = 3000;
  final expenses = <Expense>[];
  final installments = <Installment>[];
  final borrowedMoney = <BorrowedMoney>[];
  String currency = 'THB';
  String language = 'English';
  bool loaded = false;
  bool startupOptionsShown = false;
  bool cloudSyncEnabled = false;
  String cloudEmail = '';

  double get spent => expenses.fold(0.0, (total, expense) => total + expense.amount) +
      installments.fold(0, (total, installment) => total + installment.paidMonths * installment.monthlyAmount);
  double get remaining => salary - spent;

  @override
  void initState() {
    super.initState();
    ActivityLogger.log('page_visit', 'budget');
    _loadDeviceData();
  }

  Future<void> _loadDeviceData() async {
    final config = await CloudSyncStorage.load();
    final data = await DeviceDataApi.load();
    if (!mounted) return;
    if (data != null) {
      setState(() {
        salary = data.salary;
        expenses
          ..clear()
          ..addAll(data.expenses);
        installments
          ..clear()
          ..addAll(data.installments);
        borrowedMoney
          ..clear()
          ..addAll(data.borrowedMoney);
        currency = data.currency;
        language = data.language;
      });
    }
    AppLocale.language = language;
    setState(() {
      cloudSyncEnabled = config.enabled;
      cloudEmail = config.email;
      loaded = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _showStartupOptions());
  }

  void _saveDeviceData() {
    unawaited(DeviceDataApi.save(DeviceData(salary: salary, expenses: expenses, installments: installments, borrowedMoney: borrowedMoney, currency: currency, language: language)));
  }

  Future<void> _showStartupOptions() async {
    if (!mounted || startupOptionsShown) return;
    startupOptionsShown = true;
    final result = await showDialog<StartupOptions>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StartupOptionsDialog(
        currency: currency,
        language: language,
        cloudSyncEnabled: cloudSyncEnabled,
        cloudEmail: cloudEmail,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        currency = result.currency;
        language = result.language;
        cloudSyncEnabled = result.cloudSyncEnabled;
        cloudEmail = result.cloudEmail;
        AppLocale.language = language;
      });
      unawaited(CloudSyncStorage.save(enabled: cloudSyncEnabled, email: cloudEmail));
      _saveDeviceData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!loaded) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlyingMoneyLogo(size: 112),
                  SizedBox(height: 18),
                  Text('Penny Petal'),
                ],
              ),
            ),
          );
        }
        final wide = constraints.maxWidth >= 720;
        final page = currentIndex == 0
            ? BudgetPage(
                salary: salary,
                remaining: remaining,
                spent: spent,
                expenses: expenses,
                selectedMonth: selectedMonth,
                currency: currency,
                onMonthChanged: (month) {
                  setState(() => selectedMonth = month);
                  ActivityLogger.log('action', 'view_month_${month.toString().padLeft(2, '0')}');
                },
                onAdd: _addExpense,
                onEdit: _editExpense,
                onDelete: _deleteExpense,
                onEditSalary: _editSalary,
              )
            : currentIndex == 1
                ? InstallmentsPage(
                    installments: installments,
                    onAdd: _addInstallment,
                    onPay: _payInstallment,
                    onEdit: _editInstallment,
                    onDelete: _deleteInstallment,
                  )
                : currentIndex == 2
                  ? DailyCalendarPage(expenses: expenses, onAdd: _addExpenseForDate)
                  : currentIndex == 3
                    ? CurrencyPage()
                    : BorrowedMoneyPage(
                      records: borrowedMoney,
                      onAdd: _addBorrowedMoney,
                      onToggleSettled: _toggleBorrowedMoney,
                      onDelete: _deleteBorrowedMoney,
                      );
        return Scaffold(
          body: Stack(children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [CuteBudgetApp.background, const Color(0xFFFFF1F4), const Color(0xFFFFF8E9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  ),
                ),
              ),
            const Positioned(top: 28, right: 30, child: Opacity(opacity: 0.12, child: Icon(Icons.local_florist, size: 88, color: CuteBudgetApp.lavender))),
            const Positioned(bottom: 90, left: 12, child: Opacity(opacity: 0.09, child: Icon(Icons.auto_awesome, size: 64, color: CuteBudgetApp.blush))),
            Row(children: [
              if (wide) _rail(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 360),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0.035, 0), end: Offset.zero).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Directionality(
                    textDirection: language == 'Arabic' ? TextDirection.rtl : TextDirection.ltr,
                    child: KeyedSubtree(key: ValueKey('$currentIndex-$language'), child: page),
                  ),
                ),
              ),
            ]),
          ]),
          bottomNavigationBar: wide ? null : NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              setState(() => currentIndex = index);
              ActivityLogger.log('page_visit', _pageName(index));
            },
            destinations: [
              NavigationDestination(icon: const Icon(Icons.local_florist_outlined), selectedIcon: const Icon(Icons.local_florist), label: _t('Budget')),
              NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long), label: _t('Payments')),
              NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: _t('Daily')),
              NavigationDestination(icon: const Icon(Icons.currency_exchange_outlined), selectedIcon: const Icon(Icons.currency_exchange), label: _t('Exchange')),
              NavigationDestination(icon: const Icon(Icons.handshake_outlined), selectedIcon: const Icon(Icons.handshake), label: _t('Shared')),
            ],
          ),
        );
      },
    );
  }

  Widget _rail() => NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
          ActivityLogger.log('page_visit', _pageName(index));
        },
        labelType: NavigationRailLabelType.all,
        backgroundColor: Colors.white,
        selectedIconTheme: const IconThemeData(color: CuteBudgetApp.lavender),
        selectedLabelTextStyle: const TextStyle(color: CuteBudgetApp.ink, fontWeight: FontWeight.w700),
        destinations: [
          NavigationRailDestination(icon: Icon(Icons.local_florist_outlined), selectedIcon: Icon(Icons.local_florist), label: Text(_t('Budget'))),
          NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text(_t('Payments'))),
          NavigationRailDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: Text(_t('Daily'))),
          NavigationRailDestination(icon: Icon(Icons.currency_exchange_outlined), selectedIcon: Icon(Icons.currency_exchange), label: Text(_t('Exchange'))),
          NavigationRailDestination(icon: Icon(Icons.handshake_outlined), selectedIcon: Icon(Icons.handshake), label: Text(_t('Shared'))),
        ],
      );

  Future<void> _addExpense() async {
    await _addExpenseForDate(DateTime(DateTime.now().year, selectedMonth, 1));
  }

  Future<void> _addExpenseForDate(DateTime date) async {
    final result = await showDialog<Expense>(
      context: context,
      builder: (_) => AddExpenseDialog(initialMonth: date.month, initialDate: date),
    );
    if (result != null) {
      setState(() => expenses.insert(0, result));
      SoundEffects.expenseAdded();
      _saveDeviceData();
      ActivityLogger.log('action', 'add_expense');
    }
  }

  Future<void> _editExpense(Expense expense) async {
    final result = await showDialog<Expense>(
      context: context,
      builder: (_) => AddExpenseDialog(initialMonth: expense.month, initial: expense),
    );
    if (result != null) {
      setState(() {
        final index = expenses.indexOf(expense);
        if (index >= 0) expenses[index] = result;
      });
      _saveDeviceData();
      ActivityLogger.log('action', 'edit_expense');
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Delete expense?')),
        content: Text('${_t('Remove')} ${expense.title} ${_t('from your expenses?')}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('Delete'))),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => expenses.remove(expense));
      _saveDeviceData();
      ActivityLogger.log('action', 'delete_expense');
    }
  }

  Future<void> _editSalary() async {
    final result = await showDialog<double>(
      context: context,
      builder: (_) => SalaryDialog(initialSalary: salary),
    );
    if (result != null) {
      setState(() => salary = result);
      _saveDeviceData();
      ActivityLogger.log('action', 'edit_salary');
    }
  }

  Future<void> _addInstallment() async {
    final result = await showDialog<Installment>(context: context, builder: (_) => const AddInstallmentDialog());
    if (result != null) {
      setState(() => installments.add(result));
      _saveDeviceData();
      ActivityLogger.log('action', 'add_installment');
    }
  }

  Future<void> _editInstallment(Installment installment) async {
    final result = await showDialog<Installment>(
      context: context,
      builder: (_) => AddInstallmentDialog(initial: installment),
    );
    if (result != null) {
      setState(() {
        final index = installments.indexOf(installment);
        if (index >= 0) installments[index] = result;
      });
      _saveDeviceData();
      ActivityLogger.log('action', 'edit_installment');
    }
  }

  Future<void> _deleteInstallment(Installment installment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Delete installment?')),
        content: Text('${_t('Remove')} ${installment.title} ${_t('from your payment plans?')}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_t('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(_t('Delete'))),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => installments.remove(installment));
      _saveDeviceData();
      ActivityLogger.log('action', 'delete_installment');
    }
  }

  void _payInstallment(Installment installment) {
    if (installment.paidMonths >= installment.totalMonths) return;
    setState(() => installment.paidMonths++);
    SoundEffects.paymentMarked();
    _saveDeviceData();
    ActivityLogger.log('action', 'mark_installment_paid');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Payment marked as complete.'))));
  }

  Future<void> _addBorrowedMoney() async {
    final result = await showDialog<BorrowedMoney>(context: context, builder: (_) => const BorrowedMoneyDialog());
    if (result != null) {
      setState(() => borrowedMoney.insert(0, result));
      _saveDeviceData();
    }
  }

  void _toggleBorrowedMoney(BorrowedMoney record) {
    final index = borrowedMoney.indexOf(record);
    if (index >= 0) {
      setState(() => borrowedMoney[index] = BorrowedMoney(record.person, record.amount, record.isLent, record.note, !record.settled));
      _saveDeviceData();
    }
  }

  void _deleteBorrowedMoney(BorrowedMoney record) {
    setState(() => borrowedMoney.remove(record));
    _saveDeviceData();
  }

  String _pageName(int index) => const ['budget', 'installments', 'daily', 'exchange', 'shared'][index];
}

class PageFrame extends StatelessWidget {
  final Widget child;
  const PageFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            width: double.infinity,
            height: constraints.maxHeight,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
}

class FlyingMoneyLogo extends StatelessWidget {
  final double size;

  const FlyingMoneyLogo({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: size * .15, left: size * .04, child: _motionLine(size * .25)),
            Positioned(top: size * .27, left: size * .01, child: _motionLine(size * .18)),
            Transform.rotate(angle: -.22, child: _bill(const Color(0xFFA8DDB8), const Color(0xFF6EAE83), size * .62)),
            Transform.translate(
              offset: Offset(size * .08, size * .05),
              child: Transform.rotate(angle: .18, child: _bill(const Color(0xFFFFCF89), const Color(0xFFD59A43), size * .62)),
            ),
          ],
        ),
      );

  Widget _motionLine(double width) => Container(
        width: width,
        height: 4,
        decoration: BoxDecoration(color: const Color(0xFFFFB9C8), borderRadius: BorderRadius.circular(4)),
      );

  Widget _bill(Color fill, Color accent, double width) => Container(
        width: width,
        height: width * .62,
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(10)),
        child: Center(
          child: Container(
            width: width * .27,
            height: width * .27,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Text(r'$', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
      );
}

class _ScrollWithArrows extends StatelessWidget {
  final Widget child;

  const _ScrollWithArrows({required this.child});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(physics: const BouncingScrollPhysics(), child: child);
}

class BudgetPage extends StatelessWidget {
  final double salary;
  final double remaining;
  final double spent;
  final List<Expense> expenses;
  final int selectedMonth;
  final String currency;
  final ValueChanged<int> onMonthChanged;
  final VoidCallback onAdd;
  final ValueChanged<Expense> onEdit;
  final ValueChanged<Expense> onDelete;
  final VoidCallback onEditSalary;

  const BudgetPage({
    super.key,
    required this.salary,
    required this.remaining,
    required this.spent,
    required this.expenses,
    required this.selectedMonth,
    required this.currency,
    required this.onMonthChanged,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onEditSalary,
  });

  @override
  Widget build(BuildContext context) {
    final monthExpenses = expenses.where((expense) => expense.month == selectedMonth).toList();
    return PageFrame(
        child: _ScrollWithArrows(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: CuteBudgetApp.blush, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.local_florist, color: CuteBudgetApp.ink, size: 20),
            ),
            const SizedBox(width: 11),
            Text('${_monthName(selectedMonth)} ${_t('overview')}', style: Theme.of(context).textTheme.headlineSmall),
          ]),
          const SizedBox(height: 4),
          Text(_t('A softer way to stay on top of your money.'), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 22),
          SavingsCoach(expenses: monthExpenses, salary: salary),
          const SizedBox(height: 16),
          SalaryCard(
            salary: salary,
            remaining: remaining,
            spent: spent,
            currency: currency,
            onEdit: onEditSalary,
          ),
          const SizedBox(height: 24),
          MonthlyPieChart(expenses: monthExpenses),
          const SizedBox(height: 24),
          Text(_t('Browse by month'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final month = index + 1;
                return ChoiceChip(
                  label: Text(_monthShortName(month)),
                  selected: month == selectedMonth,
                  onSelected: (_) => onMonthChanged(month),
                  selectedColor: CuteBudgetApp.lavender,
                  labelStyle: TextStyle(
                    color: month == selectedMonth ? Colors.white : CuteBudgetApp.ink,
                    fontWeight: FontWeight.w700,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${_monthName(selectedMonth)} ${_t('expenses')}', style: Theme.of(context).textTheme.titleLarge),
            IconButton.filledTonal(onPressed: onAdd, icon: const Icon(Icons.add), tooltip: 'Add expense'),
          ]),
          const SizedBox(height: 10),
          if (monthExpenses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text('${_t('No expenses in')} ${_monthName(selectedMonth)} ${_t('yet.')}'),
            )
          else
            ...monthExpenses.map(
              (expense) => ExpenseTile(
                expense: expense,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            ),
        ]),
        ),
      );
  }

  String _monthName(int month) => _t(const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ][month - 1]);

  String _monthShortName(int month) => const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][month - 1];
}

    class SavingsCoach extends StatelessWidget {
      final List<Expense> expenses;
      final double salary;

      const SavingsCoach({super.key, required this.expenses, required this.salary});

      @override
      Widget build(BuildContext context) {
        final total = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
        final categoryTotals = <String, double>{};
        for (final expense in expenses) {
          categoryTotals.update(expense.category, (value) => value + expense.amount, ifAbsent: () => expense.amount);
        }
        final topCategory = categoryTotals.entries.isEmpty
            ? null
            : (categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first;
        final spendingRate = salary <= 0 ? 0.0 : total / salary;
        final suggestion = _suggestion(total, spendingRate, topCategory);
        final accent = spendingRate > 0.8 ? const Color(0xFFFFB3A7) : const Color(0xFFCFE7D0);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4D9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withAlpha(180)),
            boxShadow: [BoxShadow(color: const Color(0xFFFFD7DF).withAlpha(70), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: CuteBudgetApp.ink, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_t('Savings coach'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(suggestion, style: Theme.of(context).textTheme.bodyMedium),
              if (topCategory != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${topCategory.key}: ฿${topCategory.value.toStringAsFixed(2)}  |  ${total == 0 ? 0 : (topCategory.value / total * 100).round()}% of this month',
                  style: const TextStyle(color: CuteBudgetApp.ink, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ])),
          ]),
        );
      }

      String _suggestion(double total, double spendingRate, MapEntry<String, double>? topCategory) {
        if (expenses.isEmpty) return _t('No spending recorded yet. Add expenses to get a personalized saving tip.');
        if (spendingRate > 0.8) return AppLocale.language == 'Arabic' ? 'استخدمت ${(spendingRate * 100).round()}٪ من راتبك. أوقف المشتريات غير الضرورية وحدد سقفاً أسبوعياً للإنفاق.' : 'You have used ${(spendingRate * 100).round()}% of your salary. Pause non-essential purchases and set a weekly spending cap.';
        if (topCategory != null && total > 0 && topCategory.value / total >= 0.45) return AppLocale.language == 'Arabic' ? 'معظم إنفاقك على ${topCategory.key}. جرب خياراً أقل تكلفة هذا الأسبوع وحول الفرق إلى الادخار.' : 'Most spending is in ${topCategory.key}. Try one lower-cost swap this week and move the difference to savings.';
        if (spendingRate <= 0.5) return AppLocale.language == 'Arabic' ? 'وتيرة رائعة. فكر في تحويل 10٪ من راتبك إلى الادخار قبل إنفاق الباقي.' : 'Lovely pace. Consider moving 10% of your salary to savings before spending the rest.';
        return AppLocale.language == 'Arabic' ? 'أنت تسير بشكل جيد. راجع فئتك الأعلى قبل مشترياتك القادمة واترك هامشاً صغيراً دون إنفاق.' : 'You are on a steady track. Review your top category before your next purchase and keep a small buffer untouched.';
      }
    }

class SalaryCard extends StatelessWidget {
  final double salary;
  final double remaining;
  final double spent;
  final String currency;
  final VoidCallback onEdit;
  const SalaryCard({
    super.key,
    required this.salary,
    required this.remaining,
    required this.spent,
    required this.currency,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final progress = salary == 0 ? 0.0 : (remaining / salary).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFD5DF), Color(0xFFFFE9D8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: CuteBudgetApp.blush.withAlpha(90), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Remaining salary', style: TextStyle(color: CuteBudgetApp.ink, fontWeight: FontWeight.w600)),
          Row(children: [
            IconButton(
              onPressed: onEdit,
              tooltip: 'Edit monthly salary',
              icon: const Icon(Icons.edit_outlined, color: CuteBudgetApp.ink),
            ),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withAlpha(140), shape: BoxShape.circle), child: const Icon(Icons.payments_outlined, color: CuteBudgetApp.ink)),
          ]),
        ]),
        const SizedBox(height: 5),
        Text(_money(remaining, currency), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 30)),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white70, color: CuteBudgetApp.lavender)),
        const SizedBox(height: 8),
        Text('${(progress * 100).round()}% remains  |  ${_money(spent, currency)} spent of ${_money(salary, currency)}', style: const TextStyle(color: CuteBudgetApp.muted, fontSize: 12)),
      ]),
    );
  }
}

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final ValueChanged<Expense> onEdit;
  final ValueChanged<Expense> onDelete;
  const ExpenseTile({super.key, required this.expense, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: expense.color, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: Colors.white.withAlpha(180), borderRadius: BorderRadius.circular(14)), child: Icon(expense.icon, color: CuteBudgetApp.ink)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(expense.title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 3), Text(expense.category, style: Theme.of(context).textTheme.bodyMedium)])),
          Text('-฿${expense.amount.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
          PopupMenuButton<String>(
            tooltip: 'Expense actions',
            onSelected: (action) {
              if (action == 'edit') onEdit(expense);
              if (action == 'delete') onDelete(expense);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ]),
      );
}

class MonthlyPieChart extends StatelessWidget {
  final List<Expense> expenses;
  const MonthlyPieChart({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(expense.category, (value) => value + expense.amount, ifAbsent: () => expense.amount);
    }
    final total = totals.values.fold(0.0, (sum, amount) => sum + amount);
    final colors = [CuteBudgetApp.lavender, const Color(0xFFFF9E8F), const Color(0xFF8CC8A5), const Color(0xFFF4C95D), const Color(0xFF73B9D6), const Color(0xFFB58BC4)];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: Colors.white.withAlpha(180), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_t('Monthly spending'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        if (total == 0)
          Text(_t('Add expenses to see your monthly breakdown.'))
        else
          Row(children: [
            SizedBox(width: 132, height: 132, child: CustomPaint(painter: _PieChartPainter(values: totals.values.toList(), colors: colors))),
            const SizedBox(width: 18),
            Expanded(child: Wrap(spacing: 12, runSpacing: 9, children: totals.entries.toList().asMap().entries.map((entry) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[entry.key % colors.length], shape: BoxShape.circle)), const SizedBox(width: 6), Text('${entry.value.key} ${(entry.value.value / total * 100).round()}%', style: const TextStyle(fontSize: 12, color: CuteBudgetApp.ink))])).toList())),
          ]),
      ]),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  _PieChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (sum, value) => sum + value);
    var start = -3.141592653589793 / 2;
    final rect = Offset.zero & size;
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] / total * 2 * 3.141592653589793;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = colors[index % colors.length]);
      start += sweep;
    }
    canvas.drawCircle(size.center(Offset.zero), size.shortestSide * 0.27, Paint()..color = const Color(0xFFFFFAF8));
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) => oldDelegate.values != values;
}

class InstallmentsPage extends StatelessWidget {
  final List<Installment> installments;
  final VoidCallback onAdd;
  final ValueChanged<Installment> onPay;
  final ValueChanged<Installment> onEdit;
  final ValueChanged<Installment> onDelete;
  const InstallmentsPage({
    super.key,
    required this.installments,
    required this.onAdd,
    required this.onPay,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final monthlyTotal = installments.fold(0.0, (total, item) => total + item.monthlyAmount);
    return PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_t('My installments'), style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 4), Text(_t('Keep upcoming payments in sight.'), style: Theme.of(context).textTheme.bodyMedium)])),
        IconButton.filledTonal(onPressed: onAdd, icon: const Icon(Icons.add), tooltip: 'Add installment'),
      ]),
      const SizedBox(height: 18),
      Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE9F3E3), borderRadius: BorderRadius.circular(18)), child: Row(children: [const Icon(Icons.calendar_month_outlined, color: CuteBudgetApp.ink), const SizedBox(width: 12), Text('฿${monthlyTotal.toStringAsFixed(2)} ${_t('due each month')}', style: Theme.of(context).textTheme.titleMedium)])),
      const SizedBox(height: 16),
      Expanded(
        child: installments.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.receipt_long_outlined, size: 48, color: CuteBudgetApp.lavender),
                    const SizedBox(height: 12),
                    Text(_t('No installments yet'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(_t('Tap + to add your first payment plan.'), style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              )
            : ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: installments.length,
                itemBuilder: (_, index) => InstallmentCard(
                  installment: installments[index],
                  onPay: onPay,
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ),
      ),
    ]));
  }
}

class InstallmentCard extends StatelessWidget {
  final Installment installment;
  final ValueChanged<Installment> onPay;
  final ValueChanged<Installment> onEdit;
  final ValueChanged<Installment> onDelete;
  const InstallmentCard({
    super.key,
    required this.installment,
    required this.onPay,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final progress = installment.paidMonths / installment.totalMonths;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: installment.color, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white.withAlpha(170), borderRadius: BorderRadius.circular(14)), child: Icon(installment.icon, color: CuteBudgetApp.ink)),
          const SizedBox(width: 12),
          Expanded(child: Text(installment.title, style: Theme.of(context).textTheme.titleMedium)),
          Text('฿${installment.monthlyAmount.toStringAsFixed(2)} / ${_t('mo')}', style: Theme.of(context).textTheme.titleMedium),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') onEdit(installment);
              if (value == 'delete') onDelete(installment);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit installment')),
              PopupMenuItem(value: 'delete', child: Text('Delete installment')),
            ],
          ),
        ]),
        const SizedBox(height: 18),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white, color: CuteBudgetApp.lavender)),
        const SizedBox(height: 11),
        Row(children: [Expanded(child: Text('${installment.paidMonths} ${_t('of')} ${installment.totalMonths} ${_t('payments')}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12))), Text('${_t('Due in')} ${installment.daysUntilDue} ${_t('days')}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: CuteBudgetApp.ink))]),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: installment.paidMonths == installment.totalMonths ? null : () => onPay(installment), icon: const Icon(Icons.check_circle_outline, size: 18), label: Text(_t(installment.paidMonths == installment.totalMonths ? 'Complete' : 'Mark paid')))),
      ]),
    );
  }
}

class YearCalendarPage extends StatelessWidget {
  final List<Expense> expenses;

  const YearCalendarPage({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final monthlyTotals = List<double>.filled(12, 0);
    for (final expense in expenses) {
      if (expense.month >= 1 && expense.month <= 12) {
        monthlyTotals[expense.month - 1] += expense.amount;
      }
    }
    final yearTotal = monthlyTotals.fold(0.0, (total, amount) => total + amount);

    return PageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$year ${_t('expense calendar')}', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(_t('A little view of where your money blooms each month.'), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFE9F3E3), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(Icons.auto_graph_outlined, color: CuteBudgetApp.ink),
                const SizedBox(width: 12),
                Text('฿${yearTotal.toStringAsFixed(2)} ${_t('spent this year')}', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 112,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final isCurrentMonth = index + 1 == DateTime.now().month;
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isCurrentMonth ? CuteBudgetApp.blush : const Color(0xFFF4EFFB),
                    borderRadius: BorderRadius.circular(18),
                    border: isCurrentMonth ? Border.all(color: CuteBudgetApp.lavender, width: 1.5) : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_monthName(index + 1), style: Theme.of(context).textTheme.titleMedium),
                          if (isCurrentMonth) const Icon(Icons.favorite, size: 16, color: CuteBudgetApp.lavender),
                        ],
                      ),
                      Text(
                        '฿${monthlyTotals[index].toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17),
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

  String _monthName(int month) => _t(const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ][month - 1]);
}

class DailyCalendarPage extends StatefulWidget {
  final List<Expense> expenses;
  final ValueChanged<DateTime> onAdd;

  const DailyCalendarPage({super.key, required this.expenses, required this.onAdd});

  @override
  State<DailyCalendarPage> createState() => _DailyCalendarPageState();
}

class _DailyCalendarPageState extends State<DailyCalendarPage> {
  DateTime visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final days = List.generate(firstDay.weekday - 1 + DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day, (index) => index < firstDay.weekday - 1 ? null : DateTime(visibleMonth.year, visibleMonth.month, index - firstDay.weekday + 2));
    final selectedExpenses = widget.expenses.where((expense) => _sameDay(expense.date, selectedDate)).toList();
    final selectedTotal = selectedExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
    return PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_t('Daily expenses'), style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 4), Text(_t('Choose a day and keep every purchase visible.'), style: Theme.of(context).textTheme.bodyMedium)]),
        IconButton.filledTonal(onPressed: () => widget.onAdd(selectedDate), icon: const Icon(Icons.add), tooltip: 'Add expense'),
      ]),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(onPressed: () => setState(() => visibleMonth = DateTime(visibleMonth.year, visibleMonth.month - 1)), icon: const Icon(Icons.chevron_left), tooltip: _t('Previous month')), Text('${_monthName(visibleMonth.month)} ${visibleMonth.year}', style: Theme.of(context).textTheme.titleLarge), IconButton(onPressed: () => setState(() => visibleMonth = DateTime(visibleMonth.year, visibleMonth.month + 1)), icon: const Icon(Icons.chevron_right), tooltip: _t('Next month'))]),
      const SizedBox(height: 10),
      Row(children: [for (final day in (AppLocale.language == 'Arabic' ? ['إث', 'ث', 'أر', 'خ', 'ج', 'س', 'ح'] : ['M', 'T', 'W', 'T', 'F', 'S', 'S'])) Expanded(child: Center(child: Text(day, style: const TextStyle(fontWeight: FontWeight.w800, color: CuteBudgetApp.muted))))]),
      const SizedBox(height: 6),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: days.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 44), itemBuilder: (context, index) { final day = days[index]; if (day == null) return const SizedBox.shrink(); final active = _sameDay(day, selectedDate); final hasExpense = widget.expenses.any((expense) => _sameDay(expense.date, day)); return GestureDetector(onTap: () => setState(() => selectedDate = day), child: Container(margin: const EdgeInsets.all(3), decoration: BoxDecoration(color: active ? CuteBudgetApp.lavender : hasExpense ? CuteBudgetApp.blush : Colors.white70, shape: BoxShape.circle), child: Center(child: Text('${day.day}', style: TextStyle(color: active ? Colors.white : CuteBudgetApp.ink, fontWeight: FontWeight.w700))))); }),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('${_dateLabel(selectedDate)} expenses', style: Theme.of(context).textTheme.titleLarge), Text('฿${selectedTotal.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium)]),
      const SizedBox(height: 10),
      Expanded(child: selectedExpenses.isEmpty ? Center(child: Text(_t('Nothing recorded for this day.'), style: Theme.of(context).textTheme.bodyMedium)) : ListView(children: selectedExpenses.map((expense) => ExpenseTile(expense: expense, onEdit: (_) {}, onDelete: (_) {})).toList())),
    ]));
  }

  bool _sameDay(DateTime left, DateTime right) => left.year == right.year && left.month == right.month && left.day == right.day;
  String _dateLabel(DateTime value) => '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  String _monthName(int month) => _t(const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][month - 1]);
}

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});
  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  final amount = TextEditingController(text: '1');
  String from = 'USD';
  String to = 'THB';
  static const _fallbackRates = {'USD': 1.0, 'EUR': 0.92, 'GBP': 0.78, 'JPY': 154.0, 'THB': 35.2, 'AUD': 1.53, 'CAD': 1.38, 'SGD': 1.30, 'SAR': 3.75};
  Map<String, double> rates = _fallbackRates;
  DateTime? ratesUpdatedAt;
  bool loadingRates = false;
  String? rateError;

  @override
  void initState() {
    super.initState();
    _refreshRates();
  }

  Future<void> _refreshRates() async {
    if (loadingRates) return;
    setState(() {
      loadingRates = true;
      rateError = null;
    });
    try {
      final response = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('Exchange-rate service returned ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final sourceRates = body['rates'] as Map<String, dynamic>?;
      if (sourceRates == null) throw const FormatException('Missing exchange rates');
      final liveRates = <String, double>{};
      for (final code in _fallbackRates.keys) {
        final rate = (sourceRates[code] as num?)?.toDouble();
        if (rate == null || rate <= 0) throw FormatException('Missing rate for $code');
        liveRates[code] = rate;
      }
      final updatedUnix = (body['time_last_update_unix'] as num?)?.toInt();
      if (!mounted) return;
      setState(() {
        rates = liveRates;
        ratesUpdatedAt = updatedUnix == null
            ? DateTime.now().toUtc()
            : DateTime.fromMillisecondsSinceEpoch(updatedUnix * 1000, isUtc: true);
      });
    } on Exception catch (error) {
      if (mounted) setState(() => rateError = 'Live rates unavailable. Using the last available rates.');
      debugPrint('Exchange-rate refresh failed: $error');
    } finally {
      if (mounted) setState(() => loadingRates = false);
    }
  }

  @override
  void dispose() { amount.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final value = (double.tryParse(amount.text) ?? 0) * rates[to]! / rates[from]!;
    final status = rateError ?? (ratesUpdatedAt == null ? 'Loading live rates...' : 'Rates updated ${_rateTimeLabel(ratesUpdatedAt!)}');
    return PageFrame(child: ListView(children: [Row(children: [SizedBox(width: 42, height: 42, child: DecoratedBox(decoration: BoxDecoration(color: CuteBudgetApp.blush, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.currency_exchange_outlined, color: CuteBudgetApp.ink, size: 22))), const SizedBox(width: 11), Expanded(child: Text(_t('Global exchange'), style: Theme.of(context).textTheme.headlineSmall)), IconButton(onPressed: loadingRates ? null : _refreshRates, icon: loadingRates ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh), tooltip: 'Refresh exchange rates')]), const SizedBox(height: 4), Text(_t('Quick conversions across everyday currencies.'), style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 8), Text(status, style: const TextStyle(color: CuteBudgetApp.muted, fontSize: 12)), const SizedBox(height: 14), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: _t('Amount'))), const SizedBox(height: 14), Row(children: [Expanded(child: _currencyMenu(_t('From'), from, (value) => setState(() => from = value!))), const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.swap_horiz)), Expanded(child: _currencyMenu(_t('To'), to, (value) => setState(() => to = value!)))]), const SizedBox(height: 22), Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFE9F3E3), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${amount.text} $from', style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 6), Text('${value.toStringAsFixed(2)} $to', style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 8), Text(_t('Indicative rates, refreshed for quick planning.'), style: const TextStyle(color: CuteBudgetApp.muted, fontSize: 12))])), const SizedBox(height: 24), Text(_t('Supported currencies'), style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 8, children: rates.keys.map((code) => Chip(label: Text(code))).toList())]));
  }

  String _rateTimeLabel(DateTime value) => '${value.toLocal().day.toString().padLeft(2, '0')}/${value.toLocal().month.toString().padLeft(2, '0')} ${value.toLocal().hour.toString().padLeft(2, '0')}:${value.toLocal().minute.toString().padLeft(2, '0')}';

  Widget _currencyMenu(String label, String value, ValueChanged<String?> onChanged) => DropdownButtonFormField<String>(initialValue: value, decoration: InputDecoration(labelText: label), items: rates.keys.map((code) => DropdownMenuItem(value: code, child: Text(code))).toList(), onChanged: onChanged);
}

class BorrowedMoneyPage extends StatelessWidget {
  final List<BorrowedMoney> records;
  final VoidCallback onAdd;
  final ValueChanged<BorrowedMoney> onToggleSettled;
  final ValueChanged<BorrowedMoney> onDelete;
  const BorrowedMoneyPage({super.key, required this.records, required this.onAdd, required this.onToggleSettled, required this.onDelete});

  @override
  Widget build(BuildContext context) => PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Row(children: [SizedBox(width: 42, height: 42, child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFFE9F3E3), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.handshake_outlined, color: CuteBudgetApp.ink, size: 22))), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_t('Borrowed & lent'), style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 4), Text(_t('Keep shared money clear and easy to settle.'), style: Theme.of(context).textTheme.bodyMedium)]))])), IconButton.filledTonal(onPressed: onAdd, icon: const Icon(Icons.add), tooltip: _t('Add record'))]), const SizedBox(height: 18), Expanded(child: records.isEmpty ? Center(child: Text(_t('No borrowed or lent money yet.'), style: Theme.of(context).textTheme.bodyMedium)) : ListView(children: records.map((record) => _moneyCard(context, record)).toList()))]));

  Widget _moneyCard(BuildContext context, BorrowedMoney record) => Card(
        color: record.isLent ? const Color(0xFFE9F3E3) : CuteBudgetApp.blush,
        child: ListTile(
          leading: Icon(record.isLent ? Icons.call_made : Icons.call_received),
          title: Text('${_t(record.isLent ? 'Lent to' : 'Borrowed from')} ${record.person}'),
          subtitle: Text(record.note.isEmpty ? _t(record.settled ? 'Settled' : 'Open') : '${record.note}  |  ${_t(record.settled ? 'Settled' : 'Open')}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('฿${record.amount.toStringAsFixed(2)}'),
            Checkbox(value: record.settled, onChanged: (_) => onToggleSettled(record)),
            IconButton(onPressed: () => onDelete(record), icon: const Icon(Icons.delete_outline), tooltip: _t('Delete record')),
          ]),
        ),
      );
}

class BorrowedMoneyDialog extends StatefulWidget {
  const BorrowedMoneyDialog({super.key});
  @override
  State<BorrowedMoneyDialog> createState() => _BorrowedMoneyDialogState();
}

class _BorrowedMoneyDialogState extends State<BorrowedMoneyDialog> {
  final person = TextEditingController();
  final amount = TextEditingController();
  final note = TextEditingController();
  bool isLent = false;
  @override
  void dispose() { person.dispose(); amount.dispose(); note.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(title: Text(_t('Add shared money')), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [SegmentedButton<bool>(segments: [ButtonSegment(value: false, label: Text(_t('Borrowed')), icon: const Icon(Icons.call_received)), ButtonSegment(value: true, label: Text(_t('Lent')), icon: const Icon(Icons.call_made))], selected: {isLent}, onSelectionChanged: (value) => setState(() => isLent = value.first)), const SizedBox(height: 14), TextField(controller: person, decoration: InputDecoration(labelText: _t('Person'))), const SizedBox(height: 12), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: _t('Amount'), prefixText: '฿ ')), const SizedBox(height: 12), TextField(controller: note, decoration: InputDecoration(labelText: _t('Note (optional)')))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('Cancel'))), FilledButton(onPressed: _submit, child: Text(_t('Add record')))]);
  void _submit() { final value = double.tryParse(amount.text); if (person.text.trim().isEmpty || value == null || value <= 0) return; Navigator.pop(context, BorrowedMoney(person.text.trim(), value, isLent, note.text.trim(), false)); }
}

class StartupOptions {
  final String currency;
  final String language;
  final bool cloudSyncEnabled;
  final String cloudEmail;

  const StartupOptions({
    required this.currency,
    required this.language,
    required this.cloudSyncEnabled,
    required this.cloudEmail,
  });
}

class StartupOptionsDialog extends StatefulWidget {
  final String currency;
  final String language;
  final bool cloudSyncEnabled;
  final String cloudEmail;

  const StartupOptionsDialog({
    super.key,
    required this.currency,
    required this.language,
    required this.cloudSyncEnabled,
    required this.cloudEmail,
  });

  @override
  State<StartupOptionsDialog> createState() => _StartupOptionsDialogState();
}

class _StartupOptionsDialogState extends State<StartupOptionsDialog> {
  late String currency = widget.currency;
  late String language = widget.language;
  late bool cloudSyncEnabled = widget.cloudSyncEnabled;
  late String cloudEmail = widget.cloudEmail;
  late final TextEditingController emailController = TextEditingController(text: widget.cloudEmail);

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_t('Set up Penny Petal')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Align(alignment: Alignment.centerLeft, child: Text(_t('Choose your currency and app language.'))),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(initialValue: currency, decoration: InputDecoration(labelText: _t('Currency')), items: const ['THB', 'SAR', 'USD', 'EUR', 'GBP', 'JPY', 'AUD', 'CAD', 'SGD'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => setState(() => currency = value!)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(initialValue: language, decoration: InputDecoration(labelText: _t('Language')), items: const ['English', 'Arabic'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => setState(() => language = value!)),
            const SizedBox(height: 18),
            Text('Cloud sync', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use cloud sync'),
              subtitle: const Text('Save your budget in a cloud account linked to your email.'),
              value: cloudSyncEnabled,
              onChanged: (value) => setState(() => cloudSyncEnabled = value),
            ),
            if (cloudSyncEnabled) ...[
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email address'),
                onChanged: (value) => cloudEmail = value,
              ),
            ],
          ]),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, StartupOptions(
              currency: currency,
              language: language,
              cloudSyncEnabled: cloudSyncEnabled,
              cloudEmail: emailController.text,
            )),
            child: Text(_t('Continue')),
          ),
        ],
      );
}

class SalaryDialog extends StatefulWidget {
  final double initialSalary;

  const SalaryDialog({super.key, required this.initialSalary});

  @override
  State<SalaryDialog> createState() => _SalaryDialogState();
}

class _SalaryDialogState extends State<SalaryDialog> {
  late final TextEditingController amount;
  String? error;

  @override
  void initState() {
    super.initState();
    amount = TextEditingController(text: widget.initialSalary.toStringAsFixed(2));
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_t('Monthly salary')),
        content: TextField(
          controller: amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _t('Take-home amount'),
            prefixText: '฿ ',
            errorText: error,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('Cancel'))),
          FilledButton(onPressed: _submit, child: Text(_t('Save salary'))),
        ],
      );

  void _submit() {
    final value = double.tryParse(amount.text.trim());
    if (value == null || value <= 0) {
      setState(() => error = 'Enter an amount greater than zero.');
      return;
    }
    Navigator.pop(context, value);
  }
}

class AddExpenseDialog extends StatefulWidget {
  final int initialMonth;
  final DateTime? initialDate;
  final Expense? initial;

  const AddExpenseDialog({super.key, required this.initialMonth, this.initialDate, this.initial});
  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  late final TextEditingController title;
  late final TextEditingController amount;
  late String category;
  late String logo;
  late int month;
  late DateTime date;
  String? error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    title = TextEditingController(text: initial?.title ?? '');
    amount = TextEditingController(text: initial?.amount.toStringAsFixed(2) ?? '');
    category = initial?.category ?? 'Food & drinks';
    logo = initial?.logo ?? _logoForCategory(category);
    month = initial?.month ?? widget.initialMonth;
    date = initial == null || initial.date.year == 2000 ? (widget.initialDate ?? DateTime.now()) : initial.date;
  }
  @override
  void dispose() { title.dispose(); amount.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_t(widget.initial == null ? 'New expense' : 'Edit expense')),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: _t('What did you buy?'), errorText: error == 'title' ? 'Enter a description.' : null)), const SizedBox(height: 12), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: _t('Amount'), prefixText: '฿ ', errorText: error == 'amount' ? 'Enter an amount greater than zero.' : null)), const SizedBox(height: 12), ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event_outlined), title: Text(_t('Date')), subtitle: Text(_dateLabel(date)), trailing: const Icon(Icons.edit_calendar_outlined), onTap: _pickDate), const SizedBox(height: 4), DropdownButtonFormField<String>(initialValue: category, decoration: InputDecoration(labelText: _t('Category')), items: ['Food & drinks', 'Shopping', 'Transport', 'Home', 'Electricity', 'Water', 'Other'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => setState(() => category = value!)), const SizedBox(height: 12), DropdownButtonFormField<String>(initialValue: logo, decoration: InputDecoration(labelText: _t('Logo')), items: _expenseLogoIcons.entries.map((entry) => DropdownMenuItem(value: entry.key, child: Row(children: [Icon(entry.value), const SizedBox(width: 10), Text(_logoName(entry.key))]))).toList(), onChanged: (value) => setState(() => logo = value!)), const SizedBox(height: 12), DropdownButtonFormField<int>(initialValue: month, decoration: InputDecoration(labelText: _t('Month')), items: List.generate(12, (index) => DropdownMenuItem(value: index + 1, child: Text(_monthName(index + 1)))).toList(), onChanged: (value) => setState(() { month = value!; final day = date.day.clamp(1, DateTime(date.year, month + 1, 0).day); date = DateTime(date.year, month, day); }))])),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('Cancel'))), FilledButton(onPressed: _submit, child: Text(_t(widget.initial == null ? 'Add expense' : 'Save changes')))],
      );
  void _submit() { final value = double.tryParse(amount.text.trim()); if (title.text.trim().isEmpty) { setState(() => error = 'title'); return; } if (value == null || value <= 0) { setState(() => error = 'amount'); return; } Navigator.pop(context, Expense(title.text.trim(), category, value, month, _expenseLogoIcons[logo]!, const Color(0xFFFFE1D4), logo: logo, date: date)); }
  Future<void> _pickDate() async { final picked = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: date); if (picked != null) setState(() { date = picked; month = picked.month; }); }
  String _dateLabel(DateTime value) => '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  String _logoForCategory(String value) => {'Food & drinks': 'food', 'Shopping': 'shopping', 'Transport': 'transport', 'Home': 'home', 'Electricity': 'electricity', 'Water': 'water'}[value] ?? 'other';
  String _logoName(String value) => {'food': 'Food', 'shopping': 'Shopping', 'transport': 'Transport', 'home': 'Home', 'electricity': 'Electricity', 'water': 'Water', 'other': 'Other'}[value] ?? 'Other';
  String _monthName(int month) => _t(const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][month - 1]);
}

class AddInstallmentDialog extends StatefulWidget {
  final Installment? initial;

  const AddInstallmentDialog({super.key, this.initial});
  @override
  State<AddInstallmentDialog> createState() => _AddInstallmentDialogState();
}

class _AddInstallmentDialogState extends State<AddInstallmentDialog> {
  late final TextEditingController title;
  late final TextEditingController amount;
  late final TextEditingController months;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    title = TextEditingController(text: initial?.title ?? '');
    amount = TextEditingController(text: initial?.monthlyAmount.toStringAsFixed(2) ?? '');
    months = TextEditingController(text: initial?.totalMonths.toString() ?? '6');
  }

  @override
  void dispose() { title.dispose(); amount.dispose(); months.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_t(widget.initial == null ? 'New installment' : 'Edit installment')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: _t('What are you paying for?'))), const SizedBox(height: 12), TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: _t('Monthly amount'), prefixText: '฿ ')), const SizedBox(height: 12), TextField(controller: months, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _t('Total months')))]),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(_t('Cancel'))), FilledButton(onPressed: _submit, child: Text(_t(widget.initial == null ? 'Add payment' : 'Save changes')))],
      );
  void _submit() {
    final value = double.tryParse(amount.text);
    final count = int.tryParse(months.text);
    if (title.text.trim().isEmpty || value == null || value <= 0 || count == null || count <= 0) return;
    final initial = widget.initial;
    Navigator.pop(
      context,
      Installment(
        title.text.trim(),
        value,
        count,
        (initial?.paidMonths ?? 0).clamp(0, count),
        initial?.daysUntilDue ?? 30,
        initial?.icon ?? Icons.payments_outlined,
        initial?.color ?? const Color(0xFFE7DFF7),
      ),
    );
  }
}
