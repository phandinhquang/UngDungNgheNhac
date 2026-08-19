import 'package:flutter/material.dart';
import '../services/spotify_service.dart';

class AlbumDetailScreen extends StatefulWidget {
  final Map<String, dynamic> album;
  const AlbumDetailScreen({super.key, required this.album});

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  final SpotifyService _spotify = SpotifyService();
  Map<String, dynamic>? _albumDetail;
  bool _isLoading = true;

  static const Color neonPink = Color(0xFFFF2D78);
  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final detail =
    await _spotify.getAlbumDetail(widget.album['id']);
    if (mounted) {
      setState(() {
        _albumDetail = detail;
        _isLoading = false;
      });
    }
  }

  String _formatDuration(int ms) {
    final minutes = (ms ~/ 60000);
    final seconds = ((ms % 60000) ~/ 1000).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final album = _albumDetail ?? widget.album;
    final tracks =
        (album['tracks'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
            [];

    return Scaffold(
      backgroundColor: bgDark,
      body: CustomScrollView(
        slivers: [
          // ─── APP BAR CÓ ẢNH NỀN ────────────────────────
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: bgDark,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios,
                    color: Colors.white, size: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Ảnh album
                  album['image'] != null
                      ? Image.network(
                    album['image'],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF1A1A1A),
                    ),
                  )
                      : Container(color: const Color(0xFF1A1A1A)),

                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          bgDark.withOpacity(0.7),
                          bgDark,
                        ],
                        stops: const [0.3, 0.7, 1.0],
                      ),
                    ),
                  ),

                  // Tên album + nghệ sĩ
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          album['name'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person,
                                color: Colors.white54, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              album['artist'] ?? '',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                            if (album['release_date'] != null &&
                                album['release_date']
                                    .toString()
                                    .isNotEmpty) ...[
                              const SizedBox(width: 12),
                              const Icon(Icons.calendar_today,
                                  color: Colors.white38, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                album['release_date']
                                    .toString()
                                    .substring(0, 4),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── ACTION BUTTONS ─────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Row(
                children: [
                  // Nút Play all
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [neonPink, Colors.deepPurple],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: neonPink.withOpacity(0.35),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 22),
                          SizedBox(width: 6),
                          Text(
                            'Phát tất cả',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Nút shuffle
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Icon(Icons.shuffle_rounded,
                        color: Colors.white54, size: 20),
                  ),

                  const SizedBox(width: 10),

                  // Nút thêm vào yêu thích
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Icon(Icons.favorite_border_rounded,
                        color: Colors.white54, size: 20),
                  ),
                ],
              ),
            ),
          ),

          // ─── LOADING TRACKS ─────────────────────────────
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: neonPink),
                ),
              ),
            )
          else if (tracks.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('Không có track nào',
                      style: TextStyle(color: Colors.white38)),
                ),
              ),
            )
          else ...[
              // Header danh sách
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        '${tracks.length} bài hát',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Danh sách track
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final track = tracks[index];
                    return _buildTrackRow(track, index);
                  },
                  childCount: tracks.length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
        ],
      ),
    );
  }

  Widget _buildTrackRow(Map<String, dynamic> track, int index) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // Track number
          SizedBox(
            width: 28,
            child: Text(
              '${track['track_number'] ?? index + 1}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(width: 12),

          // Tên + nghệ sĩ
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track['name'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  track['artist'] ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Duration
          if (track['duration_ms'] != null && track['duration_ms'] > 0)
            Text(
              _formatDuration(track['duration_ms']),
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 12,
              ),
            ),

          const SizedBox(width: 10),

          // Nút play
          GestureDetector(
            onTap: () {
              // TODO: phát preview (thành viên 3)
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: track['preview_url'] != null
                    ? neonPink.withOpacity(0.15)
                    : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: track['preview_url'] != null
                      ? neonPink.withOpacity(0.4)
                      : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: track['preview_url'] != null
                    ? neonPink
                    : Colors.white24,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}