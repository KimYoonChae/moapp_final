import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart'; // ShrineApp을 가져옵니다.
import 'firebase_options.dart'; // flutterfire configure 시 자동 생성

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ShrineApp()); // MyApp 대신 ShrineApp을 실행합니다.
}

// 아래 MyApp 클래스는 ShrineApp으로 대체되었으므로 더 이상 필요하지 않습니다.
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Google Login Demo',
//       home: const HomePage(),
//     );
//   }
// }
