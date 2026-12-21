import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class MaterialsScreen extends StatefulWidget {
  final String branchId;
  final String role;

  const MaterialsScreen({
    super.key,
    required this.branchId,
    required this.role,
  });

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  List> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await SupabaseService.instance.fetchList(
        'materials',
        branchId: widget.branchId,
        orderBy: 'name',
      );
      if (mounted) setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addMaterial() async {
    final name = _nameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (name.isEmpty) return;

    await SupabaseService.instance.insertRow('materials', {
      'branch_id': widget.branchId,
      'name': name,
      'quantity': qty,
    });
    _nameCtrl.clear();
    _qtyCtrl.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == 'admin' || widget.role == 'manager';
    return Scaffold(
      appBar: AppBar(title: const Text('Ombor / Xomashyo')),
      body: Column(
        children: [
          if (canEdit)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Nomi'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Miqdor'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addMaterial,
                    child: const Text('Qo‘sh'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, i) {
                        final row = _items[i];
                        return ListTile(
                          title: Text('${row['name'] ?? ''}'),
                          trailing: Text('${row['quantity'] ?? 0}'),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
