import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:win_mobile_app/detail_page.dart';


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
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00A8E8),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFEAF1F6),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF090D14),
      ),
      home: CatalogHomePage(isNight: isNight),
    );
  }
}

class PhonePost {
  final String title;
  final List<String> images;
  final String price;
  final String summary;
  final String postUrl;

  PhonePost({
    required this.title,
    required this.images,
    required this.price,
    required this.summary,
    required this.postUrl,
  });

  String get primaryImage => images.isNotEmpty ? images.first : CatalogHomePage.logoUrl;
  String get secondaryImage => images.length > 1 ? images[1] : primaryImage;

  Map<String, dynamic> toJson() => {
        'title': title,
        'images': images,
        'price': price,
        'summary': summary,
        'postUrl': postUrl,
      };

  factory PhonePost.fromJson(Map<String, dynamic> j) {
    final rawImgs =
        (j['images'] as List?)?.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() ?? [];
    if (rawImgs.isEmpty && (j['imageUrl'] ?? '').toString().isNotEmpty) {
      rawImgs.add(j['imageUrl'].toString());
    }
    return PhonePost(
      title: (j['title'] ?? 'Phone').toString(),
      images: rawImgs,
      price: (j['price'] ?? 'Contact').toString(),
      summary: (j['summary'] ?? '').toString(),
      postUrl: (j['postUrl'] ?? 'https://winmobile00.blogspot.com/?m=1').toString(),
    );
  }
}

class CatalogHomePage extends StatefulWidget {
  final bool isNight;
  const CatalogHomePage({super.key, required this.isNight});

  static const feedUrl =
      'https://winmobile00.blogspot.com/feeds/posts/default?alt=json&max-results=50';
  static const logoUrl =
      'https://blogger.googleusercontent.com/img/b/R29vZ2xl/AVvXsEhpL3XP7NmtqjEZHQ0TJsQyiNJJs2y0Ra0zgm1n8IbTadoTjXjPcfV2dq-ohciF2OmrPlYs_GXao83Yo7Pq0fSaawTQB2EagkU_1QOgWYsoc8HakidFMEXAaAoLm2JSOMNGJnEEXhm9TwaVQKLIH1XDR7Q4ZeVmbHu7hdLenPiC7j2qyOMer8XVW0d71AE/s600/1000740264.png';

  @override
  State<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends State<CatalogHomePage> {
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
    return File('${dir.path}/posts_v2.json');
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
      final res =
          await http.get(Uri.parse(CatalogHomePage.feedUrl)).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('Feed load failed (${res.statusCode})');
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final entries = (data['feed']?['entry'] as List?) ?? [];

      final posts = entries.map((e) {
        final title = (e['title']?['\$t'] ?? 'Phone').toString();
        final content = (e['content']?['\$t'] ?? e['summary']?['\$t'] ?? '').toString();
        final imgMatches = RegExp(r'''<img[^>]+src=["']([^"']+)["']''').allMatches(content);
        final images = imgMatches
            .map((m) => (m.group(1) ?? '').replaceAll(r'\u003d', '='))
            .where((u) => u.isNotEmpty)
            .toSet()
            .toList();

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
          images: images.isEmpty ? [CatalogHomePage.logoUrl] : images,
          price: priceMatch?.group(2)?.trim() ?? 'Contact',
          summary: plain,
          postUrl: postUrl,
        );
      }).toList();

      await _writeCache(posts);
      if (mounted) setState(() => _statusNote = null);
      return posts;
    } catch (_) {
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
    final isNight = widget.isNight;
    final glassFill =
        isNight ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.68);
    final glassBorder =
        isNight ? Colors.cyanAccent.withOpacity(0.28) : Colors.white.withOpacity(0.92);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: isNight ? const Color(0xCC0B111C) : const Color(0xCCF4F8FB),
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(CatalogHomePage.logoUrl, width: 30, height: 30, fit: BoxFit.cover),
            ),
            const SizedBox(width: 10),
            const Text('Win mobile', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _postsFuture = loadPosts()),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const [Color(0xFF0A101A), Color(0xFF111B2E), Color(0xFF090D14)]
                : const [Color(0xFFF3F8FC), Color(0xFFE3EEF5), Color(0xFFD6E5F0)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1EC),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: isNight ? const Color(0x3322D3EE) : const Color(0x14000000),
                      blurRadius: 12,
                    ),
                  ],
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
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: posts.length,
                      itemBuilder: (context, i) {
                        final p = posts[i];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: glassFill,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: glassBorder, width: 1.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: isNight
                                        ? const Color(0x2800E5FF)
                                        : const Color(0x180F172A),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailPage(post: p, onOpen: _openUrl, isNight: isNight),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.network(
                                            p.primaryImage,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Image.network(
                                              CatalogHomePage.logoUrl,
                                              fit: BoxFit.cover,
                                              ),
),
