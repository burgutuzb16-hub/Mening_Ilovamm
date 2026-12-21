import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class KassaScreen extends StatefulWidget {
  final String branchId;
  final String role;

  const KassaScreen({
    super.key,
    required this.branchId,
    required this.role,
  });

  @override
  State<KassaScreen> createState() => _KassaScreenState();
}

class _KassaScreenState extends State<KassaScreen> {
  final _noteCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _type = 'in';
  List _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await SupabaseService.instance.fetchList(
        'kassa',
        branchId: widget.branchId,
        orderBy: 'id',
      );
      if (mounted) setState(() => _rows = data);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addEntry() async {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final note = _noteCtrl.text.trim();
    if (amount <= 0) return;

    await SupabaseService.instance.insertRow('kassa', {
      'branch_id': int.tryParse(widget.branchId) ?? widget.branchId,
      'type': _type,
      'amount': amount,
      'note': note,
    });

    _noteCtrl.clear();
    _amountCtrl.clear();
    await _load();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == 'admin' || widget.role == 'manager';
    double balance = 0;
    for (final r in _rows) {
      final amt = double.tryParse('${r['amount'] ?? 0}') ?? 0;
      if (r['type'] == 'out' || r['type'] == 'salary') {
        balance -= amt;
      } else {
        balance += amt;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kassa / Ish haqi')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.black12,
            child: Text('Balans: ${balance.toStringAsFixed(0)}'),
          ),
          if (canEdit)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      DropdownButton<String>(
                        value: _type,
                        items: const [
                          DropdownMenuItem(value: 'in', child: Text('Kirim')),
                          DropdownMenuItem(value: 'out', child: Text('Chiqim')),
                          DropdownMenuItem(value: 'bonus', child: Text('Bonus')),
                          DropdownMenuItem(value: 'salary', child: Text('Oylik')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _type = v);
                        },
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Summa'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteCtrl,
                          decoration: const InputDecoration(labelText: 'Izoh / Xodim'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addEntry,
                        child: const Text('Yozish'),
                      ),
                    ],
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
                      itemCount: _rows.length,
                      itemBuilder: (context, i) {
                        final r = _rows[i];
                        final type = '${r['type'] ?? ''}';
                        final isMinus = type == 'out' || type == 'salary';
                        return ListTile(
                          title: Text('${r['note'] ?? type}'),
                          subtitle: Text('Turi: $type'),
                          trailing: Text(
                            '${isMinus ? '-' : '+'}${r['amount'] ?? 0}',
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
