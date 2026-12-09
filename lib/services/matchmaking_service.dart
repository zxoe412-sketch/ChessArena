import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/time_control.dart';

class MatchmakingService {
  final _db = Supabase.instance.client;
  Future<Map<String, dynamic>> join(TimeControl control) async {
    final result = await _db.rpc('join_chess_queue', params: {
      'p_minutes': control.minutes, 'p_pool': control.ratingKey,
    });
    return Map<String, dynamic>.from(result as Map);
  }
  Future<void> leave() => _db.rpc('leave_chess_queue');
}
