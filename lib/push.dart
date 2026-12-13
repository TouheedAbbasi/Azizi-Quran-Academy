import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Push notifications (Firebase Cloud Messaging). Every call is safe: if Firebase is not
/// available, the app keeps working and simply has no push.
class Push {
  static bool _ready = false;
  static bool _listening = false;
  static String? _token;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Call after a successful login.
  static Future<void> registerForUser() async {
    if (!_ready) return;
    try {
      final fm = FirebaseMessaging.instance;
      await fm.requestPermission();
      _token = await fm.getToken();
      if (_token != null) await _save(_token!);
      if (!_listening) {
        _listening = true;
        fm.onTokenRefresh.listen((t) {
          _token = t;
          _save(t);
        });
      }
    } catch (_) {}
  }

  static Future<void> _save(String token) async {
    try {
      await Supabase.instance.client.rpc('register_device', params: {'p_token': token});
    } catch (_) {}
  }

  /// Call before logout so this phone stops getting that user's alerts.
  static Future<void> unregister() async {
    final t = _token;
    if (!_ready || t == null) return;
    try {
      await Supabase.instance.client.rpc('unregister_device', params: {'p_token': t});
    } catch (_) {}
  }
}
