import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeServices {
  final _box = GetStorage();
  final _key = 'isDarkMode';

  _saveThemeToBox(bool isDarkMode) => _box.write(_key, isDarkMode);

  ThemeMode get theme {
    // Toujours suivre le thème du système
    return ThemeMode.system;
  }

  void switchTheme() {
    // Basculer manuellement entre clair et sombre
    Get.changeThemeMode(
        _loadThemeFromBox() ? ThemeMode.light : ThemeMode.dark
    );
    _saveThemeToBox(!_loadThemeFromBox());
  }

  bool _loadThemeFromBox() => _box.read(_key) ?? Get.isDarkMode;
}