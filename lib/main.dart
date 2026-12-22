import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WinMobileOfflineCodeApp());

class WinMobileOfflineCodeApp extends StatelessWidget {
  const WinMobileOfflineCodeApp({super.key});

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
        scaffoldBackgroundColor: const Color(0xFFEAF1F6),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF060B12),
      ),
      home: OfflineStorefrontPage(isNight: isNight),
    );
  }
}

class PhoneSlot {
  final String name;
  final String tag;
  final String frontNote;
  final String backNote;
  final Color accent;

  const PhoneSlot({
    required this.name,
    required this.tag,
    required this.frontNote,
    required this.backNote,
    required this.accent,
  });
}

class OfflineStorefrontPage extends StatelessWidget {
  final bool isNight;
  const OfflineStorefrontPage({super.key, required this.isNight});

  static const shelfItems = [
    PhoneSlot(
      name: 'iPhone 16',
      tag: 'Apple',
      frontNote: 'Display & TrueTone Checked',
      backNote: 'Glass Back · Battery Health OK',
      accent: Color(0xFF38BDF8),
    ),
    PhoneSlot(
      name: 'Oppo Find X9',
      tag: 'Oppo',
      frontNote: 'AMOLED & Fingerprint OK',
      backNote: 'Camera Module Clean',
      accent: Color(0xFFF59E0B),
    ),
    PhoneSlot(
      name: 'Google Pixel 10 Pro',
      tag: 'Google',
      frontNote: 'Smooth Refresh & Speaker OK',
      backNote: 'Visor Bar Scratch-Free',
      accent: Color(0xFF22D3EE),
    ),
    PhoneSlot(
      name: 'Xiaomi 17 Pro',
      tag: 'Xiaomi',
      frontNote: 'Fast Charge & Sensor OK',
      backNote: 'Frame Tight · Tested',
      accent: Color(0xFFFB923C),
    ),
    PhoneSlot(
      name: 'iPhone 13 Pro',
      tag: 'Apple',
      frontNote: 'ProMotion & FaceID OK',
      backNote: 'Software + Hardware (တစ်ပတ်)',
      accent: Color(0xFFFACC15),
    ),
  ];

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const [Color(0xFF040811), Color(0xFF0B182B), Color(0xFF040811)]
                : const [Color(0xFFF3F8FC), Color(0xFFE1EEF7), Color(0xFFD0E3F0)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              // 3D Beveled WIN Mobile Banner
              _GlassBevelFrame(
                radius: 22,
                borderColor: const Color(0xFF60A5FA),
                glowColor: isNight ? const Color(0x5538BDF8) : const Color(0x22000000),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFDE047), Color(0xFFFACC15), Color(0xFFEAB308)],
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'WIN Mobile',
                        style: TextStyle(
                          color: Color(0xFF0B1320),
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'အာမခံ second ဖုန်းရောင်းဝယ်ရေး',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white30),
                        ),
                        child: const Text(
                          '09-692583793  ·  Viber  ·  Telegram',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3D Glass Display Counter Shelf
              _GlassBevelFrame(
                radius: 22,
                borderColor: isNight ? const Color(0xFF7DD3FC) : Colors.white,
                glowColor: isNight ? const Color(0x5500E5FF) : const Color(0x220F172A),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isNight
                          ? [const Color(0xFF1A4E7A), const Color(0xFF0D233D), const Color(0xFF071324)]
                          : [const Color(0xFFE7F4FE), const Color(0xFFC4E2F7), const Color(0xFF9ECAE9)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Glass Display Counter',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isNight ? Colors.cyanAccent : const Color(0xFF0F172A),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isNight ? 'NIGHT' : 'DAY',
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 152,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: shelfItems.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, i) {
                            final item = shelfItems[i];
                            return GestureDetector(
                              onTap: () => showModalBottomSheet(
                                context: context,
                                builder: (_) => SlotFlipSheet(slot: item, isNight: isNight),
                              ),
                              child: _GlassBevelFrame(
                                radius: 16,
                                borderColor: item.accent.withOpacity(0.9),
                                glowColor: item.accent.withOpacity(0.28),
                                child: Container(
                                  width: 106,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withOpacity(isNight ? 0.16 : 0.65),
                                        const Color(0xFF0B172A).withOpacity(isNight ? 0.85 : 0.35),
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        height: 82,
                                        width: 50,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(11),
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              item.accent.withOpacity(0.65),
                                              const Color(0xFF0F172A),
                                            ],
                                          ),
                                          border: Border.all(color: Colors.white70, width: 1.2),
                                        ),
                                        child: Icon(Icons.smartphone, color: Colors.white),
                                      ),
                                      Text(
                                        item.name,
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Bottom shelf lip (3D counter tray edge)
                      const SizedBox(height: 8),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF38BDF8), Color(0xFFE0F2FE), Color(0xFF0284C7)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3D Brand Showcase Counter (SAMSUNG / Win Mobile)
              _GlassBevelFrame(
                radius: 22,
                borderColor: const Color(0xFF93C5FD),
                glowColor: const Color(0x662563EB),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF091E4A)],
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 11),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E3A8A), Color(0xFF091B57)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 1.8),
                          boxShadow: const [
                            BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5)),
                          ],
                        ),
                        child: const Text(
                          'SAMSUNG',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white60),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_box, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Win Mobile',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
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
              const SizedBox(height: 16),

              // 3D Contact Card
              _GlassBevelFrame(
                radius: 22,
                borderColor: const Color(0xFF38BDF8),
                glowColor: const Color(0x330284C7),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF102542), Color(0xFF071120)],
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
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: const [
                                _MiniBadge(label: 'SAMSUNG', bg: Color(0xFF1D4ED8)),
                                _MiniBadge(label: 'iOS', bg: Color(0xFF1E293B)),
                                _MiniBadge(label: 'vivo', bg: Color(0xFF0284C7)),
                                _MiniBadge(label: 'MI', bg: Color(0xFFEA580C)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 86, color: Colors.white24),
                      const SizedBox(width: 12),
                      const Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• Ph (or) viber- 09692583793', style: TextStyle(fontSize: 12.5)),
                            SizedBox(height: 6),
                            Text('• Tg-@mickyway00', style: TextStyle(fontSize: 12.5)),
                            SizedBox(height: 6),
                            Text('• Wechatid- wxid_88x5114sch6622', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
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
                      await Clipboard.setData(
                        const ClipboardData(text: 'wxid_88x5114sch6622'),
                      );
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
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassBevelFrame extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color borderColor;
  final Color glowColor;

  const _GlassBevelFrame({
    required this.child,
    required this.radius,
    required this.borderColor,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: glowColor, blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Stack(
            children: [
              child,
              // Diagonal glass glare highlight
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _GlassGlarePainter()),
                ),
              ),
              // Beveled glass border
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(color: borderColor.withOpacity(0.85), width: 1.6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassGlarePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.32),
          Colors.white.withOpacity(0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.26, 0.55],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.65, 0)
      ..lineTo(size.width * 0.28, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color bg;
  const _MiniBadge({required this.label, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class SlotFlipSheet extends StatefulWidget {
  final PhoneSlot slot;
  final bool isNight;
  const SlotFlipSheet({super.key, required this.slot, required this.isNight});

  @override
  State<SlotFlipSheet> createState() => _SlotFlipSheetState();
}

class _SlotFlipSheetState extends State<SlotFlipSheet> {
  bool _back = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.slot.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: widget.slot.accent.withOpacity(0.18),
                        border: Border.all(color: widget.slot.accent, width: 1.5),
                      ),
                      child: InteractiveViewer(
                        child: Text(
                          _back ? widget.slot.backNote : widget.slot.frontNote,
                          textAlign: TextAlign.center,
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
          Text(_back ? 'Back view · Tap to flip' : 'Front view · Tap to flip'),
        ],
      ),
    );
  }
}
