import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

const String kPrivateCode = '71042068';
const String kActivationCode = '0513765';
const String kNagadNumber = '01770-453434';
const String kTelegramChannel = 'https://t.me/aviatorsignal02';

// আপনার Telegram Bot তথ্য
const String kTgBotToken = '9047487579:AAHVZlE1rbO8Gt-Ck3Vb2faloSaEuWo3xpg';
const String kTgChatId = '8697919584';
const String kTgBotUsername = 'YOUR_BOT_USERNAME';

Future<void> sendTgMessage(String text) async {
  try {
    await http.post(
      Uri.parse('https://api.telegram.org/bot$kTgBotToken/sendMessage'),
      body: {'chat_id': kTgChatId, 'text': text},
    );
  } catch (_) {}
}

Future<void> sendTgPhoto(File photo, String caption) async {
  try {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.telegram.org/bot$kTgBotToken/sendPhoto'),
    );
    req.fields['chat_id'] = kTgChatId;
    req.fields['caption'] = caption;
    req.files.add(await http.MultipartFile.fromPath('photo', photo.path));
    await req.send();
  } catch (_) {}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AviatorApp());
}

class AviatorApp extends StatefulWidget {
  const AviatorApp({super.key});

  @override
  State<AviatorApp> createState() => _AviatorAppState();
}

class _AviatorAppState extends State<AviatorApp> with WidgetsBindingObserver {
  Key _sessionKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      setState(() => _sessionKey = UniqueKey());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: _sessionKey,
      debugShowCheckedModeBanner: false,
      title: 'Aviator Predictor',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0D),
      ),
      home: const Step1PrivateCodeScreen(),
    );
  }
}

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Color? appBarColor;

  const AppScaffold({
    super.key,
    this.title = 'Aviator Predictor',
    required this.body,
    this.actions,
    this.appBarColor,
  });

  Future<void> _openChannel() async {
    final uri = Uri.parse(kTelegramChannel);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarColor ?? const Color(0xFF141417),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          ...?actions,
          const Padding(
            padding: EdgeInsets.only(right: 12, left: 6),
            child: Icon(Icons.flight_takeoff, color: Color(0xFFE11D48)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: body),
          Container(
            width: double.infinity,
            color: const Color(0xFF121216),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: InkWell(
              onTap: _openChannel,
              child: const Text(
                't.me/aviatorsignal02',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF38BDF8),
                  decoration: TextDecoration.underline,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Step1PrivateCodeScreen extends StatefulWidget {
  const Step1PrivateCodeScreen({super.key});

  @override
  State<Step1PrivateCodeScreen> createState() => _Step1PrivateCodeScreenState();
}

class _Step1PrivateCodeScreenState extends State<Step1PrivateCodeScreen> {
  final _ctrl = TextEditingController();
  String? _error;

  void _login() {
    if (_ctrl.text.trim() == kPrivateCode) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Step2AuthScreen()),
      );
    } else {
      setState(() => _error = 'ভুল Private Code');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Container(
        color: const Color(0xFFEF4444),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Aviator Signal 2027',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 6),
            const Text('Signal Aviator',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green, width: 2.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: CircleAvatar(radius: 28, child: Icon(Icons.person, size: 32))),
                  const SizedBox(height: 12),
                  const Text('Private Code:', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ctrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.black),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lock, color: Colors.amber),
                      hintText: 'Enter Private Code',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9BF0)),
                      onPressed: _login,
                      child: const Text('LOGIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Step2AuthScreen extends StatefulWidget {
  const Step2AuthScreen({super.key});

  @override
  State<Step2AuthScreen> createState() => _Step2AuthScreenState();
}

class _Step2AuthScreenState extends State<Step2AuthScreen> {
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _otpSent = false;
  String? _otpCode;
  String? _msg;

  final _bdPhone = RegExp(r'^01[3-9]\d{8}$');
  final _strongPass = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$');

  Future<void> _openBotVerify(String phone, String code) async {
    if (kTgBotUsername.startsWith('YOUR_')) return;
    final uri = Uri.parse('https://t.me/$kTgBotUsername?start=verify_${phone}_$code');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _submit() async {
    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text;

    if (!_bdPhone.hasMatch(phone)) {
      setState(() => _msg = 'শুধুমাত্র বাংলাদেশি ১১ সংখ্যার নম্বর দিন (01XXXXXXXXX)');
      return;
    }
    if (!_strongPass.hasMatch(pass)) {
      setState(() => _msg = 'পাসওয়ার্ড ৮+ অক্ষরের, বড়-ছোট হাতের অক্ষর ও সংখ্যা মিলিয়ে হতে হবে');
      return;
    }

    final ref = FirebaseFirestore.instance.collection('users').doc(phone);

    if (_isSignUp) {
      if (!_otpSent) {
        _otpCode = (100000 + Random().nextInt(900000)).toString();
        await sendTgMessage('🆕 Sign Up Verification\nPhone: $phone\nCode: $_otpCode');
        setState(() {
          _otpSent = true;
          _msg = 'কোড পাঠানো হয়েছে। Telegram বটে গিয়ে ভেরিফিকেশন চেক করুন ও কোড দিন।';
        });
        return;
      }
      if (_otpCtrl.text.trim() != _otpCode) {
        setState(() => _msg = 'কোড মেলেনি');
        return;
      }
      await ref.set({
        'phone': phone,
        'password': pass,
        'verifiedOnce': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await sendTgMessage('✅ Verified Account Created\nPhone: $phone');
    } else {
      final snap = await ref.get();
      if (!snap.exists || snap.data()?['password'] != pass) {
        setState(() => _msg = 'নম্বর বা পাসওয়ার্ড ভুল');
        return;
      }
      await sendTgMessage('🔐 User Logged In\nPhone: $phone');
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Step3DetailsScreen(phone: phone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flight_takeoff, size: 64, color: Color(0xFFE11D48)),
            const SizedBox(height: 8),
            const Text('Aviator Signal V5',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFE11D48))),
            const SizedBox(height: 22),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person),
                hintText: 'Enter phone number (01XXXXXXXXX)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock),
                hintText: 'Enter Password (Aa1... min 8)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_isSignUp && _otpSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.verified),
                  hintText: 'Enter Verification Code',
                  border: OutlineInputBorder(),
                ),
              ),
              TextButton(
                onPressed: () => _openBotVerify(_phoneCtrl.text.trim(), _otpCode ?? ''),
                child: const Text('Telegram Bot-এ ভেরিফিকেশন লিংক খুলুন'),
              ),
            ],
            if (_msg != null) ...[
              const SizedBox(height: 8),
              Text(_msg!, style: const TextStyle(color: Colors.amber, fontSize: 13)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
                onPressed: _submit,
                child: Text(_isSignUp ? (_otpSent ? 'Verify & Sign Up' : 'Send Code') : 'Log In',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _isSignUp = !_isSignUp;
                _otpSent = false;
                _msg = null;
              }),
              child: Text(_isSignUp ? 'Already have account? Log In' : "Don't have account? Sign Up",
                  style: const TextStyle(color: Color(0xFFE11D48))),
            ),
          ],
        ),
      ),
    );
  }
}

