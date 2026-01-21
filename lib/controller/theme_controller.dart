import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

class ThemeController extends GetxController {
  final Rx<ThemeData> currentTheme = ThemeData.light().obs;
  late Box settingsBox;

  @override
  void onInit() {
    super.onInit();
    settingsBox = Hive.box('settings');
    loadTheme();
  }

  void loadTheme() {
    final isDarkMode = settingsBox.get('isDarkMode', defaultValue: false);
    currentTheme.value = isDarkMode ? ThemeData.dark() : ThemeData.light();
  }

  void toggleTheme() {
    final isDarkMode = !(currentTheme.value.brightness == Brightness.dark);
    currentTheme.value = isDarkMode ? ThemeData.dark() : ThemeData.light();
    settingsBox.put('isDarkMode', isDarkMode);
  }
}