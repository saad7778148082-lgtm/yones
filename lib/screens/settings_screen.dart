import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yones/controller/theme_controller.dart';
import 'package:yones/controller/auth_controller.dart';

class SettingsScreen extends StatelessWidget {
  final ThemeController themeController = Get.find();
  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(Icons.color_lens),
            title: Text('Theme'),
            trailing: Obx(() => Switch(
              value: themeController.currentTheme.value.brightness == Brightness.dark,
              onChanged: (value) => themeController.toggleTheme(),
            )),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.volume_up),
            title: Text('Audio Quality'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.download),
            title: Text('Download Settings'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.language),
            title: Text('Language'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('English'),
                Icon(Icons.arrow_forward_ios),
              ],
            ),
            onTap: () {},
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.notifications),
            title: Text('Notifications'),
            trailing: Switch(
              value: true,
              onChanged: (value) {},
            ),
          ),
          ListTile(
            leading: Icon(Icons.data_usage),
            title: Text('Data Saving Mode'),
            trailing: Switch(
              value: false,
              onChanged: (value) {},
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.security),
            title: Text('Privacy & Security'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.help),
            title: Text('Help & Support'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.info),
            title: Text('About App'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red[200]),
            title: Text('Logout', style: TextStyle(color: Colors.red[200])),
            onTap: () => authController.logout(),
          ),
        ],
      ),
    );
  }
}