import 'dart:async';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

class Music {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String url;
  final Duration duration;

  Music({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    required this.url,
    required this.duration,
  });
}

class MusicController extends GetxController {
  final RxList<Music> musicList = <Music>[].obs;
  final Rx<Music?> currentMusic = Rx<Music?>(null);
  final RxBool isPlaying = false.obs;
  final Rx<Duration> currentPosition = Duration.zero.obs;
  final Rx<Duration> totalDuration = Duration.zero.obs;

  late Box musicBox;
  Timer? _timer;
  bool _isInitialized = false;

  @override
  void onInit() {
    super.onInit();
    initMusicController();
  }

  Future<void> initMusicController() async {
    try {
      musicBox = await Hive.openBox('music');
      _isInitialized = true;
      loadSampleMusic();
      print('MusicController initialized successfully');
    } catch (e) {
      print('Error initializing MusicController: $e');
    }
  }

  void loadSampleMusic() {
    musicList.value = [
      Music(
        id: '1',
        title: 'أغنية حب',
        artist: 'فنان 1',
        album: 'ألبوم 2024',
        url: 'assets/music/song1.mp3',
        duration: Duration(minutes: 3, seconds: 30),
      ),
      Music(
        id: '2',
        title: 'نشيد وطني',
        artist: 'فنان 2',
        album: 'الأفضل',
        url: 'assets/music/song2.mp3',
        duration: Duration(minutes: 4, seconds: 15),
      ),
      Music(
        id: '3',
        title: 'موسيقى هادئة',
        artist: 'فنان 3',
        url: 'assets/music/song3.mp3',
        duration: Duration(minutes: 2, seconds: 45),
      ),
      Music(
        id: '4',
        title: 'أغنية سريعة',
        artist: 'فنان 4',
        album: 'الصيف',
        url: 'assets/music/song4.mp3',
        duration: Duration(minutes: 3, seconds: 0),
      ),
      Music(
        id: '5',
        title: 'موسيقى كلاسيكية',
        artist: 'فنان 5',
        url: 'assets/music/song5.mp3',
        duration: Duration(minutes: 5, seconds: 20),
      ),
    ];
  }

  void playMusic(Music music) {
    currentMusic.value = music;
    isPlaying.value = true;
    totalDuration.value = music.duration;
    currentPosition.value = Duration.zero;

    _startPlaybackTimer();

    print('Playing: ${music.title} - Duration: ${music.duration.inSeconds} seconds');

    update(['music_player_screen', 'play_pause_button', 'bottom_player_bar']);
  }

  void pauseMusic() {
    isPlaying.value = false;
    _timer?.cancel();
    _timer = null;

    print('Music paused at: ${currentPosition.value}');

    update(['play_pause_button', 'bottom_player_bar']);
  }

  void resumeMusic() {
    isPlaying.value = true;
    _startPlaybackTimer();

    print('Music resumed from: ${currentPosition.value}');

    update(['play_pause_button', 'bottom_player_bar']);
  }

  void stopMusic() {
    isPlaying.value = false;
    currentPosition.value = Duration.zero;
    _timer?.cancel();
    _timer = null;

    update(['music_player_screen', 'play_pause_button', 'bottom_player_bar']);
  }

