import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final _db = Supabase.instance.client;

  Future<void> saveUsername(String value) async {
    final user = _db.auth.currentUser;
    if (user == null) throw Exception('Not signed in');
    final name = value.trim();
    if (!RegExp(r'^[A-Za-z0-9_]{3,20}$').hasMatch(name)) {
      throw Exception('Use 3–20 letters, numbers or underscores.');
    }
    await _db.from('profiles').upsert({'id': user.id, 'username': name});
  }

  Future<void> uploadAvatar(XFile file) async {
    final user = _db.auth.currentUser!;
    final bytes = await file.readAsBytes();
    final path = '${user.id}/avatar';
    await _db.storage.from('avatars').uploadBinary(
      path, bytes, fileOptions: const FileOptions(upsert: true),
    );
    final url = _db.storage.from('avatars').getPublicUrl(path);
    await _db.from('profiles').upsert({'id': user.id, 'avatar_url': url});
  }

  Future<Map<String, dynamic>?> load() async {
    final id = _db.auth.currentUser?.id;
    if (id == null) return null;
    return _db.from('profiles').select().eq('id', id).maybeSingle();
  }
}
