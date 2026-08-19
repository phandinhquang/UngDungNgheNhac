import 'package:flutter/material.dart';
import '../services/spotify_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final SpotifyService _spotify = SpotifyService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Map<String, List<Map<String, dynamic>>> _searchResults = {};
  bool _isSearching = false;
  bool _isLoading = false;
  String _lastQuery = '';

  static const Color neonPink = Color(0xFFFF2D78);
  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF1A1A1A);

  // Thể loại + màu + icon
  final List<Map<String, dynamic>> _genres = [
    {'label': 'Acoustic', 'color': const Color(0xFF1E3A5F), 'query': 'acoustic', 'icon': Icons.piano},
    {'label': 'Rock', 'color': const Color(0xFF5F1E1E), 'query': 'rock', 'icon': Icons.electric_bolt},
    {'label': 'Rap', 'color': const Color(0xFF2A1E5F), 'query': 'rap viet', 'icon': Icons.mic},
    {'label': 'R&B', 'color': const Color(0xFF1E5F3A), 'query': 'rnb', 'icon': Icons.queue_music},
    {'label': 'Soul', 'color': const Color(0xFF5F3A1E), 'query': 'soul', 'icon': Icons.self_improvement},
    {'label': 'Ballad', 'color': const Color(0xFF1E4A5F), 'query': 'ballad viet', 'icon': Icons.music_note},
    {'label': 'Hiphop', 'color': const Color(0xFF4A1E5F), 'query': 'hiphop viet', 'icon': Icons.headphones},
    {'label': 'V-Pop', 'color': const Color(0xFF5F1E4A), 'query': 'vpop', 'icon': Icons.star},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = {};
      });
      return;
    }

    if (query == _lastQuery) return;
    _lastQuery = query;

    setState(() => _isLoading = true);

    final results = await _spotify.search(query.trim());

    if (mounted && query == _lastQuery) {
      setState(() {
        _searchResults = results;
        _isSearching = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _searchGenre(String query, String label) async {
    _searchController.text = label;
    _focusNode.unfocus();
    _lastQuery = '';
    await _handleSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (val) {
                    if (val.isEmpty) {
                      setState(() {
                        _isSearching = false;
                        _searchResults = {};
                        _lastQuery = '';
                      });
                    }
                  },
                  onSubmitted: _handleSearch,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm bài hát, nghệ sĩ...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                    prefixIcon: const Icon(Icons.search, color: Colors.white38),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.white38),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _isSearching = false;
                          _searchResults = {};
                          _lastQuery = '';
                        });
                      },
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Nội dung
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: neonPink),
              )
                  : _isSearching
                  ? _buildSearchResults()
                  : _buildGenreGrid(),
            ),
          ],
        ),
      ),
    );
  }

  // ─── LƯỚI THỂ LOẠI ───────────────────────────────────────
  Widget _buildGenreGrid() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thể loại',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _genres.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.7,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final genre = _genres[index];
              return GestureDetector(
                onTap: () => _searchGenre(
                  genre['query'] as String,
                  genre['label'] as String,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: genre['color'] as Color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      // Icon nền
                      Positioned(
                        right: -8,
                        bottom: -8,
                        child: Icon(
                          genre['icon'] as IconData,
                          size: 64,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      // Label
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          genre['label'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ─── KẾT QUẢ TÌM KIẾM ────────────────────────────────────
  Widget _buildSearchResults() {
    final tracks = _searchResults['tracks'] ?? [];
    final artists = _searchResults['artists'] ?? [];
    final albums = _searchResults['albums'] ?? [];

    if (tracks.isEmpty && artists.isEmpty && albums.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, color: Colors.white24, size: 52),
            const SizedBox(height: 12),
            Text(
              'Không tìm thấy kết quả',
              style: TextStyle(color: Colors.white38, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // Bài hát
        if (tracks.isNotEmpty) ...[
          _buildResultHeader('Bài hát'),
          ...tracks.map((t) => _buildTrackTile(t)),
          const SizedBox(height: 20),
        ],

        // Nghệ sĩ
        if (artists.isNotEmpty) ...[
          _buildResultHeader('Nghệ sĩ'),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: artists.length,
              itemBuilder: (context, index) =>
                  _buildArtistChip(artists[index]),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Album
        if (albums.isNotEmpty) ...[
          _buildResultHeader('Album'),
          ...albums.map((a) => _buildAlbumTile(a)),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildResultHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Tile bài hát
  Widget _buildTrackTile(Map<String, dynamic> track) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Ảnh
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: track['image'] != null
                ? Image.network(
              track['image'],
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _thumbPlaceholder(),
            )
                : _thumbPlaceholder(),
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
                const SizedBox(height: 3),
                Text(
                  track['artist'] ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Preview badge
          if (track['preview_url'] != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: neonPink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: neonPink.withOpacity(0.4)),
              ),
              child: const Text(
                'Preview',
                style: TextStyle(color: neonPink, fontSize: 10),
              ),
            ),

          const SizedBox(width: 8),

          // Nút play
          GestureDetector(
            onTap: () {
              // TODO: phát preview (thành viên 3)
            },
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: neonPink.withOpacity(0.15),
                border: Border.all(color: neonPink.withOpacity(0.4)),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: neonPink,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Chip nghệ sĩ
  Widget _buildArtistChip(Map<String, dynamic> artist) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          ClipOval(
            child: artist['image'] != null
                ? Image.network(
              artist['image'],
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _artistPlaceholder(),
            )
                : _artistPlaceholder(),
          ),
          const SizedBox(height: 6),
          Text(
            artist['name'] ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Tile album
  Widget _buildAlbumTile(Map<String, dynamic> album) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: album['image'] != null
                ? Image.network(
              album['image'],
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _thumbPlaceholder(),
            )
                : _thumbPlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  album['name'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  album['artist'] ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.album, color: Colors.white24, size: 20),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: [neonPink.withOpacity(0.5), Colors.purple.withOpacity(0.5)],
        ),
      ),
      child: const Icon(Icons.music_note, color: Colors.white54, size: 22),
    );
  }

  Widget _artistPlaceholder() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [neonPink.withOpacity(0.7), Colors.deepPurple.withOpacity(0.7)],
        ),
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 28),
    );
  }
}