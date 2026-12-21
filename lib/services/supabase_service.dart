import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  final SupabaseClient _client = Supabase.instance.client;

  Future<String> getUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'worker';

    final data = await _client
        .from('workers')
        .select('role')
        .eq('user_id', user.id)
        .maybeSingle();

    return (data?['role'] as String?) ?? 'worker';
  }

  Future<List>> fetchList(
    String table, {
    String? branchId,
    String orderBy = 'id',
  }) async {
    dynamic query = _client.from(table).select();
    if (branchId != null && branchId.isNotEmpty) {
      final parsedId = int.tryParse(branchId);
      query = query.eq('branch_id', parsedId ?? branchId);
    }
    final res = await query.order(orderBy, ascending: false);
    final rows = res as List;
    return rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> insertRow(String table, Map<String, dynamic> payload) async {
    await _client.from(table).insert(payload);
  }

  Future<void> updateRow(
    String table,
    dynamic id,
    Map<String, dynamic> payload,
  ) async {
    await _client.from(table).update(payload).eq('id', id);
  }
}
