class Song {
  final int id;
  final String title;
  final String artist;
  final String album;
  final String filePath;
  final int duration; // 毫秒
  final String? albumArtPath;
  final int? albumId;
  final int fileSize; // 字节
  final String format;
  bool isFavorite;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.filePath,
    required this.duration,
    this.albumArtPath,
    this.albumId,
    this.fileSize = 0,
    this.format = '',
    this.isFavorite = false,
  });

  String get durationFormatted {
    final ms = Duration(milliseconds: duration);
    final minutes = ms.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = ms.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = ms.inHours;
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  String get fileSizeFormatted {
    if (fileSize == 0) return '';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'filePath': filePath,
        'duration': duration,
        'albumArtPath': albumArtPath,
        'albumId': albumId,
        'fileSize': fileSize,
        'format': format,
        'isFavorite': isFavorite,
      };

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as int,
        title: json['title'] as String,
        artist: json['artist'] as String,
        album: json['album'] as String,
        filePath: json['filePath'] as String,
        duration: json['duration'] as int,
        albumArtPath: json['albumArtPath'] as String?,
        albumId: json['albumId'] as int?,
        fileSize: json['fileSize'] as int? ?? 0,
        format: json['format'] as String? ?? '',
        isFavorite: json['isFavorite'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Song && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
