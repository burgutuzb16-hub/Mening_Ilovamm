import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class SalesScreen extends StatefulWidget {
  final String branchId;
  final String role;

  const SalesScreen({
    super.key,
    required this.branchId,
    required this.role,
  });

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _customerCtrl = TextEditingController();
  final _productCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _paidCtrl = TextEditingController();
  List _sales = [];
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
        'customer_sales',
        branchId: widget.branchId,
      );
      if (mounted) setState(() => _sales = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double _totalOf(Map r) =>
      SupabaseService.instance.readNum(r, ['total_amount', 'total', 'amount']);
  double _paidOf(Map r) =>
      SupabaseService.instance.readNum(r, ['paid_amount', 'paid']);
  double _debtOf(Map r) {
    final direct = SupabaseService.instance.readNum(r, ['debt_amount', 'debt']);
    if (direct > 0) return direct;
    final diff = _totalOf(r) - _paidOf(r);
    return diff > 0 ? diff : 0;
  }

  Future<void> _addSale() async {
    final customer = _customerCtrl.text.trim();
    final product = _productCtrl.text.trim();
    final total = double.tryParse(_totalCtrl.text.trim()) ?? 0;
    final paid = double.tryParse(_paidCtrl.text.trim()) ?? 0;
    if (customer.isEmpty || total <= 0) return;

    final debt = (total - paid) < 0 ? 0 : (total - paid);
    await SupabaseService.instance.insertRow('customer_sales', {
      'branch_id': int.tryParse(widget.branchId) ?? widget.branchId,
      'customer_name': customer,
      'product_name': product,
      'total_amount': total,
      'paid_amount': paid,
      'debt_amount': debt,
    });

    _customerCtrl.clear();
    _productCtrl.clear();
    _totalCtrl.clear();
    _paidCtrl.clear();
    await _load();
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _productCtrl.dispose();
    _totalCtrl.dispose();
    _paidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.role == 'admin' || widget.role == 'manager';
    final totalSales = _sales.fold<double>(0, (s, r) => s + _totalOf(r));
    final totalDebt = _sales.fold<double>(0, (s, r) => s + _debtOf(r));

    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121A2F),
        title: const Text('Sotuv va Qarz'),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: _kpi('Sotuv', totalSales.toStringAsFixed(0), Colors.lightBlueAccent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _kpi('Qarz', totalDebt.toStringAsFixed(0), Colors.amberAccent),
                ),
              ],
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
                            child: TextField(
                              controller: _customerCtrl,
                              decoration: const InputDecoration(labelText: 'Mijoz'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _productCtrl,
                              decoration: const InputDecoration(labelText: 'Mahsulot'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _totalCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Summa'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _paidCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'To‘landi'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(onPressed: _addSale, child: const Text('Saqlash')),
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
                      itemCount: _sales.length,
                      itemBuilder: (context, i) {
                        final r = _sales[i];
                        final debt = _debtOf(r);
                        return Card(
                          color: const Color(0xFF121A2F),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text('${r['customer_name'] ?? r['customer'] ?? ''}'),
                            subtitle: Text(
                              '${r['product_name'] ?? ''} • Jami: ${_totalOf(r).toStringAsFixed(0)}',
                            ),
                            trailing: Text(
                              'Qarz: ${debt.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: debt > 0 ? Colors.amberAccent : Colors.greenAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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

  Widget _kpi(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF121A2F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

