import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../widgets/song_tile.dart';

class SongsScreen extends StatefulWidget {
  const SongsScreen({super.key});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (ctx, provider, _) {
        final songs = provider.allSongs;
        return SafeArea(
          child: Column(
            children: [
              // 顶部标题 + 搜索
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '无损音乐',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (provider.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF6C63FF),
                            ),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.grey),
                            onPressed: provider.loadSongs,
                            tooltip: '重新扫描',
                          ),
                      ],
                    ),
                    if (!provider.isLoading && songs.isNotEmpty)
                      Text(
                        '共 ${songs.length} 首',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
              // 搜索框
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: '搜索歌曲、艺术家、专辑...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon:
                        const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.grey, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFF1A1A2E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onChanged: provider.setSearchQuery,
                ),
              ),
              // 歌曲列表
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                                color: Color(0xFF6C63FF)),
                            SizedBox(height: 16),
                            Text('正在扫描音乐文件...',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : songs.isEmpty
                        ? _buildEmpty(provider)
                        : ListView.builder(
                            padding: const EdgeInsets.only(
                                bottom: 120, left: 8, right: 8),
                            itemCount: songs.length,
                            itemBuilder: (ctx, i) => SongTile(
                              song: songs[i],
                              isPlaying:
                                  provider.currentSong?.id == songs[i].id &&
                                      provider.isPlaying,
                              onTap: () => provider.playSong(songs[i],
                                  fromList: songs),
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmpty(MusicProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.music_off, size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            '未找到音乐文件',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            '请确保已授予存储权限\n并且设备上有音乐文件',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: provider.loadSongs,
            icon: const Icon(Icons.refresh),
            label: const Text('重新扫描'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
