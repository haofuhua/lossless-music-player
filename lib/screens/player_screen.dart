import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../providers/music_provider.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (ctx, provider, _) {
        final song = provider.currentSong;
        if (song == null) return const SizedBox();

        return Scaffold(
          backgroundColor: const Color(0xFF0D0D1A),
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.keyboard_arrow_down, size: 32),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                const Text('正在播放',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(
                  song.album,
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(
                  song.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: song.isFavorite
                      ? Colors.redAccent
                      : Colors.grey,
                ),
                onPressed: () => provider.toggleFavorite(song),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // 专辑封面
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withOpacity(0.3),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: QueryArtworkWidget(
                              id: song.albumId ?? song.id,
                              type: ArtworkType.ALBUM,
                              artworkBorder: BorderRadius.circular(24),
                              artworkFit: BoxFit.cover,
                              artworkWidth: double.infinity,
                              artworkHeight: double.infinity,
                              nullArtworkWidget: Container(
                                color: const Color(0xFF1A1A2E),
                                child: const Icon(
                                  Icons.music_note,
                                  color: Color(0xFF6C63FF),
                                  size: 80,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 歌曲信息
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          song.artist,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (song.format.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: const Color(0xFF6C63FF)
                                        .withOpacity(0.5)),
                              ),
                              child: Text(
                                song.format,
                                style: const TextStyle(
                                  color: Color(0xFF6C63FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // 进度条
                  _buildProgressBar(provider),
                  const SizedBox(height: 16),
                  // 控制按钮
                  _buildControls(provider),
                  const SizedBox(height: 16),
                  // 底部功能行
                  _buildBottomRow(provider),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(MusicProvider provider) {
    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape:
                const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: const Color(0xFF6C63FF),
            inactiveTrackColor: const Color(0xFF2A2A3E),
            thumbColor: Colors.white,
            overlayColor: const Color(0xFF6C63FF).withOpacity(0.2),
          ),
          child: Slider(
            value: provider.duration.inMilliseconds > 0
                ? (provider.position.inMilliseconds /
                        provider.duration.inMilliseconds)
                    .clamp(0.0, 1.0)
                : 0.0,
            onChanged: (val) {
              final ms =
                  (val * provider.duration.inMilliseconds).toInt();
              provider.seekTo(Duration(milliseconds: ms));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(provider.position),
                style:
                    const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                _formatDuration(provider.duration),
                style:
                    const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(MusicProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 随机
        IconButton(
          icon: Icon(
            Icons.shuffle,
            color: provider.isShuffled
                ? const Color(0xFF6C63FF)
                : Colors.grey,
            size: 26,
          ),
          onPressed: provider.toggleShuffle,
        ),
        // 上一曲
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded,
              color: Colors.white, size: 38),
          onPressed: provider.previous,
        ),
        // 播放/暂停
        GestureDetector(
          onTap: provider.togglePlay,
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFF6C63FF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x556C63FF),
                  blurRadius: 20,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(
              provider.isPlaying
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        // 下一曲
        IconButton(
          icon: const Icon(Icons.skip_next_rounded,
              color: Colors.white, size: 38),
          onPressed: provider.next,
        ),
        // 循环
        IconButton(
          icon: Icon(
            provider.repeatMode == RepeatMode.one
                ? Icons.repeat_one
                : Icons.repeat,
            color: provider.repeatMode != RepeatMode.none
                ? const Color(0xFF6C63FF)
                : Colors.grey,
            size: 26,
          ),
          onPressed: () {
            final modes = RepeatMode.values;
            final idx =
                (modes.indexOf(provider.repeatMode) + 1) % modes.length;
            provider.setRepeatMode(modes[idx]);
          },
        ),
      ],
    );
  }

  Widget _buildBottomRow(MusicProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 音量图标
        Row(
          children: [
            const Icon(Icons.volume_down, color: Colors.grey, size: 18),
            SizedBox(
              width: 100,
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 2,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 6),
                  activeTrackColor: Colors.grey,
                  inactiveTrackColor: const Color(0xFF2A2A3E),
                  thumbColor: Colors.white,
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: Slider(
                  value: provider.volume,
                  min: 0,
                  max: 1,
                  onChanged: provider.setVolume,
                ),
              ),
            ),
            const Icon(Icons.volume_up, color: Colors.grey, size: 18),
          ],
        ),
        // 播放速度
        GestureDetector(
          onTap: () => _showSpeedDialog(provider),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${provider.speed.toStringAsFixed(1)}x',
              style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  void _showSpeedDialog(MusicProvider provider) {
    // 使用 provider 上下文外部无法弹窗，实际可扩展
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
