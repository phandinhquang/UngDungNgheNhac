import 'dart:convert';
import 'package:http/http.dart' as http;

class SpotifyService {
  static const String _clientId = '93b92882a60a41b99a430a498a351fdb';
  static const String _clientSecret = 'c17191a0fbe34f3abc4518fefe212fbf';

  String? _accessToken;
  DateTime? _tokenExpiry;

  Future<String?> _getAccessToken() async {
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken;
    }

    final credentials = base64Encode(utf8.encode('$_clientId:$_clientSecret'));

    final response = await http.post(
      Uri.parse('https://accounts.spotify.com/api/token'),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _accessToken = data['access_token'];
      _tokenExpiry = DateTime.now()
          .add(Duration(seconds: data['expires_in']));
      return _accessToken;
    }
    return null;
  }

  // ─── TÌM KIẾM NHẠC VPOP ──────────────────────────────────
  Future<List<Map<String, dynamic>>> getVpopTracks() async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=vpop&type=track&limit=10&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['tracks']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['album']?['images']?.isNotEmpty == true
            ? item['album']['images'][0]['url']
            : null,
        'preview_url': item['preview_url'],
        'type': 'track',
      }).toList();
    }
    return [];
  }

  // ─── LẤY ALBUM CỦA NGHỆ SĨ ──────────────────────────────
  Future<List<Map<String, dynamic>>> getArtistAlbums(String artistId) async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/artists/$artistId/albums?limit=10&market=VN&include_groups=album,single',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'release_date': item['release_date'] ?? '',
        'total_tracks': item['total_tracks'] ?? 0,
        'type': 'album',
      }).toList();
    }
    return [];
  }

// ─── LẤY TRACKS CỦA ALBUM ────────────────────────────────
  Future<List<Map<String, dynamic>>> getAlbumTracks(String albumId) async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/albums/$albumId/tracks?limit=20&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'duration_ms': item['duration_ms'] ?? 0,
        'preview_url': item['preview_url'],
        'track_number': item['track_number'] ?? 0,
        'type': 'track',
      }).toList();
    }
    return [];
  }

// ─── LẤY CHI TIẾT ALBUM (có ảnh) ─────────────────────────
  Future<Map<String, dynamic>?> getAlbumDetail(String albumId) async {
    final token = await _getAccessToken();
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('https://api.spotify.com/v1/albums/$albumId?market=VN'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'id': data['id'],
        'name': data['name'],
        'artist': data['artists']?[0]['name'] ?? '',
        'image': data['images']?.isNotEmpty == true
            ? data['images'][0]['url']
            : null,
        'release_date': data['release_date'] ?? '',
        'total_tracks': data['total_tracks'] ?? 0,
        'tracks': (data['tracks']['items'] as List).map((item) => {
          'id': item['id'],
          'name': item['name'],
          'artist': item['artists']?[0]['name'] ?? '',
          'duration_ms': item['duration_ms'] ?? 0,
          'preview_url': item['preview_url'],
          'track_number': item['track_number'] ?? 0,
        }).toList(),
      };
    }
    return null;
  }

// ─── LẤY ALBUM MỚI NHẤT (search) ─────────────────────────
  Future<List<Map<String, dynamic>>> getLatestAlbums() async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=year:2024+tag:new&type=album&limit=10&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['albums']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'release_date': item['release_date'] ?? '',
        'type': 'album',
      }).toList();
    }
    return [];
  }
  Future<List<Map<String, dynamic>>> searchByGenreAlbums(String query) async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=${Uri.encodeComponent(query)}&type=album&limit=10&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['albums']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'release_date': item['release_date'] ?? '',
        'type': 'album',
      }).toList();
    }
    return [];
  }

  // ─── TÌM KIẾM ALBUM ──────────────────────────────────────
  Future<List<Map<String, dynamic>>> getVpopAlbums() async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=vpop&type=album&limit=10&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['albums']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'type': 'album',
      }).toList();
    }
    return [];
  }

  // ─── TÌM KIẾM NGHỆ SĨ ────────────────────────────────────
  Future<List<Map<String, dynamic>>> getVpopArtists() async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=vpop&type=artist&limit=10&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['artists']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'type': 'artist',
      }).toList();
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> searchByGenre(String query) async {
    final token = await _getAccessToken();
    if (token == null) return [];

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=${Uri.encodeComponent(query)}&type=track&limit=20&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final items = data['tracks']['items'] as List;
      return items.map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['album']?['images']?.isNotEmpty == true
            ? item['album']['images'][0]['url']
            : null,
        'preview_url': item['preview_url'],
        'type': 'track',
      }).toList();
    }
    return [];
  }


  // ─── TÌM KIẾM CHUNG ──────────────────────────────────────
  Future<Map<String, List<Map<String, dynamic>>>> search(String query) async {
    final token = await _getAccessToken();
    if (token == null) return {};

    final response = await http.get(
      Uri.parse(
        'https://api.spotify.com/v1/search?q=${Uri.encodeComponent(query)}&type=track,artist,album&limit=5&market=VN',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final tracks = (data['tracks']['items'] as List).map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['album']?['images']?.isNotEmpty == true
            ? item['album']['images'][0]['url']
            : null,
        'preview_url': item['preview_url'],
        'type': 'track',
      }).toList();

      final artists = (data['artists']['items'] as List).map((item) => {
        'id': item['id'],
        'name': item['name'],
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'type': 'artist',
      }).toList();

      final albums = (data['albums']['items'] as List).map((item) => {
        'id': item['id'],
        'name': item['name'],
        'artist': item['artists']?[0]['name'] ?? '',
        'image': item['images']?.isNotEmpty == true
            ? item['images'][0]['url']
            : null,
        'type': 'album',
      }).toList();

      return {'tracks': tracks, 'artists': artists, 'albums': albums};
    }
    return {};
  }
}