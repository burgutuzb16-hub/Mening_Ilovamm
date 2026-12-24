import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String kSupabaseUrl = 'https://imdjzrfhqrwgoysenzbb.supabase.co';
const String kSupabaseAnonKey = 'sb_publishable_0aUDxuj2b7i8KOMBK8iyXw_d42olr9o';
const String kOstatkaStartDate = '2026-11-01';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: kSupabaseUrl,
    anonKey: kSupabaseAnonKey,
  );
  runApp(const BiznesNazoratApp());
}

class AppColors {
  static const bg = Color(0xFF0B1020);
  static const surface = Color(0xFF121A2F);
  static const card = Color(0xFF16223D);
  static const border = Color(0xFF243456);
  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFF3B82F6);
  static const cyan = Color(0xFF22D3EE);
  static const green = Color(0xFF22C55E);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFEF4444);
  static const text = Color(0xFFF8FAFC);
  static const muted = Color(0xFF94A3B8);
}

class BiznesNazoratApp extends StatelessWidget {
  const BiznesNazoratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BIZNES NAZORAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.cyan,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

double _num(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().replaceAll(' ', '').replaceAll(',', '')) ?? 0;
}

String _fmt(double v) {
  final s = v.round().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return buf.toString();
}

String _today() {
  final d = DateTime.now();
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

String _cleanName(String? s) {
  if (s == null || s.isEmpty) return '';
  return s.split('(').first.replaceAll(RegExp(r'^[+\-*_]+'), '').trim().toLowerCase();
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      await _loadProfile(user.id, user.email ?? '');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadProfile(String uid, String email) async {
    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', uid)
          .single();
      _profile = Map<String, dynamic>.from(res);
    } catch (_) {
      _profile = {'role': 'worker', 'full_name': email};
    }
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Email va parolni kiriting');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: pass,
      );
      final user = res.user;
      if (user == null) {
        setState(() => _error = 'Kirish amalga oshmadi');
      } else {
        await _loadProfile(user.id, user.email ?? email);
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) setState(() => _profile = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && _profile != null) {
      return MainShell(profile: _profile!, onLogout: _logout);
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.shield_outlined, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 14),
                const Text('BIZNES NAZORAT', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('Kirish', style: TextStyle(color: AppColors.primaryLight, fontSize: 12)),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
                    ),
                    child: Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 12)),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Parol',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _submitting ? null : _login,
                    child: Text(_submitting ? 'Tekshirilmoqda...' : 'Tizimga Kirish'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onLogout;
  const MainShell({super.key, required this.profile, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SupabaseClient _db = Supabase.instance.client;

  int _bottomIndex = 0;
  int? _drawerIndex;

  List> _branches = [];
  int? _activeBranchId;

  List> _kassa = [];
  List> _materials = [];
  List> _productions = [];
  List> _sales = [];
  List> _customers = [];
  Map<int, double> _customerDebts = {};
  List> _workers = [];
  List> _recipes = [];
  bool _loading = true;

  bool get _isAdmin => (widget.profile['role'] ?? '').toString() == 'admin';

  @override
  void initState() {
    super.initState();
    _reloadAll();
  }

  Future<void> _reloadAll() async {
    setState(() => _loading = true);
    try {
      final brRes = await _db.from('branches').select().order('id');
      _branches = List>.from(brRes);
      if (_branches.isNotEmpty && _activeBranchId == null) {
        _activeBranchId = (_branches.first['id'] as num).toInt();
      }

      var matQuery = _db.from('materials').select().order('name');
      if (_activeBranchId != null) {
        matQuery = matQuery.eq('branch_id', _activeBranchId!);
      }
      _materials = List>.from(await matQuery);

      _kassa = List>.from(
        await _db.from('kassa').select().order('date', ascending: false),
      );
      _productions = List>.from(
        await _db
            .from('production')
            .select()
            .gte('date', kOstatkaStartDate)
            .order('date', ascending: false),
      );
      _sales = List>.from(
        await _db
            .from('customer_sales')
            .select('*, customers(name)')
            .eq('is_ostatka', false)
            .order('date', ascending: false),
      );
      _customers = List>.from(
        await _db.from('customers').select().order('name'),
      );
      final debtsRes = await _db.from('customer_debt_summary').select();
      _customerDebts = {
        for (final r in List>.from(debtsRes))
          if (r['customer_id'] != null)
            (r['customer_id'] as num).toInt(): _num(r['total_debt']),
      };
      _workers = List>.from(
        await _db.from('workers').select().order('name'),
      );
      _recipes = List>.from(
        await _db.from('recipes').select().order('name'),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _title {
    if (_drawerIndex == 0) return 'Korxonalar boshqaruvi';
    if (_drawerIndex == 1) return 'Xomashyo & Qoplar';
    if (_drawerIndex == 2) return 'Ostatka';
    if (_drawerIndex == 3) return 'Mijozlar & Papkalar';
    if (_bottomIndex == 0) return 'Kassa';
    if (_bottomIndex == 1) return 'Sotuv daftari';
    if (_bottomIndex == 2) return 'Ishchilar oyligi';
    return 'Bonuslar tahlili';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        backgroundColor: const Color(0xFF0E162B),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Text('B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                title: Text(
                  (widget.profile['full_name'] ?? 'BIZNES NAZORAT').toString(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  (widget.profile['role'] ?? 'worker').toString().toUpperCase(),
                  style: const TextStyle(color: AppColors.cyan, fontSize: 11),
                ),
              ),
              if (_branches.isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: _activeBranchId,
                  dropdownColor: AppColors.surface,
                  decoration: const InputDecoration(
                    labelText: 'Korxona',
                    border: OutlineInputBorder(),
                  ),
                  items: _branches
                      .map((b) => DropdownMenuItem<int>(
                            value: (b['id'] as num).toInt(),
                            child: Text('${b['name']} (${b['city'] ?? ''})'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    setState(() => _activeBranchId = v);
                    _reloadAll();
                  },
                ),
              ],
              const Divider(color: AppColors.border, height: 24),
              if (_isAdmin)
                ListTile(
                  leading: const Icon(Icons.apartment_outlined),
                  title: const Text('Korxonalar boshqaruvi'),
                  selected: _drawerIndex == 0,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _drawerIndex = 0);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Xomashyo'),
                selected: _drawerIndex == 1,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _drawerIndex = 1);
                },
              ),
              ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: const Text('Ostatka'),
                selected: _drawerIndex == 2,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _drawerIndex = 2);
                },
              ),
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: const Text('Mijozlar / savdo'),
                selected: _drawerIndex == 3,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _drawerIndex = 3);
                },
              ),
              const Divider(color: AppColors.border, height: 24),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.red),
                title: const Text('Chiqish', style: TextStyle(color: AppColors.red)),
                onTap: widget.onLogout,
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(_title, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reloadAll),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _reloadAll, child: _body()),
      floatingActionButton: (_drawerIndex == null && _bottomIndex == 0)
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryLight,
              onPressed: _showAddKassaSheet,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0E1528),
        selectedItemColor: AppColors.primaryLight,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        currentIndex: _drawerIndex == null ? _bottomIndex : 0,
        onTap: (i) => setState(() {
          _drawerIndex = null;
          _bottomIndex = i;
        }),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Kassa'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Sotuv daftari'),
          BottomNavigationBarItem(icon: Icon(Icons.payments_outlined), label: 'Oyliklar'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart_rounded), label: 'Bonuslar'),
        ],
      ),
    );
  }

  Widget _body() {
    if (_drawerIndex == 0) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: _branches
            .map((b) => _CardTile(
                  title: (b['name'] ?? '').toString(),
                  subtitle: '${b['city'] ?? ''} • ${b['phone'] ?? ''}',
                  trailing: 'Faol',
                  color: AppColors.green,
                ))
            .toList(),
      );
    }
    if (_drawerIndex == 1) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: _materials
            .map((m) => _CardTile(
                  title: (m['name'] ?? '').toString(),
                  subtitle: (m['unit'] ?? '').toString(),
                  trailing: '${_fmt(_num(m['stock']))} ${m['unit'] ?? ''}',
                  color: _num(m['stock']) < 100 ? AppColors.red : AppColors.cyan,
                ))
            .toList(),
      );
    }
    if (_drawerIndex == 2) {
      final soldByProduct = <String, double>{};
      for (final s in _sales) {
        final key = _cleanName(s['product_name']?.toString());
        if (key.isNotEmpty) soldByProduct[key] = (soldByProduct[key] ?? 0) + _num(s['quantity']);
      }
      final prodByProduct = <String, double>{};
      for (final p in _productions) {
        final key = _cleanName(p['recipe_name']?.toString());
        if (key.isNotEmpty) prodByProduct[key] = (prodByProduct[key] ?? 0) + _num(p['quantity']);
      }
      final keys = {...prodByProduct.keys, ...soldByProduct.keys};
      return ListView(
        padding: const EdgeInsets.all(16),
        children: keys.map((k) {
          final pr = prodByProduct[k] ?? 0;
          final so = soldByProduct[k] ?? 0;
          final bal = (pr - so).clamp(0, double.infinity).toDouble();
          return _CardTile(
            title: k.toUpperCase(),
            subtitle: '+${_fmt(pr)} • -${_fmt(so)}',
            trailing: '${_fmt(bal)} qop',
            color: bal > 0 ? AppColors.green : AppColors.amber,
          );
        }).toList(),
      );
    }
    if (_drawerIndex == 3) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: _customers.map((c) {
          final id = (c['id'] as num).toInt();
          final debt = _customerDebts[id] ?? 0;
          return _CardTile(
            title: (c['name'] ?? '').toString(),
            subtitle: '${c['folder'] ?? 'Umumiy'} • ${c['phone'] ?? ''}',
            trailing: debt > 0 ? '${_fmt(debt)} so‘m' : 'Qarzsiz',
            color: debt > 0 ? AppColors.red : AppColors.green,
          );
        }).toList(),
      );
    }

    if (_bottomIndex == 0) {
      double kirim = 0, chiqim = 0;
      for (final k in _kassa) {
        final amt = _num(k['amount']);
        if ((k['type'] ?? '').toString() == 'kirim') {
          kirim += amt;
        } else {
          chiqim += amt;
        }
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('JORIY QOLDIQ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 6),
                Text(
                  _fmt(kirim - chiqim),
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text('Kirim: +${_fmt(kirim)}  |  Chiqim: -${_fmt(chiqim)}',
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ..._kassa.map((k) {
            final isIn = (k['type'] ?? '').toString() == 'kirim';
            return _CardTile(
              title: (k['reason'] ?? 'Kassa').toString(),
              subtitle: '${k['date'] ?? ''} • ${k['method'] ?? ''}',
              trailing: '${isIn ? '+' : '-'}${_fmt(_num(k['amount']))}',
              color: isIn ? AppColors.green : AppColors.amber,
            );
          }),
        ],
      );
    }

    if (_bottomIndex == 1) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: _sales.map((s) {
          final cust = s['customers'] is Map ? (s['customers']['name'] ?? 'Mijoz') : 'Mijoz';
          return _CardTile(
            title: '$cust — ${s['product_name'] ?? ''}',
            subtitle: '${s['date'] ?? ''} • ${_fmt(_num(s['quantity']))} qop',
            trailing: '${_fmt(_num(s['total']))} so‘m',
            color: AppColors.cyan,
          );
        }).toList(),
      );
    }

    if (_bottomIndex == 2) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: _workers
            .map((w) => _CardTile(
                  title: (w['name'] ?? '').toString(),
                  subtitle: '${w['role'] ?? ''} • ${w['salary_type'] ?? ''}',
                  trailing: '${_fmt(_num(w['rate']))} so‘m',
                  color: AppColors.primaryLight,
                ))
            .toList(),
      );
    }

    double totalBonus = 0;
    double totalBags = 0;
    for (final p in _productions) {
      if (p['has_bonus'] == true) {
        totalBonus += _num(p['total_bonus']);
        totalBags += _num(p['quantity']);
      }
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _CardTile(
          title: 'Jami bonus puli',
          subtitle: '${_fmt(totalBags)} dona bonusli qop',
          trailing: '${_fmt(totalBonus)} so‘m',
          color: AppColors.amber,
        ),
        ..._productions.where((p) => p['has_bonus'] == true).map(
              (p) => _CardTile(
                title: (p['recipe_name'] ?? '').toString(),
                subtitle: '${p['date'] ?? ''} • ${_fmt(_num(p['quantity']))} dona',
                trailing: '${_fmt(_num(p['total_bonus']))} so‘m',
                color: AppColors.green,
              ),
            ),
      ],
    );
  }

  void _showAddKassaSheet() {
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    String type = 'kirim';
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Kirim (+)'),
                      selected: type == 'kirim',
                      onSelected: (_) => setModal(() => type = 'kirim'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Chiqim (-)'),
                      selected: type == 'chiqim',
                      onSelected: (_) => setModal(() => type = 'chiqim'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Sabab / tafsilot', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Summa', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () async {
                    final amt = _num(amountCtrl.text);
                    final reason = reasonCtrl.text.trim();
                    if (amt <= 0 || reason.isEmpty) return;
                    await _db.from('kassa').insert({
                      'branch_id': _activeBranchId ?? 1,
                      'date': _today(),
                      'type': type,
                      'reason': reason,
                      'amount': amt,
                      'method': 'naqd',
                      'created_by': _db.auth.currentUser?.id,
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                    await _reloadAll();
                  },
                  child: const Text('Saqlash'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailing;
  final Color color;

  const _CardTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          Text(trailing, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }
}
