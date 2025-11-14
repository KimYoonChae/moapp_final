import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart'; // kIsWeb 위해 필요

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // 웹일 때만 clientId 설정
    clientId: kIsWeb
        ? '1076730541185-khulaq182ij6dop9mle8la5gtl98m0q4.apps.googleusercontent.com'
        : null,
  );

  Future<User?> signInWithGoogle() async {
    try {
      // 1. 구글 계정 선택
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      // ... 여기서 Firestore 저장 로직 그대로
      return user;
    } catch (e) {
      print('Google 로그인 에러: $e');
      return null;
    }
  }

  /// 익명으로 로그인합니다.
  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      print('익명 로그인 에러: $e');
      return null;
    }
  }
}