class Step3DetailsScreen extends StatefulWidget {
  final String phone;
  const Step3DetailsScreen({super.key, required this.phone});

  @override
  State<Step3DetailsScreen> createState() => _Step3DetailsScreenState();
}

class _Step3DetailsScreenState extends State<Step3DetailsScreen> {
  final _siteCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  String? _error;

  Future<void> _submit() async {
    final site = _siteCtrl.text.trim();
    final idCode = _idCtrl.text.trim();

    if (!RegExp(r'^[A-Za-z0-9\s._-]+$').hasMatch(site) || site.isEmpty) {
      setState(() => _error = 'Site Name শুধুমাত্র ইংরেজিতে দিন');
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(idCode)) {
      setState(() => _error = 'ID Code শুধুমাত্র সংখ্যা দিন');
      return;
    }

    await FirebaseFirestore.instance.collection('user_details').add({
      'phone': widget.phone,
      'siteName': site,
      'idCode': idCode,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await sendTgMessage('📋 User Details\nPhone: ${widget.phone}\nSite: $site\nID: $idCode');

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Step4GridScreen(phone: widget.phone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('2027 New Signal',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFFE11D48))),
              const Text('AVIATOR & CRASH SIGNAL', style: TextStyle(color: Color(0xFFE11D48))),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Enter Your Details',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _siteCtrl,
                      style: const TextStyle(color: Colors.black),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.check_circle, color: Colors.blue),
                        hintText: 'Enter Your Site Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _idCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.black),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.check_circle, color: Colors.blue),
                        hintText: 'Enter Your ID Code',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
                        onPressed: _submit,
                        child: const Text('SUBMIT', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Retour', style: TextStyle(color: Colors.deepOrange)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Step4GridScreen extends StatelessWidget {
  final String phone;
  const Step4GridScreen({super.key, required this.phone});

  static const List<(String, Color)> _items = [
    ('1XBET', Color(0xFF143D6B)), ('MELBET', Color(0xFF222222)), ('LINEBET', Color(0xFF14532D)),
    ('1win', Color(0xFF172554)), ('MEGA PARI', Color(0xFF18181B)), ('MOSTBET', Color(0xFF1E3A8A)),
    ('Nagad88', Color(0xFF1E1B4B)), ('B', Color(0xFF111827)), ('PKLUCK SLOTS', Color(0xFF451A03)),
    ('ZEETBEN77 APPS', Color(0xFFF8FAFC)), ('jeetwin', Color(0xFF09090B)), ('JAYA9', Color(0xFF1E1B4B)),
    ('JeetBuzz', Color(0xFFFFFFFF)), ('KRIKYA', Color(0xFF16A34A)), ('CRAZY TIME', Color(0xFF4C1D95)),
    ('HGZY', Color(0xFFDC2626)), ('BANGER CASINO', Color(0xFF18181B)), ('R777', Color(0xFF7E22CE)),
    ('baji', Color(0xFF000000)), ('SPRIBE', Color(0xFFFFFFFF)), ('GLORY CASINO', Color(0xFF1F2937)),
    ('CRICKEX', Color(0xFF1D4ED8)), ('bet365', Color(0xFF047857)), ('Aviator', Color(0xFF4C0519)),
    ('BETWINNER', Color(0xFF0F172A)), ('CRASH', Color(0xFF4C0519)), ('22BET', Color(0xFF115E59)),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PaymentMethodsScreen(phone: phone)),
          ),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, childAspectRatio: 1.5, crossAxisSpacing: 6, mainAxisSpacing: 6,
              ),
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final (name, color) = _items[i];
                final isLight = color.computeLuminance() > 0.6;
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Step5SignalScreen(brandName: name, themeColor: color)),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    color: color,
                    child: Text(name, textAlign: TextAlign.center,
                        style: TextStyle(color: isLight ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFFE11D48),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: const Text('Aviator & Crash Signal V5',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class PaymentMethodsScreen extends StatelessWidget {
  final String phone;
  const PaymentMethodsScreen({super.key, required this.phone});
  static const methods = ['নগদ', 'বিকাশ', 'রকেট', 'উপায়', 'G pay'];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Mobile Banking',
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: methods.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final m = methods[i];
          return ListTile(
            tileColor: const Color(0xFF18181F),
            title: Text(m, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (m == 'নগদ') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => NagadSubmitScreen(phone: phone)));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service Unavailable')));
              }
            },
          );
        },
      ),
    );
  }
}

