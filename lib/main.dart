import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'bindings/initial_binding.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home.dart';
import 'screens/music_player_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase
  try {
    await Firebase.initializeApp();
    print('تم تهيئة Firebase بنجاح');
  } catch (e) {
    print('خطأ في تهيئة Firebase: $e');
  }

  // تهيئة Hive للتخزين المحلي
  try {
    await Hive.initFlutter();
    await Hive.openBox('settings');
    await Hive.openBox('music');
    print('تم تهيئة Hive بنجاح');
  } catch (e) {
    print('خطأ في تهيئة Hive: $e');
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pi Music Player',
      theme: ThemeData.light().copyWith(
        primaryColor: Color(0xFFEF205B),
        colorScheme: ColorScheme.fromSwatch()
            .copyWith(secondary: Color(0xFFAD8792)),
      ),
      initialRoute: '/',
      initialBinding: InitialBinding(),
      routes: {
        '/': (context) => LoginScreen(),
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/music': (context) => MusicPlayerScreen(),
        '/profile': (context) => ProfileScreen(),
        '/settings': (context) => SettingsScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}