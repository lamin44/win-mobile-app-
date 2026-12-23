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
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C10),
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
  late final AnimationController _shelfAnim;
  bool _loading = false;
  String _feedStatus = 'Offline (6)';
  List<BloggerPhoneItem> _items = _fallbackItems;

  static const List<BloggerPhoneItem> _fallbackItems = [
    BloggerPhoneItem(
      title: 'iPhone 16 · Win Mobile',
      summary: 'Software + Hardware (တစ်ပတ်) အာမခံ · 09-692583793',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'iPhone 16',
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
      fallbackLabel: 'Pixel 10 pro',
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
      fallbackLabel: 'iPhone 13 pro',
      artStyle: PhoneArtStyle.iphone13Pro,
    ),
    BloggerPhoneItem(
      title: 'Galaxy S24 Ultra · Win Mobile',
      summary: 'နောက်တန်း Stock Unit · အာမခံ second ဖုန်း',
      url: 'https://winmobile00.blogspot.com/?m=1',
      images: [],
      fallbackLabel: 'S24 Ultra',
      artStyle: PhoneArtStyle.pixel10Pro,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _shelfAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _loadBloggerFeed();
  }

  @override
  void dispose() {
    _shelfAnim.dispose();
    super.dispose();
  }

  PhoneArtStyle _guessStyle(String title, int index) {
    final t = title.toLowerCase();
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

    // 1. img src / data-src / data-original-src
    final attrRegex = RegExp(
      r'''<img[^>]+(?:src|data-src|data-original-src)=["']([^"']+)["']''',
      caseSensitive: false,
    );
    for (final m in attrRegex.allMatches(contentHtml)) {
      final u = _normalizeImageUrl(m.group(1) ?? '');
      if (u.startsWith('https://')) found.add(u);
    }

    // 2. Blogger / Googleusercontent image links inside href
    final hrefRegex = RegExp(
      r'''href=["'](https?://[^"']*(?:googleusercontent\.com|bp\.blogspot\.com|blogger\.googleusercontent\.com)[^"']*)["']''',
      caseSensitive: false,
    );
    for (final m in hrefRegex.allMatches(contentHtml)) {
      final u = _normalizeImageUrl(m.group(1) ?? '');
      if (u.startsWith('https://')) found.add(u);
    }

    // 3. media$thumbnail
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
          .timeout(const Duration(seconds: 12));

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
        setState(() => _feedStatus = 'Offline (${_items.length})');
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
    final isNight = widget.isNight;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const [Color(0xFF0E1117), Color(0xFF171C26), Color(0xFF0A0C10)]
                : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadBloggerFeed,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
              children: [
                // 1. WIN Mobile ဆိုင်းဘုတ်
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3E352C), Color(0xFF1E1915)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isNight ? 0.5 : 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFEF08A), Color(0xFFFACC15), Color(0xFFEAB308)],
                      ),
                      border: Border.all(color: Colors.white70, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'WIN',
                              style: TextStyle(
                                color: Color(0xFF090D16),
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Mobile',
                              style: TextStyle(
                                color: Color(0xFF7E22CE),
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'အာမခံ second ဖုန်းရောင်းဝယ်ရေး',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF1E1B4B),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E234A),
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
                const SizedBox(height: 24),

                // 2. Bronze/LED 3D မှန်ကောင်တာ (မှန်ဘောင်ကို အောက်ကောင်တာထက် နည်းနည်းတိုထားတယ်)
                _AnimatedBronzeGlassCounter(
                  isNight: isNight,
                  items: _items,
                  animation: _shelfAnim,
                  loading: _loading,
                  feedStatus: _feedStatus,
                  onRefresh: _loadBloggerFeed,
                  onSelectItem: _openDetail,
                ),
                const SizedBox(height: 26),

                // 3. လိပ်စာ / ဆက်သွယ်ရန် Card
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF8C7A65), Color(0xFF3A3229), Color(0xFF6B5D4D)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isNight ? 0.55 : 0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF28231E), Color(0xFF14110F)],
                      ),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              Text(
                                'Win mobile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _BrandChip(label: 'SAMSUNG', color: Color(0xFF1D4ED8)),
                                  SizedBox(width: 6),
                                  _BrandChip(label: 'iOS', color: Color(0xFF334155)),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _BrandChip(label: 'vivo', color: Color(0xFF0284C7)),
                                  SizedBox(width: 6),
                                  _BrandChip(label: 'MI', color: Color(0xFFEA580C)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 84, color: const Color(0x44FFF4D4)),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ContactRow(
                                dotColor: const Color(0xFFFFF1C1),
                                text: 'Ph (or) viber-\n09692583793',
                                onTap: () => _openUrl('tel:09692583793'),
                              ),
                              const SizedBox(height: 8),
                              _ContactRow(
                                dotColor: const Color(0xFF38BDF8),
                                text: 'Tg-@mickyway00',
                                onTap: () => _openUrl('https://t.me/mickyway00'),
                              ),
                              const SizedBox(height: 8),
                              _ContactRow(
                                dotColor: const Color(0xFF4ADE80),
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

class _AnimatedBronzeGlassCounter extends StatefulWidget {
  final bool isNight;
  final List<BloggerPhoneItem> items;
  final Animation<double> animation;
  final bool loading;
  final String feedStatus;
  final VoidCallback onRefresh;
  final ValueChanged<BloggerPhoneItem> onSelectItem;

  const _AnimatedBronzeGlassCounter({
    required this.isNight,
    required this.items,
    required this.animation,
    required this.loading,
    required this.feedStatus,
    required this.onRefresh,
    required this.onSelectItem,
  });

  @override
  State<_AnimatedBronzeGlassCounter> createState() => _AnimatedBronzeGlassCounterState();
}

class _AnimatedBronzeGlassCounterState extends State<_AnimatedBronzeGlassCounter> {
  final Map<int, double> _manualYaw = {};

  @override
  Widget build(BuildContext context) {
    final frontItems = widget.items.take(5).toList();
    final backItems = widget.items.length > 5 ? widget.items.skip(5).toList() : const <BloggerPhoneItem>[];

    return Column(
      children: [
        // Back small glass showcase lip
        Container(
          width: MediaQuery.of(context).size.width * 0.56,
          height: 16,
          decoration: BoxDecoration(
            border: const Border(
              top: BorderSide(color: Color(0xFF28423F), width: 2.5),
              left: BorderSide(color: Color(0xFF28423F), width: 2.5),
              right: BorderSide(color: Color(0xFF28423F), width: 2.5),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(widget.isNight ? 0.55 : 0.85),
                const Color(0xFF9FB2B0).withOpacity(0.25),
              ],
            ),
          ),
        ),

        // Main Tempered Glass Display Case (အောက်ကောင်တာထက် နည်းနည်းတိုထားတယ်)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            height: 152,
            width: double.infinity,
            child: CustomPaint(
              painter: _GlassShowcasePainter(isNight: widget.isNight),
              child: Stack(
                children: [
                  // Back Row (၅ လုံးထက်ပိုရင် နောက်ဖက်မှာ ထောင်ပေါ်မယ့် ဖုန်းများ)
                  if (backItems.isNotEmpty)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 54,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: backItems.take(3).map((item) {
                          final imgUrl = item.images.isNotEmpty ? item.images.first : null;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: GestureDetector(
                              onTap: () => widget.onSelectItem(item),
                              child: SizedBox(
                                width: 38,
                                height: 48,
                                child: imgUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: _NetPhoneImage(
                                          url: imgUrl,
                                          style: item.artStyle,
                                        ),
                                      )
                                    : _PhoneBodyArt(style: item.artStyle),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  // Front Row (ရှေ့မှာ ဖုန်း ၅ လုံး + ဘယ်/ညာ ပတ်လှည့်လို့ရ)
                  Positioned.fill(
                    top: 34,
                    bottom: 16,
                    left: 8,
                    right: 8,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(frontItems.length, (i) {
                        final item = frontItems[i];
                        final imgUrl = item.images.isNotEmpty ? item.images.first : null;
                        final yaw = _manualYaw[i] ?? 0.0;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: AnimatedBuilder(
                              animation: widget.animation,
                              builder: (context, child) {
                                final phase = (widget.animation.value * math.pi * 2) + (i * 0.85);
                                final dy = math.sin(phase) * 2.0;
                                return Transform.translate(offset: Offset(0, dy), child: child);
                              },
                              child: GestureDetector(
                                onTap: () => widget.onSelectItem(item),
                                onHorizontalDragUpdate: (d) {
                                  setState(() {
                                    _manualYaw[i] = (_manualYaw[i] ?? 0.0) + (d.delta.dx * 0.035);
                                  });
                                },
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.0022)
                                    ..rotateY(yaw),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        height: 76,
                                        width: 42,
                                        child: imgUrl != null
                                            ? ClipRRect(
                                                borderRadius: BorderRadius.circular(7),
                                                child: _NetPhoneImage(
                                                  url: imgUrl,
                                                  style: item.artStyle,
                                                ),
                                              )
                                            : _PhoneBodyArt(style: item.artStyle),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.92),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          item.fallbackLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 6.8,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // Status badge (top-left)
                  Positioned(
                    top: 6,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F423F).withOpacity(0.88),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        widget.feedStatus,
                        style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),

                  // Refresh button (top-right)
                  Positioned(
                    top: 6,
                    right: 8,
                    child: InkWell(
                      onTap: widget.loading ? null : widget.onRefresh,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF28423F)),
                        ),
                        child: widget.loading
                            ? const Padding(
                                padding: EdgeInsets.all(6),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh, size: 14, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ),

                  // Glossy shelf lip
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 11,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: widget.isNight
                              ? const [Color(0xFFE5ECEB), Color(0xFFAAB8B6)]
                              : const [Color(0xFFFFFFFF), Color(0xFFDDE5E4)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Lower Bronze / Dark Metallic Cabinet with Warm LED Inner Frame
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF473E33),
                Color(0xFF312A22),
                Color(0xFF231E18),
                Color(0xFF1A1612),
              ],
            ),
            boxShadow: [
              BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 10)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: const Color(0xFFFFF8E1), width: 2.2),
              boxShadow: const [
                BoxShadow(color: Color(0x99FFF3C4), blurRadius: 12, spreadRadius: 1),
              ],
            ),
            child: Container(
              height: 154,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x88FFF3C4), width: 1),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 1.05,
                  colors: [Color(0xFF4D463D), Color(0xFF2E2923), Color(0xFF1E1A16)],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SAMSUNG',
                      style: TextStyle(
                        color: Color(0xFFFFFBF0),
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.0,
                        shadows: [
                          Shadow(color: Color(0xCCFFF3C4), blurRadius: 18),
                          Shadow(color: Color(0xAA000000), offset: Offset(0, 2), blurRadius: 4),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.smartphone, color: Color(0xFFFFFBF0), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Win Mobile',
                          style: TextStyle(
                            color: Color(0xFFFFFBF0),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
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

        // Lit recessed base plinth
        Container(
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFCBB182), Color(0xFF7B6745), Color(0xFF423624)],
            ),
          ),
        ),
      ],
    );
  }
}

class _NetPhoneImage extends StatelessWidget {
  final String url;
  final PhoneArtStyle style;
  const _NetPhoneImage({required this.url, required this.style});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _PhoneBodyArt(style: style);
      },
      errorBuilder: (_, __, ___) => _PhoneBodyArt(style: style),
    );
  }
}

