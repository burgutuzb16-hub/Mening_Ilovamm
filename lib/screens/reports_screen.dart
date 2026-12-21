import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class ReportsScreen extends StatefulWidget {
  final String branchId;
  final String role;

  const ReportsScreen({
    super.key,
    required this.branchId,
    required this.role,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _loading = true;
  double _materialsQty = 0;
  double _salesTotal = 0;
  double _salesPaid = 0;
  double _salesDebt = 0;
  double _kassaIn = 0;
  double _kassaOut = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final svc = SupabaseService.instance;
      final materials = await svc.fetchList('materials', branchId: widget.branchId, orderBy: 'id');
      final sales = await svc.fetchList('customer_sales', branchId: widget.branchId, orderBy: 'id');
      final kassa = await svc.fetchList('kassa', branchId: widget.branchId, orderBy: 'id');

      double mQty = 0;
      for (final r in materials) {
        mQty += (r['quantity'] as num?)?.toDouble() ?? 0;
      }

      double sTotal = 0;
      double sPaid = 0;
      double sDebt = 0;
      for (final r in sales) {
        sTotal += (r['total_amount'] as num?)?.toDouble() ?? 0;
        sPaid += (r['paid_amount'] as num?)?.toDouble() ?? 0;
        sDebt += (r['debt_amount'] as num?)?.toDouble() ?? 0;
      }

      double kIn = 0;
      double kOut = 0;
      for (final r in kassa) {
        final amt = (r['amount'] as num?)?.toDouble() ?? 0;
        final type = '${r['type'] ?? ''}';
        if (type == 'out' || type == 'salary') {
          kOut += amt;
        } else {
          kIn += amt;
        }
      }

      if (mounted) {
        setState(() {
          _materialsQty = mQty;
          _salesTotal = sTotal;
          _salesPaid = sPaid;
          _salesDebt = sDebt;
          _kassaIn = kIn;
          _kassaOut = kOut;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _tile(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = _kassaIn - _kassaOut;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hisobotlar'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _tile('Ombor jami miqdor', _materialsQty.toStringAsFixed(1)),
                  _tile('Jami sotuv', _salesTotal.toStringAsFixed(0)),
                  _tile('To‘langan summa', _salesPaid.toStringAsFixed(0)),
                  _tile('Jami qarz', _salesDebt.toStringAsFixed(0)),
                  _tile('Kassa kirim / bonus', _kassaIn.toStringAsFixed(0)),
                  _tile('Kassa chiqim / oylik', _kassaOut.toStringAsFixed(0)),
                  _tile('Kassa qoldig‘i', balance.toStringAsFixed(0)),
                ],
              ),
            ),
    );
  }
}
