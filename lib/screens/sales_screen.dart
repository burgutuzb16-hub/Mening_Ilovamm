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
        orderBy: 'id',
      );
      if (mounted) setState(() => _sales = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
    final totalDebt = _sales.fold<double>(
      0,
      (sum, row) => sum + (double.tryParse('${row['debt_amount'] ?? 0}') ?? 0),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sotuv va Qarz')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.black12,
            child: Text('Jami qarz: ${totalDebt.toStringAsFixed(0)}'),
          ),
          if (canEdit)
            Padding(
              padding: const EdgeInsets.all(12),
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
                      ElevatedButton(
                        onPressed: _addSale,
                        child: const Text('Saqlash'),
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
                      itemCount: _sales.length,
                      itemBuilder: (context, i) {
                        final r = _sales[i];
                        final debt = double.tryParse('${r['debt_amount'] ?? 0}') ?? 0;
                        return ListTile(
                          title: Text('${r['customer_name'] ?? ''}'),
                          subtitle: Text(
                            '${r['product_name'] ?? ''} • Jami: ${r['total_amount'] ?? 0}',
                          ),
                          trailing: Text('Qarz: ${debt.toStringAsFixed(0)}'),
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
