import 'package:firebase_auth/firebase_auth.dart';

/// Bọc FirebaseAuth: đăng ký, đăng nhập, đăng xuất bằng email/mật khẩu
class AuthService {
  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authState => _auth.authStateChanges();

  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Dịch mã lỗi Firebase sang tiếng Việt cho dễ hiểu
  static String messageFromError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Email không hợp lệ';
        case 'user-not-found':
          return 'Tài khoản không tồn tại';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email hoặc mật khẩu không đúng';
        case 'email-already-in-use':
          return 'Email đã được đăng ký';
        case 'weak-password':
          return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
        case 'operation-not-allowed':
          return 'Chưa bật đăng nhập Email/Password trong Firebase Console';
        default:
          return e.message ?? 'Lỗi xác thực';
      }
    }
    return e.toString();
  }
}