class _PhoneBodyArt extends StatelessWidget {
  final PhoneArtStyle style;
  const _PhoneBodyArt({required this.style});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PhoneBodyPainter(style: style),
      child: const SizedBox.expand(),
    );
  }
}

class _PhoneBodyPainter extends CustomPainter {
  final PhoneArtStyle style;
  const _PhoneBodyPainter({required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      const Radius.circular(8),
    );

    List<Color> colors;
    switch (style) {
      case PhoneArtStyle.iphone16:
        colors = [const Color(0xFF99F6E4), const Color(0xFF0D9488), const Color(0xFF115E59)];
        break;
      case PhoneArtStyle.oppoFindX9:
        colors = [const Color(0xFFF3E8E2), const Color(0xFFD6C2B8), const Color(0xFFA89288)];
        break;
      case PhoneArtStyle.pixel10Pro:
        colors = [const Color(0xFF334155), const Color(0xFF0F172A), const Color(0xFF020617)];
        break;
      case PhoneArtStyle.xiaomi17Pro:
        colors = [const Color(0xFF6366F1), const Color(0xFF9333EA), const Color(0xFF312E81)];
        break;
      case PhoneArtStyle.iphone13Pro:
        colors = [const Color(0xFFFDE68A), const Color(0xFFD97706), const Color(0xFF78350F)];
        break;
    }

    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(bodyRect.outerRect),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = Colors.white.withOpacity(0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    final camPaint = Paint()..color = const Color(0xFF0F172A);
    final lensPaint = Paint()..color = const Color(0xFF38BDF8);
    if (style == PhoneArtStyle.pixel10Pro) {
      final bar = RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 11, size.width - 10, 10),
        const Radius.circular(5),
      );
      canvas.drawRRect(bar, camPaint);
      canvas.drawCircle(Offset(size.width * 0.36, 16), 2.3, lensPaint);
      canvas.drawCircle(Offset(size.width * 0.64, 16), 2.3, lensPaint);
    } else {
      final bump = RRect.fromRectAndRadius(
        Rect.fromLTWH(6, 6, 15, 15),
        const Radius.circular(5),
      );
      canvas.drawRRect(bump, camPaint);
      canvas.drawCircle(const Offset(11, 11), 2.0, lensPaint);
      canvas.drawCircle(const Offset(11, 17), 2.0, lensPaint);
      canvas.drawCircle(const Offset(17, 14), 2.0, lensPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PhoneBodyPainter oldDelegate) => oldDelegate.style != style;
}

class BloggerPostDetailPage extends StatefulWidget {
  final BloggerPhoneItem item;
  final bool isNight;
  const BloggerPostDetailPage({super.key, required this.item, required this.isNight});

