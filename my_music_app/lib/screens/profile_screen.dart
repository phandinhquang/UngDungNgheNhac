import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  bool _isUploadingAvatar = false;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const Color neonPink = Color(0xFFFF2D78);
  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color bgCard = Color(0xFF161616);
  static const Color bgCard2 = Color(0xFF1E1E1E);

  User? get _user => _authService.currentUser;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ─── CHỌN ẢNH AVATAR ─────────────────────────────────────
  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            const Text('Cập nhật ảnh đại diện',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _avatarOption(
              icon: Icons.photo_library_outlined,
              label: 'Chọn từ thư viện',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            _avatarOption(
              icon: Icons.camera_alt_outlined,
              label: 'Chụp ảnh',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_user?.photoURL != null) ...[
              const SizedBox(height: 12),
              _avatarOption(
                icon: Icons.delete_outline,
                label: 'Xoá ảnh đại diện',
                color: Colors.redAccent,
                onTap: () {
                  Navigator.pop(context);
                  _removeAvatar();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _avatarOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgCard2,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 512,
    );
    if (file == null) return;
    await _uploadAvatar(File(file.path));
  }

  Future<void> _uploadAvatar(File file) async {
    setState(() => _isUploadingAvatar = true);
    try {
      final ref = _storage
          .ref()
          .child('avatars')
          .child('${_user!.uid}.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      await _user!.updatePhotoURL(url);
      await _user!.reload();
      if (mounted) setState(() {});
      _showSnack('Cập nhật ảnh đại diện thành công!');
    } catch (e) {
      _showSnack('Lỗi khi tải ảnh lên!');
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    try {
      await _user!.updatePhotoURL(null);
      await _user!.reload();
      if (mounted) setState(() {});
      _showSnack('Đã xoá ảnh đại diện');
    } catch (_) {
      _showSnack('Có lỗi xảy ra!');
    }
  }

  // ─── ĐĂNG XUẤT ───────────────────────────────────────────
  Future<void> _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: bgCard,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Đăng xuất',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('Bạn có chắc muốn đăng xuất không?',
            style: TextStyle(color: Colors.white.withOpacity(0.6))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Huỷ',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.4))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đăng xuất',
                style: TextStyle(
                    color: neonPink, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await _authService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
        );
      }
    }
  }

  // ─── BOTTOM SHEET CHỈNH SỬA ──────────────────────────────
  void _showEditProfile() {
    final nameCtrl =
    TextEditingController(text: _user?.displayName ?? '');
    String? selectedGender;
    DateTime? selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Chỉnh sửa thông tin',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),

                _label('Tên hiển thị'),
                const SizedBox(height: 8),
                _inputField(
                    controller: nameCtrl,
                    hint: 'Tên của bạn',
                    icon: Icons.person_outline),
                const SizedBox(height: 18),

                _label('Giới tính'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: bgCard2,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.07)),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedGender,
                    dropdownColor: bgCard2,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      prefixIcon: const Icon(Icons.wc_outlined,
                          color: Colors.white38, size: 20),
                    ),
                    hint: Text('Chọn giới tính',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.3))),
                    style: const TextStyle(color: Colors.white),
                    items: const [
                      DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                      DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                      DropdownMenuItem(
                          value: 'Khác', child: Text('Khác')),
                    ],
                    onChanged: (v) =>
                        setSheet(() => selectedGender = v),
                  ),
                ),
                const SizedBox(height: 18),

                _label('Ngày sinh'),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime(2000),
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                      builder: (c, child) => Theme(
                        data: Theme.of(c).copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: neonPink,
                            surface: Color(0xFF1A1A1A),
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (d != null) setSheet(() => selectedDate = d);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: bgCard2,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.07)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: Colors.white38, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        selectedDate != null
                            ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                            : 'Chọn ngày sinh',
                        style: TextStyle(
                          color: selectedDate != null
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                          fontSize: 15,
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: neonPink,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      elevation: 6,
                      shadowColor: neonPink.withOpacity(0.4),
                    ),
                    onPressed: () async {
                      final newName = nameCtrl.text.trim();
                      if (newName.isNotEmpty &&
                          newName != _user?.displayName) {
                        await _user?.updateDisplayName(newName);
                        await _user?.reload();
                      }
                      if (mounted) {
                        Navigator.pop(ctx);
                        setState(() {});
                        _showSnack('Đã lưu thông tin!');
                      }
                    },
                    child: const Text('Lưu thay đổi',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── BUILD ────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              backgroundColor: bgDark,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.more_horiz, color: Colors.white),
                  onPressed: () {},
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF3D0020),
                            Color(0xFF1A0010),
                            bgDark,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: -30, right: -40,
                      child: Container(
                        width: 200, height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: neonPink.withOpacity(0.07),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 0, right: 0,
                      child: Column(
                        children: [
                          _buildAvatar(),
                          const SizedBox(height: 12),
                          Text(
                            _user?.displayName ?? 'Người dùng',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _user?.email ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildStatsRow(),
                    const SizedBox(height: 20),
                    _buildActionButtons(),
                    const SizedBox(height: 32),
                    _buildPlaylistSection(),
                    const SizedBox(height: 32),

                    // Đăng xuất
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: Colors.redAccent.withOpacity(0.3)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          backgroundColor:
                          Colors.redAccent.withOpacity(0.07),
                        ),
                        icon: const Icon(Icons.logout,
                            color: Colors.redAccent, size: 18),
                        label: const Text('Đăng xuất',
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                        onPressed: _handleSignOut,
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── AVATAR ──────────────────────────────────────────────
  Widget _buildAvatar() {
    return GestureDetector(
      onTap: _showAvatarOptions,
      child: Stack(
        children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: neonPink, width: 2.5),
              boxShadow: [
                BoxShadow(
                    color: neonPink.withOpacity(0.35),
                    blurRadius: 20,
                    spreadRadius: 2),
              ],
            ),
            child: ClipOval(
              child: _isUploadingAvatar
                  ? Container(
                color: bgCard2,
                child: const Center(
                  child: CircularProgressIndicator(
                      color: neonPink, strokeWidth: 2),
                ),
              )
                  : (_user?.photoURL != null
                  ? Image.network(_user!.photoURL!, fit: BoxFit.cover)
                  : Container(
                color: const Color(0xFF2A0015),
                child: const Icon(Icons.person,
                    size: 46, color: Colors.white54),
              )),
            ),
          ),
          Positioned(
            bottom: 0, right: 0,
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: neonPink,
                shape: BoxShape.circle,
                border: Border.all(color: bgDark, width: 2),
              ),
              child: const Icon(Icons.camera_alt,
                  color: Colors.white, size: 14),
            ),
          ),
        ],
      ),
    );
  }

  // ─── STATS ───────────────────────────────────────────────
  Widget _buildStatsRow() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('playlists')
          .where('userId', isEqualTo: _user?.uid)
          .snapshots(),
      builder: (_, snap) {
        final count = snap.data?.docs.length ?? 0;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              _statItem(count.toString(), 'Playlist'),
              _statDivider(),
              _statItem('0', 'Follower'),
              _statDivider(),
              _statItem('0', 'Following'),
            ],
          ),
        );
      },
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _statDivider() => Container(
      width: 1, height: 32, color: Colors.white.withOpacity(0.08));

  // ─── ACTION BUTTONS ───────────────────────────────────────
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _actionBtn(
            label: 'Chỉnh sửa',
            icon: Icons.edit_outlined,
            onTap: _showEditProfile,
            filled: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionBtn(
            label: 'Chia sẻ',
            icon: Icons.ios_share_outlined,
            onTap: () {},
            filled: false,
          ),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool filled,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: filled ? neonPink : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: filled
              ? null
              : Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: filled
              ? [
            BoxShadow(
                color: neonPink.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ─── PLAYLIST SECTION ────────────────────────────────────
  Widget _buildPlaylistSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Playlist của tôi',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            GestureDetector(
              onTap: () {
                // TODO: navigate tới tạo playlist
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: neonPink.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('+ Tạo mới',
                    style: TextStyle(
                        color: neonPink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('playlists')
              .where('userId', isEqualTo: _user?.uid)
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (_, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(
                      color: neonPink, strokeWidth: 2),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) return _emptyPlaylist();

            return Column(
              children: docs
                  .map((doc) => _playlistTile(
                  doc.data() as Map<String, dynamic>))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _emptyPlaylist() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: neonPink.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.queue_music_rounded,
                  color: neonPink.withOpacity(0.5), size: 30),
            ),
            const SizedBox(height: 14),
            Text('Chưa có playlist nào',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text('Tạo playlist đầu tiên của bạn!',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.25),
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _playlistTile(Map<String, dynamic> data) {
    final name = data['name'] ?? 'Playlist';
    final songCount = data['songCount'] ?? 0;
    final imageUrl = data['imageUrl'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imageUrl != null
                ? Image.network(imageUrl,
                width: 54, height: 54, fit: BoxFit.cover)
                : Container(
              width: 54, height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    neonPink.withOpacity(0.7),
                    Colors.deepPurple.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.music_note,
                  color: Colors.white54, size: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('$songCount bài hát',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12)),
              ],
            ),
          ),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: neonPink.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow_rounded,
                color: neonPink, size: 20),
          ),
        ],
      ),
    );
  }

  // ─── HELPERS ─────────────────────────────────────────────
  Widget _label(String text) => Text(text,
      style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 13,
          fontWeight: FontWeight.w500));

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgCard2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: bgCard,
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      behavior: SnackBarBehavior.floating,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}