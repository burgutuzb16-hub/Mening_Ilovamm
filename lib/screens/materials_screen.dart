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
  final _unitCtrl = TextEditingController(text: 'kg');
  final _qtyCtrl = TextEditingController();
  List _items = [];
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
        orderBy: 'id',
      );
      if (mounted) setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addItem() async {
    final name = _nameCtrl.text.trim();
    final unit = _unitCtrl.text.trim().isEmpty ? 'kg' : _unitCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (name.isEmpty) return;

    await SupabaseService.instance.insertRow('materials', {
      'branch_id': int.tryParse(widget.branchId) ?? widget.branchId,
      'name': name,
      'unit': unit,
      'quantity': qty,
    });

    _nameCtrl.clear();
    _qtyCtrl.clear();
    await _load();
  }

  Future<void> _changeQty(Map item, double delta) async {
    final id = item['id'];
    if (id == null) return;
    final current = double.tryParse('${item['quantity'] ?? 0}') ?? 0;
    final nextQty = (current + delta) < 0 ? 0 : (current + delta);

    await SupabaseService.instance.updateRow('materials', id, {
      'quantity': nextQty,
    });
    await _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _unitCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == 'admin' || widget.role == 'manager';

    return Scaffold(
      appBar: AppBar(title: const Text('Ombor')),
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
                      controller: _unitCtrl,
                      decoration: const InputDecoration(labelText: 'Birlik'),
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
                    onPressed: _addItem,
                    child: const Text('Qo‘shish'),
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
                        final item = _items[i];
                        final qty = '${item['quantity'] ?? 0}';
                        final unit = '${item['unit'] ?? ''}';
                        return ListTile(
                          title: Text('${item['name'] ?? ''}'),
                          subtitle: Text('Qoldiq: $qty $unit'),
                          trailing: canEdit
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () => _changeQty(item, -1),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () => _changeQty(item, 1),
                                    ),
                                  ],
                                )
                              : null,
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