  void _startPlaybackTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (isPlaying.value && currentMusic.value != null) {
        if (currentPosition.value < totalDuration.value) {
          currentPosition.value += Duration(seconds: 1);

          update(['music_player_screen']);

          if (currentPosition.value.inSeconds % 10 == 0) {
            print('Current position: ${currentPosition.value} / ${totalDuration.value}');
          }
        } else {
          stopMusic();
          nextSong();
        }
      }
    });
  }

  void seekTo(Duration position) {
    if (currentMusic.value != null) {
      final newPosition = position < totalDuration.value ? position : totalDuration.value;
      currentPosition.value = newPosition;

      print('Seek to: ${formatDuration(newPosition)}');

      update(['music_player_screen']);
    }
  }

  void nextSong() {
    if (musicList.isNotEmpty && currentMusic.value != null) {
      final currentIndex = musicList.indexWhere((m) => m.id == currentMusic.value!.id);
      final nextIndex = (currentIndex + 1) % musicList.length;
      playMusic(musicList[nextIndex]);
    }
  }

  void previousSong() {
    if (musicList.isNotEmpty && currentMusic.value != null) {
      final currentIndex = musicList.indexWhere((m) => m.id == currentMusic.value!.id);
      final prevIndex = (currentIndex - 1 + musicList.length) % musicList.length;
      playMusic(musicList[prevIndex]);
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (hours > 0) {
      return '${twoDigits(hours)}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  // ✅ الدوال المتبقية

  void addToFavorites(Music music) {
    try {
      if (_isInitialized) {
        final favorites = musicBox.get('favorites', defaultValue: <String>[]);
        if (!favorites.contains(music.id)) {
          favorites.add(music.id);
          musicBox.put('favorites', favorites);
          print('Added to favorites: ${music.title}');

          // تحديث الواجهة
          update(['favorite_button', 'playlist_sheet']);
        }
      }
    } catch (e) {
      print('Error adding to favorites: $e');
    }
  }

  void removeFromFavorites(Music music) {
    try {
      if (_isInitialized) {
        final favorites = musicBox.get('favorites', defaultValue: <String>[]);
        favorites.remove(music.id);
        musicBox.put('favorites', favorites);
        print('Removed from favorites: ${music.title}');

        // تحديث الواجهة
        update(['favorite_button', 'playlist_sheet']);
      }
    } catch (e) {
      print('Error removing from favorites: $e');
    }
  }

  bool isFavorite(Music music) {
    try {
      if (_isInitialized) {
        final favorites = musicBox.get('favorites', defaultValue: <String>[]);
        return favorites.contains(music.id);
      }
      return false;
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }

  List<Music> get favoriteSongs {
    if (!_isInitialized) return [];

    final favorites = musicBox.get('favorites', defaultValue: <String>[]);
    return musicList.where((music) => favorites.contains(music.id)).toList();
  }

  List<Music> searchMusic(String query) {
    if (query.isEmpty) return musicList;

    return musicList.where((music) {
      return music.title.toLowerCase().contains(query.toLowerCase()) ||
          music.artist.toLowerCase().contains(query.toLowerCase()) ||
          (music.album?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  void toggleFavorite(Music music) {
    if (isFavorite(music)) {
      removeFromFavorites(music);
    } else {
      addToFavorites(music);
    }
  }

  Music? getMusicById(String id) {
    try {
      return musicList.firstWhere((music) => music.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Music> getPlaylist() {
    return musicList;
  }

  void addMusicToPlaylist(Music music) {
    musicList.add(music);
    update(['playlist_sheet']);
  }

  void removeMusicFromPlaylist(String id) {
    musicList.removeWhere((music) => music.id == id);
    update(['playlist_sheet']);
  }

  void clearPlaylist() {
    musicList.clear();
    update(['playlist_sheet']);
  }

  void shufflePlaylist() {
    musicList.shuffle();
    update(['playlist_sheet']);
  }

  void sortPlaylistByTitle() {
    musicList.sort((a, b) => a.title.compareTo(b.title));
    update(['playlist_sheet']);
  }

  void sortPlaylistByArtist() {
    musicList.sort((a, b) => a.artist.compareTo(b.artist));
    update(['playlist_sheet']);
  }

  Duration getTotalDuration() {
    return musicList.fold(
      Duration.zero,
          (total, music) => total + music.duration,
    );
  }

  int getTotalSongs() {
    return musicList.length;
  }

  bool get hasMusic => musicList.isNotEmpty;

  Music? getNextSong() {
    if (musicList.isEmpty || currentMusic.value == null) return null;

    final currentIndex = musicList.indexWhere((m) => m.id == currentMusic.value!.id);
    final nextIndex = (currentIndex + 1) % musicList.length;
    return musicList[nextIndex];
  }

  Music? getPreviousSong() {
    if (musicList.isEmpty || currentMusic.value == null) return null;

    final currentIndex = musicList.indexWhere((m) => m.id == currentMusic.value!.id);
    final prevIndex = (currentIndex - 1 + musicList.length) % musicList.length;
    return musicList[prevIndex];
  }

  double getProgressPercentage() {
    if (totalDuration.value.inSeconds == 0) return 0.0;

    return currentPosition.value.inSeconds / totalDuration.value.inSeconds;
  }

  void resetPlayer() {
    currentMusic.value = null;
    isPlaying.value = false;
    currentPosition.value = Duration.zero;
    totalDuration.value = Duration.zero;
    _timer?.cancel();
    _timer = null;

    update(['music_player_screen', 'play_pause_button', 'bottom_player_bar']);
  }

  void testTimer() {
    print('=== Testing Timer ===');
    print('isPlaying: ${isPlaying.value}');
    print('Current position: ${currentPosition.value}');
    print('Timer running: ${_timer?.isActive ?? false}');

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      print('Timer tick: ${DateTime.now()}');
      if (isPlaying.value) {
        currentPosition.value += Duration(seconds: 1);
        print('Position: ${formatDuration(currentPosition.value)}');
        update(['music_player_screen']);
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}