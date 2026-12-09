import 'package:flutter/material.dart';
import '../models/time_control.dart';
import '../services/matchmaking_service.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});
  @override
  State<PlayScreen> createState() => _PlayScreenState();
}
class _PlayScreenState extends State<PlayScreen> {
  bool busy = false;
  String message = 'Choose a time control.';
  Future<void> find(TimeControl c) async {
    setState(() { busy = true; message = 'Finding an opponent…'; });
    try {
      final result = await MatchmakingService().join(c);
      if (!mounted) return;
      message = result['status'] == 'matched'
          ? 'Match created: ${result['game_id']}'
          : 'You are queued. Waiting for an opponent.';
    } catch (e) { message = 'Backend setup required: $e'; }
    if (mounted) setState(() => busy = false);
  }
  Widget group(String title, List<TimeControl> values, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 10),
      Wrap(spacing: 10, children: values.map((c) => FilledButton.tonal(
        onPressed: busy ? null : () => find(c), child: Text(c.label),
      )).toList()),
    ],
  );
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Play Online', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Separate Rapid and Classical rating pools.'),
    const SizedBox(height: 28),
    group('RAPID', TimeControl.rapid, Colors.greenAccent),
    const SizedBox(height: 30),
    group('CLASSICAL', TimeControl.classical, Colors.lightBlueAccent),
    const SizedBox(height: 24),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
      if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
      const SizedBox(width: 10), Expanded(child: Text(message)),
      if (busy) IconButton(onPressed: () async {
        await MatchmakingService().leave();
        if (mounted) setState(() { busy = false; message = 'Search cancelled.'; });
      }, icon: const Icon(Icons.close)),
    ]))),
  ]);
}
