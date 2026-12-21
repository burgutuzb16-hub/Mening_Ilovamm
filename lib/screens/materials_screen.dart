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
      );
      if (mounted) setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double _qtyOf(Map item) => SupabaseService.instance.readNum(
        item,
        ['quantity', 'stock_qty', 'stock', 'balance', 'qty', 'amount'],
      );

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
    final nextQty = (_qtyOf(item) + delta) < 0 ? 0.0 : (_qtyOf(item) + delta);
    await SupabaseService.instance.updateRow('materials', id, {'quantity': nextQty});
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
    final totalQty = _items.fold<double>(0, (s, r) => s + _qtyOf(r));

    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121A2F),
        title: const Text('Ombor'),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF121A2F),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              'Jami qoldiq: ${totalQty.toStringAsFixed(1)} • Pozitsiya: ${_items.length}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (canEdit)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Card(
                color: const Color(0xFF121A2F),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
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
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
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
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _items.length,
                      itemBuilder: (context, i) {
                        final item = _items[i];
                        final qty = _qtyOf(item);
                        final unit = '${item['unit'] ?? 'kg'}';
                        return Card(
                          color: const Color(0xFF121A2F),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(
                              '${item['name'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('Qoldiq: ${qty.toStringAsFixed(1)} $unit'),
                            trailing: canEdit
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline),
                                        onPressed: () => _changeQty(item, -1),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline),
                                        onPressed: () => _changeQty(item, 1),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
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

