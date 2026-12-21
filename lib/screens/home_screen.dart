import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import '../services/supabase_service.dart';
import 'materials_screen.dart';
import 'sales_screen.dart';
import 'kassa_screen.dart';
import 'reports_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _client = Supabase.instance.client;
  List<dynamic> _branches = [];
  int? _activeBranchId;
  bool _loading = true;
  String _role = 'worker';


  @override
  void initState() {
    super.initState();
    _loadBranches();
    Future<void> _loadRole() async {
  final role = await SupabaseService.instance.getUserRole();
  if (mounted) {
    setState(() => _role = role);
  }
}

  }

  Future<void> _loadBranches() async {
    final data = await _client.from('branches').select().order('id');
    setState(() {
      _branches = data;
      if (_branches.isNotEmpty) _activeBranchId = _branches.first['id'] as int;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await _client.auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF0B1020), 
      appBar: AppBar(backgroundColor: const Color(0xFF121A2F), 
        title: const Text('BIZNES NAZORAT'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Korxona:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    value: _activeBranchId,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _branches
                        .map<DropdownMenuItem<int>>((b) => DropdownMenuItem(
                              value: b['id'] as int,
                              child: Text('${b['name']} (${b['city'] ?? ''})'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _activeBranchId = v),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _activeBranchId == null
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MaterialsScreen(
                  branchId: _activeBranchId!.toString(),
                  role: _role,
                ),
              ),
            );
          },
    child: const Text('Ombor'),
  ),
),const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _activeBranchId == null
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SalesScreen(
                  branchId: _activeBranchId!.toString(),
                  role: _role,
                ),
              ),
            );
          },
    child: const Text('Sotuv va Qarz'),
  ),
),const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _activeBranchId == null
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => KassaScreen(
                  branchId: _activeBranchId!.toString(),
                  role: _role,
                ),
              ),
            );
          },
    child: const Text('Kassa'),
  ),
),const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _activeBranchId == null
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReportsScreen(
                  branchId: _activeBranchId!.toString(),
                  role: _role,
                ),
              ),
            );
          },
    child: const Text('Hisobotlar'),
  ),
),




                ],
              ),
            ),
    );
  }
}
