import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';
import '../data/repository.dart';

/// Qui utilise l'application sur ce téléphone.
class Session extends ChangeNotifier {
  final Repository repo;
  Session(this.repo);

  static const _key = 'profile_v2';
  Profile? profile;
  bool loading = true;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        profile = Profile.fromMap(Map<String, Object?>.from(jsonDecode(raw) as Map));
      }
    } catch (_) {
      profile = null;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login({
    required String name,
    required String phone,
    required Role role,
    String? shopId,
  }) async {
    final uid = await repo.signIn();
    final p = Profile(id: uid, name: name, phone: phone, role: role, shopId: shopId);
    await _save(p);
  }

  Future<void> updateAddress(String address) async {
    final p = profile;
    if (p == null || p.address == address) return;
    await _save(p.copyWith(address: address));
  }

  Future<void> _save(Profile p) async {
    // D'abord sur le serveur : les règles de sécurité lisent ce profil.
    try {
      await repo.saveProfile(p);
    } catch (_) {/* hors ligne ou Admin pas encore autorisé */}
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(p.toMap()));
    profile = p;
    notifyListeners();
  }

  Future<void> logout() async {
    profile = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
