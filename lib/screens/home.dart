import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yones/controller/auth_controller.dart';
import 'package:yones/controller/music_controller.dart';
import 'package:yones/controller/theme_controller.dart';
import 'package:yones/screens/music_player_screen.dart';
import 'package:yones/screens/profile_screen.dart';
import 'package:yones/screens/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  // تعريف Controllers
  AuthController get authController => Get.find<AuthController>();
  MusicController get musicController => Get.find<MusicController>();
  ThemeController get themeController => Get.find<ThemeController>();

  Container buildListTile(String txt, IconData icon, Widget page) {
    return Container(
      margin: EdgeInsets.only(bottom: 2),
      child: ListTile(
        title: Text(txt),
        leading: Icon(icon),
        trailing: Icon(Icons.arrow_forward_ios),
        tileColor: const Color.fromARGB(255, 237, 240, 239),
        onTap: () => Get.to(() => page),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        width: MediaQuery.of(context).size.width / 2,
        backgroundColor: const Color.fromARGB(200, 112, 224, 255),
        child: ListView(
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.grey),
                  ),
                  SizedBox(height: 10),
                  Obx(() => Text(
                    authController.username,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  )),
                  SizedBox(height: 5),
                  Obx(() => Text(
                    authController.email,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  )),
                ],
              ),
            ),
            buildListTile("Home", Icons.home, HomeScreen()),
            buildListTile("Profile", Icons.person, ProfileScreen()),
            buildListTile("Music Player", Icons.music_note, MusicPlayerScreen()),
            buildListTile("Settings", Icons.settings, SettingsScreen()),
            Divider(color: Colors.white70),
            ListTile(
              title: Text("Logout"),
              leading: Icon(Icons.logout, color: Colors.white),
              onTap: () => authController.logout(),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 173, 135, 146),
        title: Obx(() => Text(authController.username)),
        actions: [
          IconButton(
            onPressed: () {
              showSearch(
                context: context,
                delegate: MusicSearchDelegate(),
              );
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
      body: Obx(() {
        if (musicController.musicList.isEmpty) {
          return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.music_note, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text('لا توجد موسيقى متاحة'),
                  SizedBox(height: 10),
                  Text('سيتم إضافة الموسيقى قريباً', style: TextStyle(color: Colors.grey)),
                ],
              ));
        }

        return ListView.builder(
          itemCount: musicController.musicList.length,
          itemBuilder: (context, index) {
            final music = musicController.musicList[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color.fromARGB(200, 112, 224, 255),
                child: Icon(Icons.music_note, color: Colors.white),
              ),
              title: Text(
                music.title,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${music.artist}${music.album != null ? ' • ${music.album}' : ''}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      musicController.isFavorite(music) ? Icons.favorite : Icons.favorite_border,
                      color: musicController.isFavorite(music) ? Colors.red : null,
                    ),
                    onPressed: () {
                      if (musicController.isFavorite(music)) {
                        musicController.removeFromFavorites(music);
                      } else {
                        musicController.addToFavorites(music);
                      }
                    },
                  ),
                  Icon(Icons.play_arrow, color: const Color.fromARGB(200, 112, 224, 255)),
                ],
              ),
              onTap: () {
                musicController.playMusic(music);
                Get.to(() => MusicPlayerScreen());
              },
            );
          },
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(255, 138, 105, 124),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: [
          BottomNavigationBarItem(
            icon: IconButton(
              onPressed: () => Get.offAllNamed('/home'),
              icon: Icon(Icons.home),
            ),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: IconButton(
              onPressed: () => Get.to(() => MusicPlayerScreen()),
              icon: Icon(Icons.play_circle),
            ),
            label: "Play",
          ),
          BottomNavigationBarItem(
            icon: IconButton(
              onPressed: () => Get.to(() => ProfileScreen()),
              icon: Icon(Icons.person),
            ),
            label: "Profile",
          ),
          BottomNavigationBarItem(
            icon: IconButton(
              onPressed: () => Get.to(() => SettingsScreen()),
              icon: Icon(Icons.settings),
            ),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}

// Search Delegate
class MusicSearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final musicController = Get.find<MusicController>();
    final results = musicController.searchMusic(query);

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final music = results[index];
        return ListTile(
          leading: Icon(Icons.music_note),
          title: Text(music.title),
          subtitle: Text(music.artist),
          onTap: () {
            musicController.playMusic(music);
            Get.to(() => MusicPlayerScreen());
            close(context, null);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final musicController = Get.find<MusicController>();
    final suggestions = query.isEmpty
        ? musicController.musicList
        : musicController.searchMusic(query);

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final music = suggestions[index];
        return ListTile(
          leading: Icon(Icons.music_note),
          title: Text(music.title),
          subtitle: Text(music.artist),
          onTap: () {
            query = music.title;
            showResults(context);
          },
        );
      },
    );
  }
}