import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FontProvider with ChangeNotifier {
  double _scale = 1.2;

  double get scale => _scale;

  FontProvider() {
    loadFontSize();
  }

  Future<void> loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    _scale = prefs.getDouble('font_scale') ?? 1.2;
    notifyListeners();
  }

  Future<void> setFontSize(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_scale', value);
    _scale = value;
    notifyListeners();
  }
}