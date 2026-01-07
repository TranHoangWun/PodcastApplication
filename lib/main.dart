// import 'package:flutter/material.dart';
// import 'services/auth_service.dart';
// import 'screens/auth/login_screen.dart';
// import 'screens/podcast/home_podcast_screen.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const SummerPodcastApp());
// }
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/local_user.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
// import 'screens/podcast/home_podcast_screen.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(LocalUserAdapter());
  // Mở box lưu user đăng ký
  await Hive.openBox<LocalUser>('usersBox');
  // Mở box lưu bình luận 
  await Hive.openBox('localCommentsBox');

  runApp(const SummerPodcastApp());
}

class SummerPodcastApp extends StatelessWidget {
  const SummerPodcastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SummerPodcast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        useMaterial3: true,
      ),
      home: const RootScreen(),
    );
  }
}

/// Quyết định mở Login hay Home dựa vào trạng thái đăng nhập
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});
  @override
  State<RootScreen> createState() => _RootScreenState();
}


class _RootScreenState extends State<RootScreen> {
  bool _loading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    if (!mounted) return;
    setState(() {
      _loggedIn = isLoggedIn;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _loggedIn
    // ? HomePodcastScreen()
    ? const MainScreen()
    : const LoginScreen();

  }
}