  @override
  State<BloggerPostDetailPage> createState() => _BloggerPostDetailPageState();
}

class _BloggerPostDetailPageState extends State<BloggerPostDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  double _yaw = 0.0;
  double _pitch = 0.0;
  bool _autoSpin = false;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..addListener(() {
        if (_autoSpin && mounted) {
          setState(() => _yaw = _spinCtrl.value * math.pi * 2);
        }
      });
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  void _toggleAutoSpin() {
    setState(() {
      _autoSpin = !_autoSpin;
      if (_autoSpin) {
        _spinCtrl.repeat();
      } else {
        _spinCtrl.stop();
      }
    });
  }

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
    final activeUrl = isBackSide ? backUrl : frontUrl;

    return Scaffold(
      backgroundColor: widget.isNight ? const Color(0xFF0A0C10) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(widget.item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Auto 360°',
            onPressed: _toggleAutoSpin,
            icon: Icon(_autoSpin ? Icons.pause_circle : Icons.sync),
          ),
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
              if (_autoSpin) {
                _spinCtrl.stop();
                _autoSpin = false;
              }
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
                    color: const Color(0xFF1E1A16),
                    padding: const EdgeInsets.all(20),
                    child: InteractiveViewer(
                      child: activeUrl != null
                          ? _NetPhoneImage(url: activeUrl, style: widget.item.artStyle)
                          : _PhoneBodyArt(style: widget.item.artStyle),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isBackSide ? 'Back 360° · Drag to spin' : 'Front 360° · Drag to spin',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: _toggleAutoSpin,
                child: Text(_autoSpin ? 'Stop Spin' : 'Auto 360°'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF231E18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x88FFF3C4)),
            ),
            child: Text(
              widget.item.summary,
              style: const TextStyle(color: Color(0xFFFFFBF0), height: 1.45),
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

class _GlassShowcasePainter extends CustomPainter {
  final bool isNight;
  _GlassShowcasePainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isNight
            ? [
                const Color(0xFF283A39).withOpacity(0.85),
                const Color(0xFF1A2525).withOpacity(0.75),
                const Color(0xFF334242).withOpacity(0.8),
              ]
            : [
                const Color(0xFFDDE7E6).withOpacity(0.9),
                const Color(0xFFC5D2D1).withOpacity(0.65),
                const Color(0xFFE7EFEF).withOpacity(0.85),
              ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final glassEdgePaint = Paint()
      ..color = const Color(0xFF1F423F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawLine(const Offset(0, 1.5), Offset(size.width, 1.5), glassEdgePaint);
    canvas.drawLine(const Offset(1.5, 0), Offset(1.5, size.height), glassEdgePaint);
    canvas.drawLine(Offset(size.width - 1.5, 0), Offset(size.width - 1.5, size.height), glassEdgePaint);
  }

  @override
  bool shouldRepaint(covariant _GlassShowcasePainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

class _BrandChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BrandChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white38),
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
              boxShadow: [BoxShadow(color: dotColor.withOpacity(0.7), blurRadius: 5)],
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
