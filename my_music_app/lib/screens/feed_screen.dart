import 'package:flutter/material.dart';
import '../services/spotify_service.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen>
    with SingleTickerProviderStateMixin {
  final SpotifyService _spotify = SpotifyService();
  late TabController _tabController;

  List<Map<String, dynamic>> _hiphopTracks = [];
  List<Map<String, dynamic>> _rapTracks = [];
  List<Map<String, dynamic>> _rndTracks = [];
  bool _isLoading = true;

  static const Color neonPink = Color(0xFFFF2D78);
  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _spotify.searchByGenre('hiphop viet'),
      _spotify.searchByGenre('rap viet mck den vau'),
      _spotify.searchByGenre('rnb viet tlinh'),
    ]);

    if (mounted) {
      setState(() {
        _hiphopTracks = results[0];
        _rapTracks = results[1];
        _rndTracks = results[2];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── HEADER ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Feed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Nhạc trẻ · Hiphop · Hiện đại',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  // Nút refresh
                  GestureDetector(
                    onTap: _loadData,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.08)),
                      ),
                      child: const Icon(Icons.refresh_rounded,
                          color: Colors.white54, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ─── BANNER NỔI BẬT ───────────────────────────
            if (!_isLoading && _hiphopTracks.isNotEmpty)
              _buildFeaturedBanner(_hiphopTracks.first),

            const SizedBox(height: 16),

            // ─── TAB BAR ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: neonPink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white38,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Hiphop'),
                    Tab(text: 'Rap Việt'),
                    Tab(text: 'R&B'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ─── TAB CONTENT ──────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: neonPink),
              )
                  : TabBarView(
                controller: _tabController,
                children: [
                  _buildTrackList(_hiphopTracks),
                  _buildTrackList(_rapTracks),
                  _buildTrackList(_rndTracks),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── BANNER BÀI NỔI BẬT ──────────────────────────────────
  Widget _buildFeaturedBanner(Map<String, dynamic> track) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              neonPink.withOpacity(0.8),
              Colors.deepPurple.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Ảnh mờ nền
            if (track['image'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  track['image'],
                  width: double.infinity,
                  height: 130,
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.55),
                  colorBlendMode: BlendMode.darken,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),

            // Nội dung
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Ảnh nhỏ
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: track['image'] != null
                        ? Image.network(
                      track['image'],
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      width: 72,
                      height: 72,
                      color: Colors.white12,
                      child: const Icon(Icons.music_note,
                          color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: neonPink,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '🔥 Hot nhất',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          track['name'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          track['artist'] ?? '',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Nút play lớn
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: neonPink.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Color(0xFFFF2D78), size: 28),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── DANH SÁCH BÀI HÁT ───────────────────────────────────
  Widget _buildTrackList(List<Map<String, dynamic>> tracks) {
    if (tracks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.music_off, color: Colors.white12, size: 52),
            const SizedBox(height: 12),
            Text(
              'Không có dữ liệu',
              style: TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: neonPink,
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          return _buildTrackCard(tracks[index], index);
        },
      ),
    );
  }

  Widget _buildTrackCard(Map<String, dynamic> track, int index) {
    final bool isTop3 = index < 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isTop3
              ? neonPink.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          // Số thứ tự
          SizedBox(
            width: 30,
            child: isTop3
                ? Text(
              '${index + 1}',
              style: TextStyle(
                color: neonPink,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            )
                : Text(
              '${index + 1}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.25),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(width: 8),

          // Ảnh bài hát
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: track['image'] != null
                    ? Image.network(
                  track['image'],
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _thumbPlaceholder(),
                )
                    : _thumbPlaceholder(),
              ),
              // Badge top 1
              if (index == 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD700),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.star,
                        color: Colors.white, size: 10),
                  ),
                ),
            ],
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
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.person_outline,
                        color: Colors.white38, size: 12),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        track['artist'] ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Preview badge + nút play
          Column(
            children: [
              if (track['preview_url'] != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: neonPink.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border:
                    Border.all(color: neonPink.withOpacity(0.35)),
                  ),
                  child: const Text(
                    'Preview',
                    style: TextStyle(color: neonPink, fontSize: 9),
                  ),
                ),
              GestureDetector(
                onTap: () {
                  // TODO: phát nhạc preview (thành viên 3)
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        neonPink,
                        Colors.deepPurple,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: neonPink.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [
            neonPink.withOpacity(0.5),
            Colors.purple.withOpacity(0.5)
          ],
        ),
      ),
      child: const Icon(Icons.music_note, color: Colors.white54, size: 24),
    );
  }
}