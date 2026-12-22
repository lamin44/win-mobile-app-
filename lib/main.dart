import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        scaffoldBackgroundColor: const Color(0xFFEAF1F6),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF040811),
      ),
      home: WinMobileStorefront(isNight: isNight),
    );
  }
}

class WinMobileStorefront extends StatefulWidget {
  final bool isNight;
  const WinMobileStorefront({super.key, required this.isNight});

  @override
  State<WinMobileStorefront> createState() => _WinMobileStorefrontState();
}

class _WinMobileStorefrontState extends State<WinMobileStorefront> {
  int _counterCycle = 0;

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
                ? const [Color(0xFF040914), Color(0xFF071324), Color(0xFF03060C)]
                : const [Color(0xFFF3F8FC), Color(0xFFDCECF7), Color(0xFFC6DDF0)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            children: [
              // 1. ဆိုင်းဘုတ် (WIN Mobile Signboard)
              _OuterGlassFrame(
                radius: 26,
                borderColor: const Color(0xFF3B82F6),
                glowColor: isNight ? const Color(0x552563EB) : const Color(0x22000000),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1D4ED8), Color(0xFF0F1E42)],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFDE047), Color(0xFFFACC15), Color(0xFFEAB308)],
                      ),
                      border: Border.all(color: Colors.white70, width: 1.4),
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
                        const SizedBox(height: 2),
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
                            children: const [
                              Text(
                                '09-692583793',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.phone_in_talk, color: Color(0xFFF472B6), size: 15),
                              SizedBox(width: 5),
                              Icon(Icons.send, color: Color(0xFF38BDF8), size: 15),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 2. ဖုန်းမှန်ကောင်တာ (Upper Glass Shelf + Lower 3D Beveled Pedestal)
              Column(
                children: [
                  _OuterGlassFrame(
                    radius: 14,
                    borderColor: const Color(0xFF7DD3FC),
                    glowColor: isNight ? const Color(0x5538BDF8) : const Color(0x220284C7),
                    child: Container(
                      height: 112,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isNight
                              ? [const Color(0xFF7CC6FE), const Color(0xFF3B82F6), const Color(0xFF172554)]
                              : [const Color(0xFFE0F2FE), const Color(0xFF93C5FD), const Color(0xFF60A5FA)],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 8,
                            right: 10,
                            child: InkWell(
                              onTap: () => setState(() => _counterCycle++),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF0284C7)),
                                ),
                                child: const Icon(Icons.refresh, size: 16, color: Color(0xFF0F172A)),
                              ),
                            ),
                          ),
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 18),
                              height: 10,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.15),
                                    Colors.white.withOpacity(0.75),
                                    Colors.white.withOpacity(0.15),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 16,
                            child: Text(
                              _counterCycle == 0 ? 'GLASS COUNTER' : 'COUNTER #${_counterCycle + 1}',
                              style: const TextStyle(
                                color: Color(0xFF0B1320),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _OuterGlassFrame(
                    radius: 14,
                    borderColor: const Color(0xFF60A5FA),
                    glowColor: isNight ? const Color(0x661D4ED8) : const Color(0x281D4ED8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF3B82F6),
                            Color(0xFF1D4ED8),
                            Color(0xFF0F296B),
                            Color(0xFF08163A),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF0D2878)],
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white.withOpacity(0.85), width: 2.2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x77000000),
                                  blurRadius: 14,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Text(
                              'SAMSUNG',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Color(0xFF0F296B),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Win Mobile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF38BDF8), Color(0xFF0A1936)],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // 3. လိပ်စာ / ဆက်သွယ်ရန် Card
              _OuterGlassFrame(
                radius: 22,
                borderColor: const Color(0xFF38BDF8),
                glowColor: isNight ? const Color(0x440284C7) : const Color(0x22000000),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0D2744), Color(0xFF06111F)],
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
                      Container(width: 1, height: 84, color: Colors.white24),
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
    );
  }
}

class _OuterGlassFrame extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color borderColor;
  final Color glowColor;

  const _OuterGlassFrame({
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
          BoxShadow(color: glowColor, blurRadius: 22, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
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
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.26),
                          Colors.white.withOpacity(0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.25, 0.6],
                      ),
                    ),
                  ),
                ),
              ),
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
        border: Border.all(color: Colors.white24),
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
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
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
