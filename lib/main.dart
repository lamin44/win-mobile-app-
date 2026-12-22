import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WinMobileGlassDemoApp());

class WinMobileGlassDemoApp extends StatelessWidget {
  const WinMobileGlassDemoApp({super.key});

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
      home: GlassCounterHome(isNight: isNight),
    );
  }
}

class GlassCounterHome extends StatelessWidget {
  final bool isNight;
  const GlassCounterHome({super.key, required this.isNight});

  static const demoItems = [
    ('iPhone 15 Pro', 'Front / Back Glass'),
    ('Galaxy S24 Ultra', 'Titanium Frame'),
    ('Pixel 8 Pro', 'Camera Bar View'),
    ('Redmi Note 13', 'Slim Counter Slot'),
  ];

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final glassFill = isNight ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.68);
    final glassBorder = isNight ? Colors.cyanAccent.withOpacity(0.32) : Colors.white.withOpacity(0.92);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: isNight ? const Color(0xCC0B111C) : const Color(0xCCF4F8FB),
        elevation: 0,
        title: Text(isNight ? 'Win mobile · Night Glass' : 'Win mobile · Day Glass'),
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
                ),
                child: const Text(
                  'Glass Theme Preview · Feed Off',
                  style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w700),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.82,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: demoItems.length,
                  itemBuilder: (context, i) {
                    final item = demoItems[i];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: InkWell(
                          onTap: () => showModalBottomSheet(
                            context: context,
                            builder: (_) => FlipPreviewSheet(title: item.$1, isNight: isNight),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: glassFill,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: glassBorder, width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: isNight ? const Color(0x2800E5FF) : const Color(0x180F172A),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.white.withOpacity(isNight ? 0.16 : 0.45),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.smartphone,
                                      size: 56,
                                      color: isNight ? Colors.cyanAccent : const Color(0xFF0284C7),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  color: isNight
                                      ? Colors.black.withOpacity(0.45)
                                      : Colors.white.withOpacity(0.75),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text(item.$2, style: const TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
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
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () async {
                        await Clipboard.setData(const ClipboardData(text: 'wxid_88x5114sch6622'));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('WeChat ID copied')),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FlipPreviewSheet extends StatefulWidget {
  final String title;
  final bool isNight;
  const FlipPreviewSheet({super.key, required this.title, required this.isNight});

  @override
  State<FlipPreviewSheet> createState() => _FlipPreviewSheetState();
}

class _FlipPreviewSheetState extends State<FlipPreviewSheet> {
  bool _back = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => setState(() => _back = !_back),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _back ? math.pi : 0),
              duration: const Duration(milliseconds: 400),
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
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: widget.isNight ? const Color(0xFF142238) : const Color(0xFFDCEAF5),
                        border: Border.all(
                          color: widget.isNight ? Colors.cyanAccent : Colors.white,
                          width: 1.5,
                        ),
                      ),
                      child: InteractiveViewer(
                        child: Text(
                          _back ? 'BACK GLASS VIEW' : 'FRONT GLASS VIEW',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Text('Tap card to flip · Pinch to zoom'),
        ],
      ),
    );
  }
}
