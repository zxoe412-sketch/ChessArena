import 'package:flutter/material.dart';
import 'package:chess/chess.dart' as chess;

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});
  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}
class _OfflineScreenState extends State<OfflineScreen> {
  final game = chess.Chess();
  String? selected;
  static const glyph = {'K':'♔','Q':'♕','R':'♖','B':'♗','N':'♘','P':'♙','k':'♚','q':'♛','r':'♜','b':'♝','n':'♞','p':'♟'};
  void tap(String sq) {
    final piece = game.get(sq);
    if (selected == null) {
      if (piece != null && piece.color == game.turn) setState(() => selected = sq);
      return;
    }
    final ok = game.move({'from': selected, 'to': sq, 'promotion': 'q'});
    setState(() => selected = ok ? null : (piece != null && piece.color == game.turn ? sq : null));
  }
  @override
  Widget build(BuildContext context) {
    const files = 'abcdefgh', ranks = '87654321';
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Offline · Two players', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      AspectRatio(aspectRatio: 1, child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(), itemCount: 64,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8),
        itemBuilder: (context, i) {
          final sq = '${files[i % 8]}${ranks[i ~/ 8]}';
          final p = game.get(sq);
          final light = ((i ~/ 8) + (i % 8)).isOdd;
          return GestureDetector(onTap: () => tap(sq), child: Container(
            color: selected == sq ? Colors.amber : light ? const Color(0xFFF0D9B5) : const Color(0xFFB58863),
            alignment: Alignment.center,
            child: Text(p == null ? '' : glyph[p.color == 'w' ? p.type.toUpperCase() : p.type] ?? '',
              style: TextStyle(fontSize: 30, color: p?.color == 'w' ? Colors.white : Colors.black)),
          ));
        },
      )),
      const SizedBox(height: 12),
      Text(game.in_checkmate ? 'Checkmate' : game.in_stalemate ? 'Draw' : '${game.turn == 'w' ? 'White' : 'Black'} to move'),
      OutlinedButton.icon(onPressed: () => setState(() { game.reset(); selected = null; }), icon: const Icon(Icons.refresh), label: const Text('Restart')),
      const Text('Local two-player mode runs without internet.'),
    ]);
  }
}
