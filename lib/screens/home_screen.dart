import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _loadBranches();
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
    return Scaffold(
      appBar: AppBar(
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
                  const Center(child: Text('Kirish muvaffaqiyatli!')),
                ],
              ),
            ),
    );
  }
}
