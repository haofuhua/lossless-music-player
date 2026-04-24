import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (ctx, provider, _) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  '设置',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // 音量
              _buildSection(
                title: '音量',
                child: Row(
                  children: [
                    const Icon(Icons.volume_down, color: Colors.grey, size: 20),
                    Expanded(
                      child: Slider(
                        value: provider.volume,
                        min: 0,
                        max: 1,
                        divisions: 20,
                        activeColor: const Color(0xFF6C63FF),
                        onChanged: provider.setVolume,
                      ),
                    ),
                    const Icon(Icons.volume_up, color: Colors.grey, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${(provider.volume * 100).toInt()}%',
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 播放速度
              _buildSection(
                title: '播放速度',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('0.5x',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(
                          '${provider.speed.toStringAsFixed(1)}x',
                          style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        const Text('2.0x',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    Slider(
                      value: provider.speed,
                      min: 0.5,
                      max: 2.0,
                      divisions: 15,
                      activeColor: const Color(0xFF6C63FF),
                      onChanged: provider.setSpeed,
                    ),
                    Wrap(
                      spacing: 8,
                      children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((spd) {
                        final selected =
                            (provider.speed - spd).abs() < 0.01;
                        return GestureDetector(
                          onTap: () => provider.setSpeed(spd),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF1A1A2E),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${spd}x',
                              style: TextStyle(
                                color:
                                    selected ? Colors.white : Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 循环模式
              _buildSection(
                title: '循环模式',
                child: Row(
                  children: RepeatMode.values.map((mode) {
                    final selected = provider.repeatMode == mode;
                    final label = mode == RepeatMode.none
                        ? '顺序播放'
                        : mode == RepeatMode.one
                            ? '单曲循环'
                            : '列表循环';
                    final icon = mode == RepeatMode.none
                        ? Icons.format_list_bulleted
                        : mode == RepeatMode.one
                            ? Icons.repeat_one
                            : Icons.repeat;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => provider.setRepeatMode(mode),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF6C63FF)
                                : const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Icon(icon,
                                  color: selected
                                      ? Colors.white
                                      : Colors.grey,
                                  size: 22),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.grey,
                                    fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // 关于
              _buildSection(
                title: '关于',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('应用名称', '无损音乐播放器'),
                    _buildInfoRow('版本', '1.0.0'),
                    _buildInfoRow('支持格式',
                        'MP3 · FLAC · WAV · AAC · OGG · OPUS · M4A · APE · WV · AIFF'),
                    _buildInfoRow('音频引擎', 'just_audio (高保真解码)'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style:
                    const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style:
                  const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
