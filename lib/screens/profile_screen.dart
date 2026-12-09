import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  final controller = TextEditingController();
  Map<String, dynamic>? profile;
  bool loading = true;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    profile = await ProfileService().load();
    controller.text = (profile?['username'] ?? '').toString();
    if (mounted) setState(() => loading = false);
  }
  Future<void> save() async {
    try {
      await ProfileService().saveUsername(controller.text);
      await load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
  Future<void> avatar() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file != null) {
      try { await ProfileService().uploadAvatar(file); await load(); }
      catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }
  @override
  Widget build(BuildContext context) {
    final url = profile?['avatar_url'] as String?;
    return loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      Center(child: GestureDetector(onTap: avatar, child: CircleAvatar(
        radius: 48, backgroundImage: url == null ? null : NetworkImage(url),
        child: url == null ? const Icon(Icons.person, size: 54) : null,
      ))),
      const Center(child: Text('Tap to upload profile photo')),
      const SizedBox(height: 22),
      TextField(controller: controller, maxLength: 20, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
      FilledButton(onPressed: save, child: const Text('Save username')),
      const SizedBox(height: 24),
      const Text('Ratings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const Card(child: ListTile(title: Text('Rapid'), trailing: Text('1200 provisional'))),
      const Card(child: ListTile(title: Text('Classical'), trailing: Text('1200 provisional'))),
      Text(Supabase.instance.client.auth.currentUser?.email ?? ''),
    ]);
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
}
