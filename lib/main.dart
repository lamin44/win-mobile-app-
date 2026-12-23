import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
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
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFDCECF8),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF040914),
      ),
      home: WinMobileStorePage(isNight: isNight),
    );
  }
}

class BloggerPost {
  final String title;
  final String summary;
  final String url;
  final List<String> images;

  const BloggerPost({
    required this.title,
    required this.summary,
    required this.url,
    required this.images,
  });
}

class WinMobileStorePage extends StatefulWidget {
  final bool isNight;
  const WinMobileStorePage({super.key, required this.isNight});

  static const feedUrl = 'https://winmobile00.blogspot.com/feeds/posts/default?alt=json';

  @override
  State<WinMobileStorePage> createState() => _WinMobileStorePageState();
}

class _WinMobileStorePageState extends State<WinMobileStorePage> {
  bool _loading = false;
  String _statusText = 'Offline Ready';
  List<BloggerPost> _posts = _fallbackPosts;

  static const List<BloggerPost> _fallbackPosts = [
    BloggerPost(
      title: 'Win mobile · Secondhand Stock',
      summary: 'Software + Hardware (တစ်ပတ်) အာမခံ · 09-692583793',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
    ),
    BloggerPost(
      title: 'Samsung & iPhone Counter Units',
      summary: 'ရှေ့/နောက် စစ်ဆေးပြီး · Viber / Telegram ဆက်သွယ်နိုင်',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadBloggerFeed();
  }

  Future<void> _loadBloggerFeed() async {
    setState(() {
      _loading = true;
      _statusText = 'Syncing Blogger...';
    });

    try {
      final res = await http
          .get(Uri.parse(WinMobileStorePage.feedUrl))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final feed = decoded['feed'] as Map<String, dynamic>?;
        final entries = (feed?['entry'] as List?) ?? const [];

        final parsed = <BloggerPost>[];
        for (final raw in entries) {
          if (raw is! Map) continue;
          final title = ((raw['title'] as Map?)?['\$t'] ?? 'Win mobile Post').toString().trim();
          final contentHtml = (((raw['content'] as Map?)?['\$t']) ??
                  ((raw['summary'] as Map?)?['\$t']) ??
                  '')
              .toString();

          final imgMatches = RegExp(
            r'''<img[^>]+src=["']([^"']+)["']''',
            caseSensitive: false,
          ).allMatches(contentHtml);
          final imgs = imgMatches
              .map((m) => (m.group(1) ?? '').replaceAll('&amp;', '&'))
              .where((u) => u.startsWith('http'))
              .toSet()
              .toList();

          String altUrl = 'https://winmobile00.blogspot.com/?m=1';
          final links = (raw['link'] as List?) ?? const [];
          for (final l in links) {
            if (l is Map && l['rel'] == 'alternate' && l['href'] != null) {
              altUrl = l['href'].toString();
              break;
            }
          }

          final cleanText = contentHtml
              .replaceAll(RegExp(r'<[^>]*>'), ' ')
              .replaceAll('&nbsp;', ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();

          parsed.add(
            BloggerPost(
              title: title.isEmpty ? 'Win mobile Post' : title,
              summary: cleanText.isEmpty
                  ? 'Software + Hardware (တစ်ပတ်) အာမခံ'
                  : (cleanText.length > 110 ? '${cleanText.substring(0, 110)}...' : cleanText),
              url: altUrl,
              images: imgs,
            ),
          );
        }

        if (mounted && parsed.isNotEmpty) {
          setState(() {
            _posts = parsed;
            _statusText = 'Blogger Live (${parsed.length})';
          });
        } else if (mounted) {
          setState(() => _statusText = 'Offline Fallback');
        }
      } else if (mounted) {
        setState(() => _statusText = 'HTTP ${res.statusCode} · Offline');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _statusText = 'Offline Mode');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const [Color(0xFF061122), Color(0xFF091B36), Color(0xFF040812)]
                : const [Color(0xFFEAF4FC), Color(0xFFCDE3F5), Color(0xFFB3D3EE)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadBloggerFeed,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                // 1. ဆိုင်းဘုတ် (WIN Mobile Signboard)
                _BeveledCounterBox(
                  radius: 26,
                  rimTop: const Color(0xFF60A5FA),
                  rimBottom: const Color(0xFF0A1736),
                  glowColor: isNight ? const Color(0x772563EB) : const Color(0x280F172A),
                  lipHeight: 12,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1E40AF), Color(0xFF0F1E42), Color(0xFF091126)],
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFEF08A), Color(0xFFFACC15), Color(0xFFEAB308)],
                        ),
                        border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.4),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: const [
                              Text(
                                'WIN',
                                style: TextStyle(
                                  color: Color(0xFF090D16),
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Mobile',
                                style: TextStyle(
                                  color: Color(0xFF7E22CE),
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'အာမခံ second ဖုန်းရောင်းဝယ်ရေး',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF1E1B4B),
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B2F63),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white54),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => _openUrl('tel:09692583793'),
                                  child: const Text(
                                    '09-692583793',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => _openUrl('viber://chat?number=%2B959692583793'),
                                  child: const Icon(Icons.phone_in_talk, color: Color(0xFFF472B6), size: 15),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => _openUrl('https://t.me/mickyway00'),
                                  child: const Icon(Icons.send, color: Color(0xFF38BDF8), size: 15),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // 2. အပြာရောင် 3D ဖုန်းမှန်ကောင်တာ (Fixed Blue SAMSUNG / Win Mobile)
                Column(
                  children: [
                    _BeveledCounterBox(
                      radius: 16,
                      rimTop: const Color(0xFFBAE6FD),
                      rimBottom: const Color(0xFF0C4A6E),
                      glowColor: isNight ? const Color(0x6638BDF8) : const Color(0x280284C7),
                      lipHeight: 8,
                      child: SizedBox(
                        height: 112,
                        child: CustomPaint(
                          painter: _BlueGlassShelfPainter(isNight: isNight),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 8,
                                right: 10,
                                child: InkWell(
                                  onTap: _loading ? null : _loadBloggerFeed,
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.92),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFF0284C7), width: 1.5),
                                    ),
                                    child: _loading
                                        ? const Padding(
                                            padding: EdgeInsets.all(7),
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Icon(Icons.refresh, size: 17, color: Color(0xFF0F172A)),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 14,
                                left: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF09172E).withOpacity(0.75),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'GLASS COUNTER · $_statusText',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _BeveledCounterBox(
                      radius: 18,
                      rimTop: const Color(0xFF93C5FD),
                      rimBottom: const Color(0xFF071538),
                      glowColor: isNight ? const Color(0x881D4ED8) : const Color(0x331D4ED8),
                      lipHeight: 14,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF2563EB),
                              Color(0xFF1D4ED8),
                              Color(0xFF0A1D4E),
                              Color(0xFF06112E),
                            ],
                          ),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: 228,
                              height: 74,
                              child: CustomPaint(
                                painter: _BlueOvalPainter(),
                                child: const Center(
                                  child: Text(
                                    'SAMSUNG',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFF07163B).withOpacity(0.75),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.55), width: 1.2),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: const Icon(Icons.check, size: 18, color: Color(0xFF0F296B)),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Win Mobile',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 3. Blogger Posts List (winmobile00.blogspot.com style)
                ..._posts.map((post) {
                  final firstImg = post.images.isNotEmpty ? post.images.first : null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: InkWell(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => PostFlipSheet(post: post),
                      ),
                      child: _BeveledCounterBox(
                        radius: 18,
                        rimTop: const Color(0xFF60A5FA),
                        rimBottom: const Color(0xFF081736),
                        glowColor: isNight ? const Color(0x440284C7) : const Color(0x200F172A),
                        lipHeight: 7,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF12305A), Color(0xFF081529)],
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 82,
                                  height: 82,
                                  child: firstImg != null
                                      ? Image.network(
                                          firstImg,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _PostPlaceholder(),
                                        )
                                      : _PostPlaceholder(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      post.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      post.summary,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        height: 1.25,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.cyanAccent),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                // 4. လိပ်စာ / ဆက်သွယ်ရန် Card
                _BeveledCounterBox(
                  radius: 22,
                  rimTop: const Color(0xFF38BDF8),
                  rimBottom: const Color(0xFF071324),
                  glowColor: isNight ? const Color(0x550284C7) : const Color(0x280F172A),
                  lipHeight: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF102A49), Color(0xFF081629), Color(0xFF040B14)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              const Text(
                                'Win mobile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  _BrandChip(label: 'SAMSUNG', color: Color(0xFF1D4ED8)),
                                  SizedBox(width: 6),
                                  _BrandChip(label: 'iOS', color: Color(0xFF1E293B)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  _BrandChip(label: 'vivo', color: Color(0xFF0284C7)),
                                  SizedBox(width: 6),
                                  _BrandChip(label: 'MI', color: Color(0xFFEA580C)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1.2, height: 86, color: Colors.cyanAccent.withOpacity(0.28)),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ContactRow(
                                dotColor: const Color(0xFF38BDF8),
                                text: 'Ph (or) viber-\n09692583793',
                                onTap: () => _openUrl('tel:09692583793'),
                              ),
                              const SizedBox(height: 8),
                              _ContactRow(
                                dotColor: const Color(0xFF22D3EE),
                                text: 'Tg-@mickyway00',
                                onTap: () => _openUrl('https://t.me/mickyway00'),
                              ),
                              const SizedBox(height: 8),
                              _ContactRow(
                                dotColor: const Color(0xFF60A5FA),
                                text: 'Wechatid-\nwxid_88x5114sch6622',
                                onTap: () async {
                                  await Clipboard.setData(
                                    const ClipboardData(text: 'wxid_88x5114sch6622'),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('WeChat ID copied')),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PostPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A2472),
      alignment: Alignment.center,
      child: const Icon(Icons.smartphone, color: Colors.cyanAccent, size: 34),
    );
  }
}

class PostFlipSheet extends StatefulWidget {
  final BloggerPost post;
  const PostFlipSheet({super.key, required this.post});

  @override
  State<PostFlipSheet> createState() => _PostFlipSheetState();
}

class _PostFlipSheetState extends State<PostFlipSheet> {
  bool _back = false;

  @override
  Widget build(BuildContext context) {
    final frontUrl = widget.post.images.isNotEmpty ? widget.post.images.first : null;
    final backUrl = widget.post.images.length > 1 ? widget.post.images[1] : frontUrl;
    final activeUrl = _back ? backUrl : frontUrl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.post.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _back = !_back),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _back ? math.pi : 0),
              duration: const Duration(milliseconds: 380),
              builder: (context, angle, _) {
                final isUnder = angle > math.pi / 2;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(angle),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(isUnder ? math.pi : 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: InteractiveViewer(
                          child: activeUrl != null
                              ? Image.network(
                                  activeUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => _PostPlaceholder(),
                                )
                              : _PostPlaceholder(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.post.summary,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Text(_back ? 'Back photo · Tap to flip' : 'Front photo · Tap to flip'),
        ],
      ),
    );
  }
}

class _BeveledCounterBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color rimTop;
  final Color rimBottom;
  final Color glowColor;
  final double lipHeight;

  const _BeveledCounterBox({
    required this.child,
    required this.radius,
    required this.rimTop,
    required this.rimBottom,
    required this.glowColor,
    required this.lipHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: glowColor, blurRadius: 24, offset: Offset(0, lipHeight + 2)),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Stack(
                children: [
                  child,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(color: rimTop.withOpacity(0.9), width: 1.8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: lipHeight,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius * 0.55)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [rimTop.withOpacity(0.75), rimBottom],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueGlassShelfPainter extends CustomPainter {
  final bool isNight;
  _BlueGlassShelfPainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isNight
            ? [const Color(0xFF67B7E8), const Color(0xFF2563EB), const Color(0xFF0F295E)]
            : [const Color(0xFFEAF7FF), const Color(0xFF9ED4F7), const Color(0xFF60A5FA)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final shelf = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withOpacity(0.85), const Color(0xFF0284C7).withOpacity(0.35)],
      ).createShader(Rect.fromLTWH(0, size.height - 22, size.width, 22));
    canvas.drawRect(Rect.fromLTWH(0, size.height - 22, size.width, 22), shelf);
  }

  @override
  bool shouldRepaint(covariant _BlueGlassShelfPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

class _BlueOvalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 6, size.width - 8, size.height - 12);
    canvas.drawOval(
      rect.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x88000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3B82F6), Color(0xFF163A9C), Color(0xFF081747)],
        ).createShader(rect),
    );
    canvas.drawOval(
      rect,
      Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BrandChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BrandChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white30),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final Color dotColor;
  final String text;
  final VoidCallback onTap;

  const _ContactRow({required this.dotColor, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: dotColor.withOpacity(0.75), blurRadius: 5)],
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}