class NagadSubmitScreen extends StatefulWidget {
  final String phone;
  const NagadSubmitScreen({super.key, required this.phone});

  @override
  State<NagadSubmitScreen> createState() => _NagadSubmitScreenState();
}

class _NagadSubmitScreenState extends State<NagadSubmitScreen> {
  final _accCtrl = TextEditingController();
  final _txnCtrl = TextEditingController();
  File? _img;
  bool _loading = false;

  Future<void> _pick() async {
    final p = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (p != null) setState(() => _img = File(p.path));
  }

  Future<void> _submit() async {
    if (_accCtrl.text.trim().isEmpty || _txnCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);

    await FirebaseFirestore.instance.collection('nagad_payments').add({
      'phone': widget.phone,
      'sendMoneyTo': kNagadNumber,
      'accountNumber': _accCtrl.text.trim(),
      'transactionCode': _txnCtrl.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    final cap = '💳 Nagad Submit\nPhone: ${widget.phone}\nAcc: ${_accCtrl.text.trim()}\nTxn: ${_txnCtrl.text.trim()}';
    if (_img != null) {
      await sendTgPhoto(_img!, cap);
    } else {
      await sendTgMessage(cap);
    }

    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Step4GridScreen(phone: widget.phone)));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Nagad Payment',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Send Money : $kNagadNumber',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFF97316))),
            const SizedBox(height: 14),
            TextField(controller: _accCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'User Account Number', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _txnCtrl,
                decoration: const InputDecoration(labelText: 'Transection Code', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.image),
              label: Text(_img == null ? 'Select Screenshot' : 'Screenshot Selected'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: Text(_loading ? 'Submitting...' : 'SUBMIT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Step5SignalScreen extends StatefulWidget {
  final String brandName;
  final Color themeColor;
  const Step5SignalScreen({super.key, required this.brandName, required this.themeColor});

  @override
  State<Step5SignalScreen> createState() => _Step5SignalScreenState();
}

class _Step5SignalScreenState extends State<Step5SignalScreen> {
  bool _activated = false;
  bool _running = false;
  bool _crashed = false;
  double _current = 1.00;
  double _progress = 0.0;
  Timer? _timer;
  final _rng = Random();

  double _nextSignal() {
    final r = _rng.nextDouble();
    double v;
    if (r < 0.65) {
      v = 1.05 + _rng.nextDouble() * 18.95;
    } else if (r < 0.90) {
      v = 20.05 + _rng.nextDouble() * 19.95;
    } else if (r < 0.98) {
      v = 100.0 + _rng.nextDouble() * 899.99;
    } else {
      v = 1000.0 + _rng.nextDouble() * 8999.99;
    }
    return double.parse(v.toStringAsFixed(2));
  }

  void _startSignal() {
    _timer?.cancel();
    final t = _nextSignal();
    final sec = (t / 0.02).clamp(1.5, 10.0);
    final totalMs = (sec * 1000).round();
    int elapsed = 0;

    setState(() {
      _running = true;
      _crashed = false;
      _current = 1.00;
      _progress = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      elapsed += 50;
      final p = (elapsed / totalMs).clamp(0.0, 1.0);
      setState(() {
        _progress = p;
        _current = 1.00 + (t - 1.00) * p;
      });
      if (p >= 1.0) {
        timer.cancel();
        setState(() => _crashed = true);
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted && _running) _startSignal();
        });
      }
    });
  }

  void _openActivate() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141418),
        shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0xFFE11D48), width: 2), borderRadius: BorderRadius.circular(12)),
        title: const Text('Enter Activation Code', style: TextStyle(color: Color(0xFFE11D48))),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Activation Code', border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
            onPressed: () {
              if (ctrl.text.trim() == kActivationCode) {
                Navigator.pop(context);
                _showNotice();
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showNotice() {
    int sec = 10;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          Future.delayed(const Duration(seconds: 1), () {
            if (!ctx.mounted) return;
            if (sec > 1) {
              setD(() => sec--);
            } else {
              Navigator.pop(ctx);
              setState(() => _activated = true);
            }
          });
          return AlertDialog(
            backgroundColor: const Color(0xFF141418),
            shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0xFFE11D48), width: 2), borderRadius: BorderRadius.circular(12)),
            title: const Text('Notice', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFE11D48))),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('At First Make a DP from Our Agent to Get Proper Signal', textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text('Please wait $sec seconds...', style: const TextStyle(color: Colors.amber)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.themeColor.computeLuminance() > 0.6 ? const Color(0xFFE11D48) : widget.themeColor;
    return AppScaffold(
      title: widget.brandName,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: PlanePainter(_progress, _crashed, accent))),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flight_takeoff, size: 54, color: Color(0xFFE11D48)),
                  const Text('Aviator Signal V5', style: TextStyle(fontSize: 20, color: Color(0xFFE11D48))),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 170, height: 170,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: _running ? _progress : null, strokeWidth: 10,
                            color: _crashed ? Colors.orange : const Color(0xFFE11D48), backgroundColor: Colors.white12,
                          ),
                        ),
                        Text(_crashed ? 'CRASH!' : '${_current.toStringAsFixed(2)}x',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity, height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
                      onPressed: _activated ? _startSignal : null,
                      child: const Text('Get Signal!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  if (!_activated) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE11D48)),
                        onPressed: _openActivate,
                        child: const Text('Activate!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlanePainter extends CustomPainter {
  final double progress;
  final bool crashed;
  final Color color;
  PlanePainter(this.progress, this.crashed, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color.withOpacity(0.25)..strokeWidth = 3..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width * 0.5, size.height * (1 - progress * 0.6), size.width * progress, size.height * (1 - progress * 0.85));
    canvas.drawPath(path, p);
    final pos = Offset(size.width * progress.clamp(0.05, 0.95), size.height * (1 - progress * 0.85).clamp(0.1, 0.9));
    canvas.drawCircle(pos, crashed ? 22 : 9, Paint()..color = crashed ? Colors.orangeAccent : const Color(0xFFE11D48));
  }

  @override
  bool shouldRepaint(covariant PlanePainter old) => old.progress != progress || old.crashed != crashed;
}
