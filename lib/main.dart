import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  if(kIsWeb) {
    await Firebase.initializeApp(options: FirebaseOptions(
        apiKey: "AIzaSyBPmw4PbyA9zU3Hxc0bCMmNq8hMxgESA-E",
        authDomain: "bioo-c33a7.firebaseapp.com",
        projectId: "bioo-c33a7",
        storageBucket: "bioo-c33a7.firebasestorage.app",
        messagingSenderId: "164403458084",
        appId: "1:164403458084:web:c55d0418d3fa6b4f2468b1",
        measurementId: "G-DDCSK3ET13"
    ));
  }else{
    await Firebase.initializeApp();
  }
  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: const BioApp(),
    ),
  );
}

// 1. Управление на Потребителя и Плановете
class UserProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isPremium = false;
  bool _isGuest = false;
  String _themeMode = 'light'; // light, dark, premium1, premium2...

  bool get isLoggedIn => _isLoggedIn;
  bool get isPremium => _isPremium;
  bool get isGuest => _isGuest;
  String get themeMode => _themeMode;

  void login() { _isLoggedIn = true; _isGuest = false; notifyListeners(); }
  void loginAsGuest() { _isLoggedIn = false; _isGuest = true; notifyListeners(); }
  void logout() { _isLoggedIn = false; _isGuest = false; notifyListeners(); }

  void setPremium(bool status) { _isPremium = status; notifyListeners(); }

  void changeTheme(String newTheme) {
    if (_isPremium || newTheme == 'light' || newTheme == 'dark') {
      _themeMode = newTheme;
      notifyListeners();
    }
  }
}

class BioApp extends StatelessWidget {
  const BioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BIO',
      theme: _getTheme(user.themeMode),
      home: user.isLoggedIn || user.isGuest ? const HomeScreen() : const LoginScreen(),
    );
  }

  ThemeData _getTheme(String mode) {
    if (mode == 'dark') return ThemeData.dark();
    if (mode == 'premium_gold') return ThemeData(primarySwatch: Colors.orange, scaffoldBackgroundColor: Colors.amber[50]);
    return ThemeData.light();
  }
}

// 2. Екран за Вход (Login / Forgotten Password)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("BIO", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.amber)),
            const SizedBox(height: 40),
            TextField(decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder()), obscureText: true),
            TextButton(onPressed: () { /* Тук се слага логика за Forgot Password */ }, child: const Text("Forgot Password?")),
            ElevatedButton(onPressed: () => user.login(), child: const Text("Login")),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => user.loginAsGuest(), child: const Text("Continue as Guest")),
          ],
        ),
      ),
    );
  }
}

// 3. Начален екран (Home с Търсачка и Снимка на Профила)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("BIO PODCAST"),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.headphones), // Твоят Headphone логo
            onPressed: () => _showAccountSettings(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Featured Podcasts", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => ListTile(
                leading: const Icon(Icons.play_circle),
                title: Text("Podcast Episode ${index + 1}"),
                subtitle: const Text("BIO Exclusive"),
                trailing: const Icon(Icons.more_vert),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAccountSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => const AccountSheet(),
    );
  }
}

class AccountSheet extends StatelessWidget {
  const AccountSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context);
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Account: ${user.isGuest ? 'Guest' : 'Member'}",
              style: const TextStyle(fontSize: 20)),
          if (!user.isPremium)
            ElevatedButton(onPressed: () => user.setPremium(true),
                child: const Text("Buy Premium")),
          ListTile(
            title: const Text("Dark Mode"),
            trailing: Switch(value: user.themeMode == 'dark', onChanged: (v) {
              user.changeTheme(v ? 'dark' : 'light');
            }),
          ),
          ElevatedButton(
              onPressed: () => user.logout(), child: const Text("Logout")),
        ],
      ),
    );
  }
}