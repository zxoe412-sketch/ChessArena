import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  bool busy = false;
  String? error;
  Future<void> login() async {
    setState(() { busy = true; error = null; });
    try { await AuthService().googleLogin(); }
    catch (e) { setState(() => error = e.toString()); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.sports_esports, size: 72, color: Color(0xFF38BDF8)),
        const SizedBox(height: 16),
        const Text('ChessArena', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
        const Text('Play. Improve. Compete.'),
        const SizedBox(height: 30),
        FilledButton.icon(
          onPressed: busy ? null : login,
          icon: const Icon(Icons.login),
          label: Text(busy ? 'Connecting…' : 'Continue with Google'),
        ),
        if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
      ]),
    )),
  );
}
