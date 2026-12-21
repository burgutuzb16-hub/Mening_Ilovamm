import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  final SupabaseClient _client = Supabase.instance.client;

  Future<String> getUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'admin';

    final byUser = await _client
        .from('workers')
        .select('role')
        .eq('user_id', user.id)
        .maybeSingle();
    if (byUser != null && byUser['role'] != null) {
      return '${byUser['role']}';
    }

    final email = user.email;
    if (email != null && email.isNotEmpty) {
      final byEmail = await _client
          .from('workers')
          .select('role')
          .eq('email', email)
          .maybeSingle();
      if (byEmail != null && byEmail['role'] != null) {
        return '${byEmail['role']}';
      }
    }
    return 'worker';
  }

  Future<List> fetchList(
    String table, {
    String? branchId,
    String orderBy = 'id',
  }) async {
    dynamic query = _client.from(table).select();
    if (branchId != null && branchId.isNotEmpty) {
      final parsedId = int.tryParse(branchId);
      query = query.eq('branch_id', parsedId ?? branchId);
    }
    try {
      final res = await query.order(orderBy, ascending: false);
      return (res as List).map((e) => e as Map).toList();
    } catch (_) {
      final res = await _client.from(table).select();
      return (res as List).map((e) => e as Map).toList();
    }
  }

  Future<void> insertRow(String table, Map payload) async {
    await _client.from(table).insert(payload);
  }

  Future<void> updateRow(String table, dynamic id, Map payload) async {
    await _client.from(table).update(payload).eq('id', id);
  }

  double readNum(Map row, List<String> keys) {
    for (final k in keys) {
      final v = row[k];
      if (v == null) continue;
      if (v is num) return v.toDouble();
      final parsed = double.tryParse('$v'.replaceAll(' ', '').replaceAll(',', '.'));
      if (parsed != null) return parsed;
    }
    return 0;
  }
}

