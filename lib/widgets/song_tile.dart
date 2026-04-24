import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final bool isPlaying;
  final VoidCallback onTap;

  const SongTile({
    super.key,
    required this.song,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            children: [
              QueryArtworkWidget(
                id: song.albumId ?? song.id,
                type: ArtworkType.ALBUM,
                artworkBorder: BorderRadius.zero,
                artworkFit: BoxFit.cover,
                artworkWidth: 48,
                artworkHeight: 48,
                nullArtworkWidget: Container(
                  width: 48,
                  height: 48,
                  color: const Color(0xFF1A1A2E),
                  child: const Icon(
                    Icons.music_note,
                    color: Color(0xFF6C63FF),
                    size: 24,
                  ),
                ),
              ),
              if (isPlaying)
                Container(
                  color: Colors.black45,
                  child: const Center(
                    child: Icon(
                      Icons.equalizer,
                      color: Color(0xFF6C63FF),
                      size: 22,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      title: Text(
        song.title,
        style: TextStyle(
          color: isPlaying ? const Color(0xFF6C63FF) : Colors.white,
          fontSize: 14,
          fontWeight: isPlaying ? FontWeight.w600 : FontWeight.normal,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${song.artist}${song.format.isNotEmpty ? ' · ${song.format}' : ''}',
        style: const TextStyle(color: Colors.grey, fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            song.durationFormatted,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(width: 4),
          Consumer<MusicProvider>(
            builder: (ctx, provider, _) => IconButton(
              icon: Icon(
                song.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: song.isFavorite ? Colors.redAccent : Colors.grey,
                size: 20,
              ),
              onPressed: () => provider.toggleFavorite(song),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ),
        ],
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      hoverColor: const Color(0xFF1A1A2E),
    );
  }
}
