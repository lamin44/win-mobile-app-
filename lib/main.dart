import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WinMobileCounterApp());

class WinMobileCounterApp extends StatelessWidget {
  const WinMobileCounterApp({super.key});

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
        scaffoldBackgroundColor: const Color(0xFF07111F),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF050A14),
      ),
      home: WinMobileStorefront(isNight: isNight),
    );
  }
}

enum PhoneArtStyle {
  iphone16,
  oppoFindX9,
  pixel10Pro,
  xiaomi17Pro,
  iphone13Pro,
  galaxyS24,
}

class BloggerPhoneItem {
  final String title;
  final String summary;
  final String url;
  final List<String> images;
  final String fallbackLabel;
  final PhoneArtStyle artStyle;

  const BloggerPhoneItem({
    required this.title,
    required this.summary,
    required this.url,
    required this.images,
    required this.fallbackLabel,
    required this.artStyle,
  });
}

class WinMobileStorefront extends StatefulWidget {
  final bool isNight;
  const WinMobileStorefront({super.key, required this.isNight});

  static const feedUrl = 'https://winmobile00.blogspot.com/feeds/posts/default?alt=json';

  @override
  State<WinMobileStorefront> createState() => _WinMobileStorefrontState();
}

class _WinMobileStorefrontState extends State<WinMobileStorefront>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snapCtrl;
  Animation<double>? _snapAnim;

  double _scrollPos = 0.0;
  bool _loading = false;
  String _feedStatus = 'Showcase (6)';
  List<BloggerPhoneItem> _items = _fallbackItems;

  static const List<BloggerPhoneItem> _fallbackItems = [
    BloggerPhoneItem(
      title: 'iPhone 16 · Win Mobile',
      summary: 'Software + Hardware (တစ်ပတ်) အာမခံ · 09-692583793',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Iphone 16',
      artStyle: PhoneArtStyle.iphone16,
    ),
    BloggerPhoneItem(
      title: 'Oppo Find X9 · Win Mobile',
      summary: 'ရှေ့/နောက် စစ်ဆေးပြီး · Viber / Telegram ဆက်သွယ်နိုင်',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Oppo find x9',
      artStyle: PhoneArtStyle.oppoFindX9,
    ),
    BloggerPhoneItem(
      title: 'Google Pixel 10 Pro · Win Mobile',
      summary: 'Camera & Display Tested · အာမခံ second ဖုန်း',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Google pixel 10 pro',
      artStyle: PhoneArtStyle.pixel10Pro,
    ),
    BloggerPhoneItem(
      title: 'Xiaomi 17 Pro · Win Mobile',
      summary: 'Original Counter Unit · WeChat / Telegram မေးမြန်းနိုင်',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Xiaomi 17 pro',
      artStyle: PhoneArtStyle.xiaomi17Pro,
    ),
    BloggerPhoneItem(
      title: 'iPhone 13 Pro · Win Mobile',
      summary: 'Software + Hardware (တစ်ပတ်) အာမခံ · 09-692583793',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Iphone 13 pro',
      artStyle: PhoneArtStyle.iphone13Pro,
    ),
    BloggerPhoneItem(
      title: 'Samsung S24 Ultra · Win Mobile',
      summary: 'နောက်တန်း Stock Unit · အာမခံ second ဖုန်း',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'Samsung S24',
      artStyle: PhoneArtStyle.galaxyS24,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _snapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(() {
        if (_snapAnim != null && mounted) {
          setState(() => _scrollPos = _snapAnim!.value);
        }
      });
    _loadBloggerFeed();
  }

  @override
  void dispose() {
    _snapCtrl.dispose();
    super.dispose();
  }

  void _onDragUpdate(double dx) {
    _snapCtrl.stop();
    setState(() => _scrollPos -= dx / 68.0);
  }

  void _onDragEnd(double velocityPxPerSec) {
    final momentumItems = -(velocityPxPerSec / 950.0);
    final target = (_scrollPos + momentumItems).roundToDouble();
    _snapAnim = Tween<double>(begin: _scrollPos, end: target).animate(
      CurvedAnimation(parent: _snapCtrl, curve: Curves.easeOutCubic),
    );
    _snapCtrl.forward(from: 0);
  }

  PhoneArtStyle _guessStyle(String title, int index) {
    final t = title.toLowerCase();
    if (t.contains('samsung') || t.contains('s24') || t.contains('galaxy')) {
      return PhoneArtStyle.galaxyS24;
    }
    if (t.contains('13')) return PhoneArtStyle.iphone13Pro;
    if (t.contains('iphone') || t.contains('16')) return PhoneArtStyle.iphone16;
    if (t.contains('oppo') || t.contains('x9')) return PhoneArtStyle.oppoFindX9;
    if (t.contains('pixel')) return PhoneArtStyle.pixel10Pro;
    if (t.contains('xiaomi') || t.contains('17')) return PhoneArtStyle.xiaomi17Pro;
    return PhoneArtStyle.values[index % PhoneArtStyle.values.length];
  }

  String _normalizeImageUrl(String rawUrl) {
    var u = rawUrl.replaceAll('&amp;', '&').replaceAll('\\/', '/').trim();
    if (u.startsWith('//')) u = 'https:$u';
    if (u.startsWith('http://')) u = 'https://${u.substring(7)}';
    return u;
  }

  List<String> _extractImages(Map raw, String contentHtml) {
    final found = <String>{};

    final attrRegex = RegExp(
      r'''<(?:img|source)[^>]+(?:src|data-src|data-original-src)=["']([^"']+)["']''',
      caseSensitive: false,
    );
    for (final m in attrRegex.allMatches(contentHtml)) {
      final u = _normalizeImageUrl(m.group(1) ?? '');
      if (u.startsWith('https://')) found.add(u);
    }

    final hrefRegex = RegExp(
      r'''href=["'](https?://[^"']*(?:googleusercontent\.com|bp\.blogspot\.com|blogger\.googleusercontent\.com)[^"']*)["']''',
      caseSensitive: false,
    );
    for (final m in hrefRegex.allMatches(contentHtml)) {
      final u = _normalizeImageUrl(m.group(1) ?? '');
      if (u.startsWith('https://')) found.add(u);
    }

    final thumb = raw['media\$thumbnail'];
    if (thumb is Map && thumb['url'] != null) {
      var u = _normalizeImageUrl(thumb['url'].toString());
      if (u.startsWith('https://')) {
        u = u.replaceFirst(RegExp(r'/s\d+(-c)?/'), '/s1200/');
        found.add(u);
      }
    }

    return found.toList();
  }

  Future<void> _loadBloggerFeed() async {
    setState(() => _loading = true);
    try {
      final res = await http
          .get(
            Uri.parse(WinMobileStorefront.feedUrl),
            headers: const {'User-Agent': 'Mozilla/5.0 WinMobileApp'},
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final feed = decoded['feed'] as Map<String, dynamic>?;
        final entries = (feed?['entry'] as List?) ?? const [];

        final parsed = <BloggerPhoneItem>[];
        for (var i = 0; i < entries.length; i++) {
          final raw = entries[i];
          if (raw is! Map) continue;
          final title = ((raw['title'] as Map?)?['\$t'] ?? 'Win Mobile').toString().trim();
          final contentHtml = (((raw['content'] as Map?)?['\$t']) ??
                  ((raw['summary'] as Map?)?['\$t']) ??
                  '')
              .toString();

          final imgs = _extractImages(raw, contentHtml);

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

          final safeTitle = title.isEmpty ? 'Win Mobile' : title;
          parsed.add(
            BloggerPhoneItem(
              title: safeTitle,
              summary: cleanText.isEmpty
                  ? 'Software + Hardware (တစ်ပတ်) အာမခံ'
                  : (cleanText.length > 140 ? '${cleanText.substring(0, 140)}...' : cleanText),
              url: altUrl,
              images: imgs,
              fallbackLabel: safeTitle,
              artStyle: _guessStyle(safeTitle, i),
            ),
          );
        }

        if (mounted && parsed.isNotEmpty) {
          final imgCount = parsed.where((p) => p.images.isNotEmpty).length;
          setState(() {
            _items = parsed;
            _feedStatus = 'Live ${parsed.length} · Img $imgCount';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _feedStatus = 'Showcase (${_items.length})');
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

  void _openDetail(BloggerPhoneItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BloggerPostDetailPage(item: item, isNight: widget.isNight),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF061124), Color(0xFF0B1C36), Color(0xFF040914)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadBloggerFeed,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
              children: [
                // 1. WIN Mobile 3D ဆိုင်းဘုတ် (WIN စာလုံး ပိုကြီး)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF38BDF8), Color(0xFF1D4ED8), Color(0xFF0F172A)],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x992563EB), blurRadius: 20, offset: Offset(0, 6)),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFEF9C3), Color(0xFFFACC15), Color(0xFFEAB308)],
                      ),
                      border: Border.all(color: const Color(0xFF93C5FD), width: 2),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'WIN',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                color: Color(0xFF0F172A),
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                                letterSpacing: 0.4,
                                shadows: [
                                  Shadow(color: Color(0xFF334155), offset: Offset(1.5, 2.5), blurRadius: 0),
                                  Shadow(color: Color(0xFF1E293B), offset: Offset(3, 5), blurRadius: 0),
                                  Shadow(color: Color(0xFF0F172A), offset: Offset(4, 7), blurRadius: 3),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFF9333EA), Color(0xFF581C87)],
                                ),
                                border: Border.all(color: Colors.white70, width: 1.2),
                                boxShadow: const [
                                  BoxShadow(color: Color(0xCC1E1B4B), offset: Offset(0, 4), blurRadius: 6),
                                ],
                              ),
                              child: const Text(
                                'Mobile',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'အာမခံ second ဖုန်းရောင်းဝယ်ရေး',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF1E1B4B),
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(color: Colors.white, offset: Offset(0, 1.5), blurRadius: 0),
                              Shadow(color: Color(0xAA4338CA), offset: Offset(1.5, 3), blurRadius: 3),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
                            ),
                            boxShadow: const [
                              BoxShadow(color: Color(0x880F172A), offset: Offset(0, 3), blurRadius: 5),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => _openUrl('tel:09692583793'),
                                child: const Text(
                                  '09-692583793',
                                  style: TextStyle(
                                    color: Color(0xFF9D174D),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => _openUrl('viber://chat?number=%2B959692583793'),
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Color(0xFF7E22CE),
                                  child: Icon(Icons.phone_in_talk, color: Colors.white, size: 12),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _openUrl('https://t.me/mickyway00'),
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Color(0xFF0284C7),
                                  child: Icon(Icons.send, color: Colors.white, size: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 1.5 LED Marquee Running Board (ဆိုင်းဘုတ်နဲ့ မှန်ဘောင်ကြား)
                const _LedMarqueeBoard(
                  message:
                      'အာမခံ : Software + Hardware (တစ်ပတ်)        ဖုန်းတစ်လုံးနဲ့အထက် 10% discount / ဖုန်းနှစ်လုံးနဲ့အထက် 10% + delivery free',
                ),
                const SizedBox(height: 12),

                // 2. Blue LED 3D မှန်ကောင်တာ (အောက်ကောင်တာပုံး ပိုမြင့်)
                _BlueLedGlassCounter(
                  items: _items,
                  scrollPos: _scrollPos,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                  loading: _loading,
                  feedStatus: _feedStatus,
                  onRefresh: _loadBloggerFeed,
                  onSelectItem: _openDetail,
                ),
                const SizedBox(height: 22),

                // 3. Blue Neon Contact Card (Brand Logos)
                Container(
                  padding: const EdgeInsets.all(2.2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF60A5FA), Color(0xFF1D4ED8), Color(0xFF38BDF8)],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x992563EB), blurRadius: 18, offset: Offset(0, 6)),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFF0284C7), Color(0xFF0B192C), Color(0xFF061021)],
                        stops: [0.0, 0.42, 1.0],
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
                                  fontFamily: 'Georgia',
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  _SamsungLogoChip(),
                                  SizedBox(width: 6),
                                  _AppleLogoChip(),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  _BrandLogoChip(
                                    label: 'vivo',
                                    gradient: [Color(0xFF0284C7), Color(0xFF0369A1)],
                                    italic: true,
                                  ),
                                  SizedBox(width: 6),
                                  _BrandLogoChip(
                                    label: 'MI',
                                    gradient: [Color(0xFFF97316), Color(0xFFC2410C)],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 84, color: const Color(0x557DD3FC)),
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
                                dotColor: const Color(0xFF60A5FA),
                                text: 'Tg-@mickyway00',
                                onTap: () => _openUrl('https://t.me/mickyway00'),
                              ),
                              const SizedBox(height: 8),
                              _ContactRow(
                                dotColor: const Color(0xFF34D399),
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

class _LedMarqueeBoard extends StatefulWidget {
  final String message;
  const _LedMarqueeBoard({required this.message});

  @override
  State<_LedMarqueeBoard> createState() => _LedMarqueeBoardState();
}

class _LedMarqueeBoardState extends State<_LedMarqueeBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fullText = '${widget.message}          •          ';
    const textStyle = TextStyle(
      color: Color(0xFFFFE066),
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.6,
      shadows: [
        Shadow(color: Color(0xFFFF9F1C), blurRadius: 8),
        Shadow(color: Color(0xCC38BDF8), blurRadius: 14),
      ],
    );

    return Container(
      height: 36,
      padding: const EdgeInsets.all(2.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF1D4ED8), Color(0xFF38BDF8)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x8838BDF8), blurRadius: 12, spreadRadius: 0.5),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF040914),
          border: Border.all(color: const Color(0xFF1E3A8A), width: 1),
        ),
        child: Stack(
          children: [
            // Subtle LED dot-matrix background
            Positioned.fill(
              child: CustomPaint(
                painter: _LedMatrixPainter(),
              ),
            ),
            // Running text marquee
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final painter = TextPainter(
                    text: TextSpan(text: fullText, style: textStyle),
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                  )..layout();
                  final textWidth = painter.width;

                  return AnimatedBuilder(
                    animation: _ctrl,
                    builder: (context, _) {
                      final offsetX = -(_ctrl.value * textWidth);
                      return Transform.translate(
                        offset: Offset(offsetX, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(fullText, maxLines: 1, softWrap: false, style: textStyle),
                            Text(fullText, maxLines: 1, softWrap: false, style: textStyle),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            // Side pulsing LED dots
            Positioned(
              left: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    final on = ((_ctrl.value * 16).floor() % 2) == 0;
                    return Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? const Color(0xFF38BDF8) : const Color(0xFF0C4A6E),
                        boxShadow: on
                            ? const [BoxShadow(color: Color(0xFF38BDF8), blurRadius: 8)]
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    final on = ((_ctrl.value * 16).floor() % 2) == 1;
                    return Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? const Color(0xFF38BDF8) : const Color(0xFF0C4A6E),
                        boxShadow: on
                            ? const [BoxShadow(color: Color(0xFF38BDF8), blurRadius: 8)]
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LedMatrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x2238BDF8);
    const step = 6.0;
    for (double x = 4; x < size.width; x += step) {
      for (double y = 4; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SamsungLogoChip extends StatelessWidget {
  const _SamsungLogoChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 25,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
        ),
        border: Border.all(color: Colors.white54, width: 1),
      ),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'SAMSUNG',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _AppleLogoChip extends StatelessWidget {
  const _AppleLogoChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 25,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: const Color(0xFF0F172A),
        border: Border.all(color: Colors.white54, width: 1),
      ),
      child: const Icon(Icons.apple, color: Colors.white, size: 18),
    );
  }
}

class _BrandLogoChip extends StatelessWidget {
  final String label;
  final List<Color> gradient;
  final bool italic;

  const _BrandLogoChip({
    required this.label,
    required this.gradient,
    this.italic = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 25,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(colors: gradient),
        border: Border.all(color: Colors.white38),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        ),
      ),
    );
  }
}

class _BlueLedGlassCounter extends StatelessWidget {
  final List<BloggerPhoneItem> items;
  final double scrollPos;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;
  final bool loading;
  final String feedStatus;
  final VoidCallback onRefresh;
  final ValueChanged<BloggerPhoneItem> onSelectItem;

  const _BlueLedGlassCounter({
    required this.items,
    required this.scrollPos,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.loading,
    required this.feedStatus,
    required this.onRefresh,
    required this.onSelectItem,
  });

  @override
  Widget build(BuildContext context) {
    final total = items.length;
    final hasBackPeek = total > 5;
    final baseIdx = (scrollPos.round() % total + total) % total;
    final frac = scrollPos - scrollPos.roundToDouble();

    return Column(
      children: [
        Container(
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              colors: [Color(0xFF38BDF8), Color(0xFFE0F2FE), Color(0xFF38BDF8)],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0xFF38BDF8), blurRadius: 14, spreadRadius: 1),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // Glass Display Case (138px - shorter than bottom cabinet)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            height: 138,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF60A5FA), width: 2.5),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFBAE6FD), Color(0xFF7DD3FC), Color(0xFFE0F2FE)],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x882563EB), blurRadius: 18, offset: Offset(0, 4)),
              ],
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (d) => onDragUpdate(d.delta.dx),
              onHorizontalDragEnd: (d) => onDragEnd(d.primaryVelocity ?? 0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  const slotOffsets = [-2, -1, 0, 1, 2];
                  final backItem = hasBackPeek ? items[(baseIdx + 5) % total] : null;

                  final orderedOffsets = [...slotOffsets]..sort((a, b) {
                      final da = (a - frac).abs();
                      final db = (b - frac).abs();
                      return db.compareTo(da);
                    });

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (backItem != null)
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: GestureDetector(
                              onTap: () => onSelectItem(backItem),
                              child: SizedBox(
                                width: 44,
                                height: 34,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: _PhoneCardVisual(item: backItem, compact: true),
                                ),
                              ),
                            ),
                          ),
                        ),

                      ...orderedOffsets.map((offset) {
                        final pos = offset - frac;
                        final dist = pos.abs().clamp(0.0, 2.5);
                        final focus = (1.0 - (dist / 2.2)).clamp(0.0, 1.0);
                        final itemIdx = (baseIdx + offset + total) % total;
                        final item = items[itemIdx];

                        final cardW = 52.0 + (focus * 13.0);
                        final cardH = 70.0 + (focus * 16.0);
                        final centerX = (w * 0.5) + (pos * (w * 0.185));
                        final bottomY = 14.0 + (focus * 6.0);

                        return Positioned(
                          left: centerX - (cardW / 2),
                          bottom: bottomY,
                          width: cardW,
                          height: cardH,
                          child: GestureDetector(
                            onTap: () => onSelectItem(item),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.002)
                                ..rotateY((pos * -0.14).clamp(-0.35, 0.35)),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(7),
                                      child: _PhoneCardVisual(item: item),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: Text(
                                      item.fallbackLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 6.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      Positioned(
                        top: 6,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A).withOpacity(0.82),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            feedStatus,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        top: 6,
                        right: 8,
                        child: InkWell(
                          onTap: loading ? null : onRefresh,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF2563EB)),
                            ),
                            child: loading
                                ? const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.refresh, size: 15, color: Color(0xFF0F172A)),
                          ),
                        ),
                      ),

                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: 11,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFFFFF), Color(0xFF93C5FD)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),

        // Lower Blue 3D Cabinet (228px - taller than glass showcase)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8), Color(0xFF1E3A8A), Color(0xFF0F172A)],
            ),
            boxShadow: [
              BoxShadow(color: Color(0xAA2563EB), blurRadius: 22, offset: Offset(0, 8)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFBAE6FD), width: 2.2),
              boxShadow: const [
                BoxShadow(color: Color(0xCC38BDF8), blurRadius: 14, spreadRadius: 1),
              ],
            ),
            child: Container(
              height: 228,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF60A5FA), width: 1),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 1.05,
                  colors: [Color(0xFF1E40AF), Color(0xFF0F172A), Color(0xFF060C18)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withOpacity(0.85), width: 2.4),
                        boxShadow: const [
                          BoxShadow(color: Color(0x8838BDF8), blurRadius: 14),
                        ],
                      ),
                      child: const Text(
                        'SAMSUNG',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.4,
                          shadows: [
                            Shadow(color: Color(0xFF60A5FA), blurRadius: 12),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_box_outlined, color: Colors.white, size: 23),
                        SizedBox(width: 8),
                        Text(
                          'Win Mobile',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(color: Color(0xFF38BDF8), blurRadius: 10),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        Container(
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const LinearGradient(
              colors: [Color(0xFF1D4ED8), Color(0xFF38BDF8), Color(0xFF1D4ED8)],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0xCC38BDF8), blurRadius: 16, spreadRadius: 1),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhoneCardVisual extends StatelessWidget {
  final BloggerPhoneItem item;
  final bool compact;
  const _PhoneCardVisual({required this.item, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final imgUrl = item.images.isNotEmpty ? item.images.first : null;
    if (imgUrl == null) {
      return _PhoneBodyArt(style: item.artStyle, compact: compact);
    }
    return Image.network(
      imgUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _PhoneBodyArt(style: item.artStyle, compact: compact);
      },
      errorBuilder: (_, __, ___) => _PhoneBodyArt(style: item.artStyle, compact: compact),
    );
  }
}

class _PhoneBodyArt extends StatelessWidget {
  final PhoneArtStyle style;
  final bool compact;
  const _PhoneBodyArt({required this.style, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PhoneBodyPainter(style: style, compact: compact),
      child: const SizedBox.expand(),
    );
  }
}

class _PhoneBodyPainter extends CustomPainter {
  final PhoneArtStyle style;
  final bool compact;
  const _PhoneBodyPainter({required this.style, required this.compact});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    List<Color> colors;
    switch (style) {
      case PhoneArtStyle.iphone16:
        colors = [const Color(0xFF0F766E), const Color(0xFF2DD4BF), const Color(0xFF042F2E)];
        break;
      case PhoneArtStyle.oppoFindX9:
        colors = [const Color(0xFFE7D6CC), const Color(0xFFA88F82), const Color(0xFF57473F)];
        break;
      case PhoneArtStyle.pixel10Pro:
        colors = [const Color(0xFF1E293B), const Color(0xFF475569), const Color(0xFF090D16)];
        break;
      case PhoneArtStyle.xiaomi17Pro:
        colors = [const Color(0xFF4F46E5), const Color(0xFFC026D3), const Color(0xFF1E1B4B)];
        break;
      case PhoneArtStyle.iphone13Pro:
        colors = [const Color(0xFFF59E0B), const Color(0xFFFDE68A), const Color(0xFF78350F)];
        break;
      case PhoneArtStyle.galaxyS24:
        colors = [const Color(0xFF6366F1), const Color(0xFFC7D2FE), const Color(0xFF312E81)];
        break;
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    if (compact) return;

    final camPaint = Paint()..color = const Color(0xCC090D16);
    final lensPaint = Paint()..color = const Color(0xFF38BDF8);
    if (style == PhoneArtStyle.pixel10Pro) {
      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 8, size.width - 8, 11),
        const Radius.circular(4),
      );
      canvas.drawRRect(bar, camPaint);
      canvas.drawCircle(Offset(size.width * 0.35, 13.5), 2.3, lensPaint);
      canvas.drawCircle(Offset(size.width * 0.65, 13.5), 2.3, lensPaint);
    } else {
      final bump = RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 5, 16, 16),
        const Radius.circular(4),
      );
      canvas.drawRRect(bump, camPaint);
      canvas.drawCircle(const Offset(10, 10), 2.0, lensPaint);
      canvas.drawCircle(const Offset(10, 16), 2.0, lensPaint);
      canvas.drawCircle(const Offset(16, 13), 2.0, lensPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PhoneBodyPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.compact != compact;
}

class BloggerPostDetailPage extends StatefulWidget {
  final BloggerPhoneItem item;
  final bool isNight;
  const BloggerPostDetailPage({super.key, required this.item, required this.isNight});

  @override
  State<BloggerPostDetailPage> createState() => _BloggerPostDetailPageState();
}

class _BloggerPostDetailPageState extends State<BloggerPostDetailPage> {
  double _yaw = 0.0;
  double _pitch = 0.0;

  Future<void> _openBrowser() async {
    final uri = Uri.parse(widget.item.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.item.images;
    final frontUrl = imgs.isNotEmpty ? imgs.first : null;
    final backUrl = imgs.length > 1 ? imgs[1] : frontUrl;

    final normalizedYaw = ((_yaw % (math.pi * 2)) + (math.pi * 2)) % (math.pi * 2);
    final isBackSide = normalizedYaw > math.pi / 2 && normalizedYaw < (math.pi * 1.5);
    final activeItem = BloggerPhoneItem(
      title: widget.item.title,
      summary: widget.item.summary,
      url: widget.item.url,
      images: [if (isBackSide && backUrl != null) backUrl else if (frontUrl != null) frontUrl],
      fallbackLabel: widget.item.fallbackLabel,
      artStyle: widget.item.artStyle,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF061124),
      appBar: AppBar(
        title: Text(widget.item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Open in Blogger',
            onPressed: _openBrowser,
            icon: const Icon(Icons.open_in_browser),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onPanUpdate: (d) {
              setState(() {
                _yaw += d.delta.dx * 0.015;
                _pitch = (_pitch - d.delta.dy * 0.01).clamp(-0.45, 0.45);
              });
            },
            onDoubleTap: () => setState(() {
              _yaw = 0;
              _pitch = 0;
            }),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateX(_pitch)
                ..rotateY(_yaw),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(isBackSide ? math.pi : 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 320,
                    color: const Color(0xFF0F172A),
                    padding: const EdgeInsets.all(20),
                    child: InteractiveViewer(
                      child: _PhoneCardVisual(item: activeItem),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              isBackSide ? 'Back 360° · Drag to spin' : 'Front 360° · Drag to spin',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF60A5FA)),
            ),
            child: Text(
              widget.item.summary,
              style: const TextStyle(color: Colors.white, height: 1.45),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _openBrowser,
            icon: const Icon(Icons.public),
            label: const Text('Blogger ထဲတွင် ဖွင့်ရန်'),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final Color dotColor;
  final String text;
  final VoidCallback onTap;

  const _ContactRow({
    required this.dotColor,
    required this.text,
    required this.onTap,
  });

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
