import 'package:flutter/foundation.dart';

class AppConstants {
  // API 
  static String get baseUrl {
    const defined = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (defined.trim().isNotEmpty) return defined;


    return 'https://backend-frenzy.vercel.app/api';
  }

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://urlfromsupabase.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'My_Anon_key was here but I removed it for security reasons, before pushing to GitHub. ',
  );

  //  Game rules
  static const int questionTimeLimitMs = 15000; // 15 seconds
  static const int maxPlayers = 6;
  static const int minPlayersToStart = 2;
  static const int maxPointsPerQuestion = 1000;

  //  Polling interval (used when Supabase realtime is unavailable) 
  static const Duration pollInterval = Duration(seconds: 2);
}

class GameStatus {
  static const String waiting = 'waiting';
  static const String playing = 'playing';
  static const String finished = 'finished';
}
