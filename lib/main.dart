import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/chat_provider.dart';
import 'screens/home_screen.dart';
import 'models/message_model.dart';
import 'models/contact_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(MessageModelAdapter());
  Hive.registerAdapter(ContactModelAdapter());

  runApp(const NgoChatApp());
}

class NgoChatApp extends StatelessWidget {
  const NgoChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, themeNotifier, _) {
          return MaterialApp(
            title: 'NgoChat',
            debugShowCheckedModeBanner: false,
            theme: NgoTheme.lightTheme,
            darkTheme: NgoTheme.darkTheme,
            themeMode: themeNotifier.mode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}

class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  void toggleTheme() {
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
