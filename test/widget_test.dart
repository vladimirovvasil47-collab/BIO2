import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => PodcastProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bio Podcast',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
      ),
      home: const PodcastPlayerScreen(),
    );
  }
}

class PodcastProvider extends ChangeNotifier {
  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  void togglePlay() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }
}

class PodcastPlayerScreen extends StatefulWidget {
  const PodcastPlayerScreen({super.key});

  @override
  State<PodcastPlayerScreen> createState() => _PodcastPlayerScreenState();
}

class _PodcastPlayerScreenState extends State<PodcastPlayerScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
    )..initialize().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // КОРЕКЦИЯ: Тази функция затваря скобите правилно и ползва Share класа
  void _handleShare() {
    Share.share('Слушай моя подкаст тук!');
  }

  @override // ТОВА Е РЕД 72 - Вече няма да има грешка тук!
  Widget build(BuildContext context) {
    final provider = Provider.of<PodcastProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bio Podcast"),
        backgroundColor: Colors.amber,
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (_controller.value.isInitialized)
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
          else
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: Center(child: CircularProgressIndicator()),
            ),

          const SizedBox(height: 30),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              "Сега слушате: Епизод 1",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          const Spacer(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.share, size: 30),
                onPressed: _handleShare,
              ),
              FloatingActionButton.large(
                backgroundColor: Colors.amber,
                onPressed: () {
                  if (_controller.value.isInitialized) {
                    provider.togglePlay();
                    provider.isPlaying
                        ? _controller.play()
                        : _controller.pause();
                  }
                },
                child: Icon(
                  provider.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite_border, size: 30),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}