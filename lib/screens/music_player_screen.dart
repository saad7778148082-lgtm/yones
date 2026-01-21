import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yones/controller/music_controller.dart';

class MusicPlayerScreen extends StatelessWidget {
  MusicPlayerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MusicController>(
      id: 'music_player_screen',
      builder: (controller) {
        final music = controller.currentMusic.value;

        if (music == null) {
          return Scaffold(
            appBar: AppBar(title: Text('Now Playing')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.music_note, size: 100, color: Colors.grey),
                  SizedBox(height: 20),
                  Text('لم يتم اختيار أي موسيقى'),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: Text('اختر موسيقى من القائمة'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Now Playing'),
            actions: [
              IconButton(
                icon: Icon(Icons.queue_music),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => PlaylistSheet(),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(125),
                          color: const Color.fromARGB(200, 112, 224, 255),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: Icon(Icons.music_note,
                          size: 120,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 25),

                      Text(
                        music.title,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),

                      Text(
                        music.artist,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      if (music.album != null) ...[
                        SizedBox(height: 5),
                        Text(
                          music.album!,
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                      ],
                      SizedBox(height: 30),

                      // 🔥 شريط التقدم - تم التحديث
                      Column(
                        children: [
                          Slider(
                            value: controller.currentPosition.value.inSeconds.toDouble(),
                            min: 0,
                            max: music.duration.inSeconds.toDouble(),
                            onChanged: (value) {
                              controller.seekTo(Duration(seconds: value.toInt()));
                            },
                            activeColor: const Color.fromARGB(200, 112, 224, 255),
                            inactiveColor: Colors.grey[300],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  controller.formatDuration(controller.currentPosition.value),
                                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                ),
                                Text(
                                  controller.formatDuration(music.duration),
                                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 35),

                      // أزرار التحكم
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: controller.previousSong,
                            icon: Icon(Icons.skip_previous, size: 35),
                          ),
                          SizedBox(width: 25),

                          GetBuilder<MusicController>(
                            id: 'play_pause_button',
                            builder: (ctrl) {
                              return Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color.fromARGB(200, 112, 224, 255),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color.fromARGB(200, 112, 224, 255).withOpacity(0.5),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    if (ctrl.isPlaying.value) {
                                      ctrl.pauseMusic();
                                    } else {
                                      if (ctrl.currentMusic.value == null &&
                                          ctrl.musicList.isNotEmpty) {
                                        ctrl.playMusic(ctrl.musicList.first);
                                      } else {
                                        ctrl.resumeMusic();
                                      }
                                    }
                                  },
                                  icon: Icon(
                                    ctrl.isPlaying.value ? Icons.pause : Icons.play_arrow,
                                    size: 35,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 25),

                          IconButton(
                            onPressed: controller.nextSong,
                            icon: Icon(Icons.skip_next, size: 35),
                          ),
                        ],
                      ),
                      SizedBox(height: 30),

                      // أزرار إضافية
                      GetBuilder<MusicController>(
                        id: 'favorite_button',
                        builder: (ctrl) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () {
                                  if (ctrl.isFavorite(music)) {
                                    ctrl.removeFromFavorites(music);
                                  } else {
                                    ctrl.addToFavorites(music);
                                  }
                                },
                                icon: Icon(
                                  ctrl.isFavorite(music) ? Icons.favorite : Icons.favorite_border,
                                  color: ctrl.isFavorite(music) ? Colors.blueGrey : Colors.grey,
                                  size: 28,
                                ),
                              ),
                              IconButton(
                                onPressed: () {},
                                icon: Icon(Icons.share, size: 28),
                              ),
                              IconButton(
                                onPressed: () {},
                                icon: Icon(Icons.playlist_add, size: 28),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // المشغل المصغر
              GetBuilder<MusicController>(
                id: 'bottom_player_bar',
                builder: (ctrl) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                music.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              SizedBox(height: 2),
                              Text(
                                music.artist,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (ctrl.isPlaying.value) {
                              ctrl.pauseMusic();
                            } else {
                              ctrl.resumeMusic();
                            }
                          },
                          icon: Icon(
                            ctrl.isPlaying.value ? Icons.pause : Icons.play_arrow,
                            color: const Color.fromARGB(200, 112, 224, 255),
                            size: 26,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// قائمة التشغيل - مبسطة
class PlaylistSheet extends StatelessWidget {
  PlaylistSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      padding: EdgeInsets.all(15),
      child: GetBuilder<MusicController>(
        builder: (controller) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'قائمة التشغيل',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(200, 112, 224, 255),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: controller.musicList.length,
                  itemBuilder: (context, index) {
                    final music = controller.musicList[index];
                    final isCurrent = controller.currentMusic.value?.id == music.id;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isCurrent
                            ? const Color.fromARGB(200, 112, 224, 255)
                            : Colors.grey[200],
                        child: Icon(
                          Icons.music_note,
                          size: 20,
                          color: isCurrent ? Colors.white : Colors.grey[600],
                        ),
                      ),
                      title: Text(
                        music.title,
                        style: TextStyle(
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent
                              ? const Color.fromARGB(200, 112, 224, 255)
                              : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        music.artist,
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: controller.isFavorite(music)
                          ? Icon(Icons.favorite, color: Colors.blueGrey, size: 20)
                          : null,
                      onTap: () {
                        controller.playMusic(music);
                        Get.back();
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}