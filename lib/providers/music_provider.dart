import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/song.dart';

enum RepeatMode { none, one, all }

class MusicProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<Song> _allSongs = [];
  List<Song> _playlist = [];
  List<Song> _favorites = [];
  int _currentIndex = -1;
  bool _isLoading = false;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  RepeatMode _repeatMode = RepeatMode.none;
  bool _isShuffled = false;
  double _volume = 1.0;
  double _speed = 1.0;
  String _searchQuery = '';

  // Getters
  List<Song> get allSongs => _searchQuery.isEmpty
      ? _allSongs
      : _allSongs
          .where((s) =>
              s.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.artist.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.album.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  List<Song> get playlist => _playlist;
  List<Song> get favorites => _favorites;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  RepeatMode get repeatMode => _repeatMode;
  bool get isShuffled => _isShuffled;
  double get volume => _volume;
  double get speed => _speed;
  String get searchQuery => _searchQuery;
  AudioPlayer get player => _player;

  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _playlist.length)
          ? _playlist[_currentIndex]
          : null;

  MusicProvider() {
    _initPlayer();
    _loadFavorites();
  }

  void _initPlayer() {
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
      if (state.processingState == ProcessingState.completed) {
        _handleSongCompleted();
      }
    });

    _player.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _player.durationStream.listen((dur) {
      _duration = dur ?? Duration.zero;
      notifyListeners();
    });
  }

  void _handleSongCompleted() {
    switch (_repeatMode) {
      case RepeatMode.one:
        _player.seek(Duration.zero);
        _player.play();
        break;
      case RepeatMode.all:
        next();
        break;
      case RepeatMode.none:
        if (_currentIndex < _playlist.length - 1) {
          next();
        }
        break;
    }
  }

  Future<void> loadSongs() async {
    _isLoading = true;
    notifyListeners();

    try {
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      _allSongs = songs
          .where((s) => s.isMusic == true && (s.duration ?? 0) > 5000)
          .map((s) => Song(
                id: s.id,
                title: s.title,
                artist: s.artist ?? '未知艺术家',
                album: s.album ?? '未知专辑',
                filePath: s.data,
                duration: s.duration ?? 0,
                albumId: s.albumId,
                fileSize: s.size ?? 0,
                format: s.fileExtension?.toUpperCase() ?? '',
                isFavorite: _favorites.any((f) => f.id == s.id),
              ))
          .toList();

      _playlist = List.from(_allSongs);
    } catch (e) {
      debugPrint('加载歌曲失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> playSong(Song song, {List<Song>? fromList}) async {
    final list = fromList ?? _allSongs;
    _playlist = List.from(list);
    _currentIndex = _playlist.indexWhere((s) => s.id == song.id);
    if (_currentIndex < 0) {
      _playlist.insert(0, song);
      _currentIndex = 0;
    }
    await _loadAndPlay();
    notifyListeners();
  }

  Future<void> _loadAndPlay() async {
    final song = currentSong;
    if (song == null) return;
    try {
      await _player.setFilePath(song.filePath);
      await _player.play();
    } catch (e) {
      debugPrint('播放失败: $e');
    }
  }

  Future<void> togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      if (currentSong != null) {
        await _player.play();
      }
    }
  }

  Future<void> next() async {
    if (_playlist.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _playlist.length;
    await _loadAndPlay();
    notifyListeners();
  }

  Future<void> previous() async {
    if (_playlist.isEmpty) return;
    if (_position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    _currentIndex =
        (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await _loadAndPlay();
    notifyListeners();
  }

  Future<void> seekTo(Duration position) async {
    await _player.seek(position);
  }

  void setRepeatMode(RepeatMode mode) {
    _repeatMode = mode;
    notifyListeners();
  }

  void toggleShuffle() {
    _isShuffled = !_isShuffled;
    if (_isShuffled) {
      final current = currentSong;
      _playlist.shuffle();
      if (current != null) {
        _currentIndex = _playlist.indexWhere((s) => s.id == current.id);
      }
    } else {
      final current = currentSong;
      _playlist = List.from(_allSongs);
      if (current != null) {
        _currentIndex = _playlist.indexWhere((s) => s.id == current.id);
      }
    }
    notifyListeners();
  }

  Future<void> setVolume(double vol) async {
    _volume = vol.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
    notifyListeners();
  }

  Future<void> setSpeed(double spd) async {
    _speed = spd.clamp(0.5, 2.0);
    await _player.setSpeed(_speed);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // 收藏
  void toggleFavorite(Song song) {
    song.isFavorite = !song.isFavorite;
    if (song.isFavorite) {
      if (!_favorites.any((f) => f.id == song.id)) {
        _favorites.add(song);
      }
    } else {
      _favorites.removeWhere((f) => f.id == song.id);
    }
    _saveFavorites();
    notifyListeners();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('favorites');
    if (json != null) {
      final list = jsonDecode(json) as List;
      _favorites = list.map((e) => Song.fromJson(e)).toList();
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_favorites.map((s) => s.toJson()).toList());
    await prefs.setString('favorites', json);
  }

  // 获取专辑封面
  Future<ArtworkModel?> getArtwork(int id) async {
    try {
      return await _audioQuery.queryArtwork(
        id,
        ArtworkType.AUDIO,
        quality: 100,
        size: 500,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
