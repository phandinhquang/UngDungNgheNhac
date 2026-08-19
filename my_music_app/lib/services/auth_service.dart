import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đăng nhập Google
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) return null;
      final GoogleSignInAuthentication googleAuth =
      await googleAccount.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final UserCredential userCredential =
      await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      print('Lỗi Google Sign-In: $e');
      return null;
    }
  }

  // ─── ĐĂNG KÝ EMAIL ───────────────────────────────────────
  Future<Map<String, dynamic>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Cập nhật tên hiển thị
      await userCredential.user?.updateDisplayName(displayName);
      await userCredential.user?.reload();
      return {'success': true, 'user': userCredential.user};
    } on FirebaseAuthException catch (e) {
      String message = 'Đăng ký thất bại';
      if (e.code == 'email-already-in-use') {
        message = 'Email này đã được sử dụng!';
      } else if (e.code == 'weak-password') {
        message = 'Mật khẩu phải có ít nhất 6 ký tự!';
      } else if (e.code == 'invalid-email') {
        message = 'Email không hợp lệ!';
      }
      return {'success': false, 'message': message};
    }
  }

  // ─── ĐĂNG NHẬP EMAIL ─────────────────────────────────────
  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return {'success': true, 'user': userCredential.user};
    } on FirebaseAuthException catch (e) {
      String message = 'Đăng nhập thất bại';
      if (e.code == 'user-not-found') {
        message = 'Tài khoản không tồn tại!';
      } else if (e.code == 'wrong-password') {
        message = 'Sai mật khẩu!';
      } else if (e.code == 'invalid-email') {
        message = 'Email không hợp lệ!';
      } else if (e.code == 'invalid-credential') {
        message = 'Email hoặc mật khẩu không đúng!';
      }
      return {'success': false, 'message': message};
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}