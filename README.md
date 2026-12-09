# ChessArena

Flutter starter for Android and iOS.

## Included
- Supabase Google OAuth entry point
- Username and avatar upload, with default person icon
- Rapid and Classical time controls
- Separate rating-pool database tables
- Basic matchmaking queue RPC
- Offline local two-player chessboard
- GitHub Actions Android APK and unsigned iOS build

## Setup
1. Create a Supabase project.
2. Run `supabase/schema.sql` in Supabase SQL Editor.
3. Create a Storage bucket named `avatars`.
4. Enable Google provider in Supabase Auth and configure OAuth client IDs and redirect URLs for Android/iOS.
5. Add GitHub Actions secrets `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
6. Push to `main` or run Actions manually.

## Local build
```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

## Not production complete yet
This is a starter foundation. Full online game rooms, realtime legal-move synchronization,
server-authoritative clocks, result adjudication, Elo calculation, anti-cheat, production
Storage policies, and native Stockfish UCI integration remain to be implemented and tested.
The matchmaking RPC currently creates/pairs queue entries; it does not yet deliver a playable
live game room. Engine Elo is a target setting, not a guaranteed equivalent human rating.
