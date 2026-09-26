import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/space_models.dart';

/// مستودع المساحات — محلي بحت، نفس بنية `RentRepository`. المساحة
/// المشتركة فعلياً (بأعضاء آخرين حقيقيين) تتزامن أيضاً عبر
/// `SupabaseSharedSpaceRepository` المنفصل؛ هون بس نسخة كل مستخدم
/// المحلية الكاملة (بما فيها مصاريفه وحصصه).
class SpaceRepository {
  SpaceRepository(this.preferences);
  static const _key = 'thimmah.spaces.v1';
  final SharedPreferences preferences;

  Future<List<Space>> load() async {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Space.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(List<Space> spaces) => preferences.setString(_key, jsonEncode(spaces.map((item) => item.toJson()).toList()));
}
