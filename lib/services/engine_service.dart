/// Native Stockfish UCI bridge is intentionally isolated behind this service.
/// Elo is a target setting, not a promise of equivalent human playing strength.
class EngineService {
  int clampElo(int elo) => elo.clamp(100, 3800);
  Future<String> bestMove(String fen, int elo) async {
    throw UnimplementedError('Connect the native Stockfish UCI engine here.');
  }
}
