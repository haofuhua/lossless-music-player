import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../providers/music_provider.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (ctx, provider, _) {
        final song = provider.currentSong;
        if (song == null) return const SizedBox();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // 封面
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: QueryArtworkWidget(
                    id: song.albumId ?? song.id,
                    type: ArtworkType.ALBUM,
                    artworkBorder: BorderRadius.zero,
                    artworkFit: BoxFit.cover,
                    artworkWidth: 44,
                    artworkHeight: 44,
                    nullArtworkWidget: Container(
                      width: 44,
                      height: 44,
                      color: const Color(0xFF0D0D1A),
                      child: const Icon(
                        Icons.music_note,
                        color: Color(0xFF6C63FF),
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      song.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      song.artist,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // 进度条
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: provider.duration.inMilliseconds > 0
                          ? (provider.position.inMilliseconds /
                                  provider.duration.inMilliseconds)
                              .clamp(0.0, 1.0)
                          : 0.0,
                      backgroundColor: const Color(0xFF2A2A3E),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF6C63FF)),
                      minHeight: 2,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // 上一曲
              IconButton(
                icon: const Icon(Icons.skip_previous_rounded,
                    color: Colors.white, size: 24),
                onPressed: provider.previous,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              // 播放/暂停
              IconButton(
                icon: Icon(
                  provider.isPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_filled_rounded,
                  color: const Color(0xFF6C63FF),
                  size: 36,
                ),
                onPressed: provider.togglePlay,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              // 下一曲
              IconButton(
                icon: const Icon(Icons.skip_next_rounded,
                    color: Colors.white, size: 24),
                onPressed: provider.next,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        );
      },
    );
  }
}
