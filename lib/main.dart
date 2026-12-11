import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'ask_ai_screen.dart';
import 'post.dart';

const _teal = Color(0xFF0F5C5C);

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: _MouseDragScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _teal),
        appBarTheme: const AppBarTheme(
          backgroundColor: _teal,
          foregroundColor: Colors.white,
        ),
        scrollbarTheme: const ScrollbarThemeData(
          thumbVisibility: WidgetStatePropertyAll(true),
        ),
      ),
      home: const PostListScreen(),
    ));

// Lets the mouse drag the list (and pull-to-refresh) in Chrome.
class _MouseDragScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices =>
      {...super.dragDevices, PointerDeviceKind.mouse};
}

class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});
  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  final _api = ApiService();
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _api.fetchPosts();   // start the request ONCE
  }

  Future<void> _refresh() async {
    setState(() => _postsFuture = _api.fetchPosts());
    await _postsFuture;
  }

  Future<void> _sendPost() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final created = await _api.createPost(
        const Post(userId: 1, title: 'Hello', body: 'Sent from Post Reader'),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Created post #${created.id}')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Reader'),
        actions: [
          IconButton(
            tooltip: 'Ask AI',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AskAiScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _sendPost,
        child: const Icon(Icons.send),
      ),
      body: FutureBuilder<List<Post>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          // 1. Waiting
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 2. Error
          if (snapshot.hasError) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _refresh, child: const Text('Retry')),
              ]),
            );
          }
          // 3. Data
          final posts = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: posts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) => ListTile(
                leading: CircleAvatar(child: Text('${posts[i].id}')),
                title: Text(posts[i].title,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(posts[i].body,
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ),
          );
        },
      ),
    );
  }
}
