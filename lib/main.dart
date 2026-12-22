import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WinMobileApp());

class WinMobileApp extends StatelessWidget {
  const WinMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().toUtc().add(const Duration(hours: 6, minutes: 30)).hour;
    final isNight = hour >= 18 || hour < 5;

    return MaterialApp(
      title: 'Win mobile',
      debugShowCheckedModeBanner: false,
      themeMode: isNight ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const CatalogHomePage(),
    );
  }
}

class PhonePost {
  final String title;
  final String imageUrl;
  final String price;
  final String summary;
  final String postUrl;

  PhonePost({
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.summary,
    required this.postUrl,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'imageUrl': imageUrl,
        'price': price,
        'summary': summary,
        'postUrl': postUrl,
      };

  factory PhonePost.fromJson(Map<String, dynamic> j) => PhonePost(
        title: (j['title'] ?? 'Phone').toString(),
        imageUrl: (j['imageUrl'] ?? '').toString(),
        price: (j['price'] ?? 'Contact').toString(),
        summary: (j['summary'] ?? '').toString(),
        postUrl: (j['postUrl'] ?? 'https://winmobile00.blogspot.com/?m=1').toString(),
      );
}

class CatalogHomePage extends StatefulWidget {
  const CatalogHomePage({super.key});

  @override
  State<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends State<CatalogHomePage> {
  static const feedUrl = 'https://winmobile00.blogspot.com/feeds/posts/default?alt=json&max-results=50';
  static const logoUrl =
      'https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEhpL3XP7NmtqjEZHQ0TJsQyiNJJs2y0Ra0zgm1n8IbTadoTjXjPcfV2dq-ohciF2OmrPlYs_GXao83Yo7Pq0fSaawTQB2EagkU_1QOgWYsoc8HakidFMEXAaAoLm2JSOMNGJnEEXhm9TwaVQKLIH1XDR7Q4ZeVmbHu7hdLenPiC7j2qyOMer8XVW0d71AE/s600/1000740264.png';

  late Future<List<PhonePost>> _postsFuture;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    _postsFuture = loadPosts();
  }

  Future<File> _cacheFile() async {
    final dir = Directory('${Directory.systemTemp.path}/win_mobile_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/posts.json');
  }

  Future<List<PhonePost>> _readCache() async {
    try {
      final f = await _cacheFile();
      if (!await f.exists()) return [];
      final list = jsonDecode(await f.readAsString()) as List;
      return list.map((e) => PhonePost.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeCache(List<PhonePost> posts) async {
    try {
      final f = await _cacheFile();
      await f.writeAsString(jsonEncode(posts.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<PhonePost>> loadPosts() async {
    try {
      final res = await http.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('Feed load failed (${res.statusCode})');
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final entries = (data['feed']?['entry'] as List?) ?? [];

      final posts = entries.map((e) {
        final title = (e['title']?['\$t'] ?? 'Phone').toString();
        final content = (e['content']?['\$t'] ?? e['summary']?['\$t'] ?? '').toString();
        final imgMatch = RegExp(r'''<img[^>]+src=["']([^"']+)["']''').firstMatch(content);
        final plain = content
            .replaceAll(RegExp(r'<[^>]*>'), ' ')
            .replaceAll('&nbsp;', ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final priceMatch = RegExp(
          r'(PRICE|ဈေးနှုန်း|စျေးနှုန်း|စျေး|ဈေး)\s*[:\-]?\s*([^\s|]+(?:\s*[^\s|]+)?)',
          caseSensitive: false,
        ).firstMatch(plain);

        String postUrl = 'https://winmobile00.blogspot.com/?m=1';
        for (final l in (e['link'] as List? ?? [])) {
          if (l['rel'] == 'alternate' && l['href'] != null) {
            postUrl = l['href'].toString();
            break;
          }
        }

        return PhonePost(
          title: title,
          imageUrl: imgMatch?.group(1) ?? logoUrl,
          price: priceMatch?.group(2)?.trim() ?? 'Contact',
          summary: plain,
          postUrl: postUrl,
        );
      }).toList();

      await _writeCache(posts);
      if (mounted) setState(() => _statusNote = null);
      return posts;
    } catch (err) {
      final cached = await _readCache();
      if (cached.isNotEmpty) {
        if (mounted) {
          setState(() => _statusNote = 'Offline cache ပြနေသည် (Network မရပါ)');
        }
        return cached;
      }
      rethrow;
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Win mobile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _postsFuture = loadPosts()),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1EC),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user, color: Color(0xFF2E7D32), size: 18),
                SizedBox(width: 6),
                Text(
                  'အာမခံ : Software + Hardware (တစ်ပတ်)',
                  style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (_statusNote != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Text(_statusNote!, style: const TextStyle(fontSize: 12, color: Colors.amber)),
            ),
          Expanded(
            child: FutureBuilder<List<PhonePost>>(
              future: _postsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'Post များ ဆွဲယူ၍မရပါ: ${snapshot.error}\n\nVPN/DNS ဖွင့်ပြီး Refresh နှိပ်ကြည့်ပါ။',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                final posts = snapshot.data ?? [];
                if (posts.isEmpty) {
                  return const Center(child: Text('ဖုန်း post မရှိသေးပါ။'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: posts.length,
                  itemBuilder: (context, i) {
                    final p = posts[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => DetailPage(post: p, onOpen: _openUrl)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Image.network(
                                p.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Image.network(logoUrl, fit: BoxFit.cover),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(p.price, style: const TextStyle(color: Colors.blue)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _openUrl('tel:09692583793'),
                      child: const Text('Ph / Viber'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => _openUrl('https://t.me/mickyway00'),
                      child: const Text('Telegram'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final PhonePost post;
  final Future<void> Function(String) onOpen;

  const DetailPage({super.key, required this.post, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    const wechatId = 'wxid_88x5114sch6622';
    return Scaffold(
      appBar: AppBar(title: Text(post.title)),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(post.imageUrl, height: 280, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Text(post.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Price: ${post.price}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blue)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFFE8F1EC), borderRadius: BorderRadius.circular(999)),
            child: const Text('အာမခံ : Software + Hardware (တစ်ပတ်)', style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 14),
          Text(post.summary, style: const TextStyle(fontStyle: FontStyle.italic, height: 1.55)),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => onOpen('https://t.me/mickyway00'),
            child: const Text('Order via Telegram (@mickyway00)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => onOpen('tel:09692583793'),
            child: const Text('Call / Viber: 09692583793'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: wechatId));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WeChat ID copied: wxid_88x5114sch6622')),
                );
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy WeChat ID (wxid_88x5114sch6622)'),
          ),
        ],
      ),
    );
  }
}
