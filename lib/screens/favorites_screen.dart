import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../widgets/song_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (ctx, provider, _) {
        final favs = provider.favorites;
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '我的收藏',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (favs.isNotEmpty)
                      Text(
                        '共 ${favs.length} 首',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: favs.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border,
                                size: 72, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              '还没有收藏的歌曲',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 18),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '在歌曲列表中点击心形图标\n将喜欢的歌曲加入收藏',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                            bottom: 120, left: 8, right: 8),
                        itemCount: favs.length,
                        itemBuilder: (ctx, i) => SongTile(
                          song: favs[i],
                          isPlaying:
                              provider.currentSong?.id == favs[i].id &&
                                  provider.isPlaying,
                          onTap: () =>
                              provider.playSong(favs[i], fromList: favs),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
