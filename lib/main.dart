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
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C10),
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
                ? const [Color(0xFF0E1117), Color(0xFF171C26), Color(0xFF0A0C10)]
                : const [Color(0xFFFFFFFF), Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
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
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
              const SizedBox(height: 24),

              // 2. တကယ့်ဖုန်းမှန်ကောင်တာ အစစ်ပုံစံ (Realistic Glass Display Counter)
              _RealGlassCounter(isNight: isNight),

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
    );
  }
}

class _RealGlassCounter extends StatelessWidget {
  final bool isNight;
  const _RealGlassCounter({required this.isNight});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Back small glass showcase lip (like in the reference image)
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
                Colors.white.withOpacity(isNight ? 0.55 : 0.85),
                const Color(0xFF9FB2B0).withOpacity(0.25),
              ],
            ),
          ),
        ),

        // Main Tempered Glass Display Case
        SizedBox(
          height: 112,
          width: double.infinity,
          child: CustomPaint(
            painter: _GlassShowcasePainter(isNight: isNight),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isNight
                        ? const [Color(0xFFE5ECEB), Color(0xFFAAB8B6)]
                        : const [Color(0xFFFFFFFF), Color(0xFFDDE5E4)],
                  ),
                ),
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
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: const Color(0xFFFFF8E1),
                width: 2.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99FFF3C4),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Container(
              height: 148,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0x88FFF3C4),
                  width: 1,
                ),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 1.05,
                  colors: [
                    Color(0xFF4D463D),
                    Color(0xFF2E2923),
                    Color(0xFF1E1A16),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Subtle vertical brushed-metal sheen
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withOpacity(0.14),
                            Colors.transparent,
                            Colors.black.withOpacity(0.22),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'SAMSUNG',
                          style: TextStyle(
                            color: Color(0xFFFFFBF0),
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3.0,
                            shadows: [
                              Shadow(
                                color: Color(0xCCFFF3C4),
                                blurRadius: 18,
                              ),
                              Shadow(
                                color: Color(0xAA000000),
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFFFFFBF0),
                                  width: 1.6,
                                ),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x88FFF3C4),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.smartphone,
                                color: Color(0xFFFFFBF0),
                                size: 17,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Win Mobile',
                              style: TextStyle(
                                color: Color(0xFFFFFBF0),
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                shadows: [
                                  Shadow(
                                    color: Color(0xAAFFF3C4),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
              colors: [
                Color(0xFFCBB182),
                Color(0xFF7B6745),
                Color(0xFF423624),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassShowcasePainter extends CustomPainter {
  final bool isNight;
  _GlassShowcasePainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Interior glass background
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

    // 2. Back vertical shelf divider lines (depth illusion)
    final dividerPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(size.width * 0.33, 6), Offset(size.width * 0.33, size.height - 14), dividerPaint);
    canvas.drawLine(Offset(size.width * 0.66, 6), Offset(size.width * 0.66, size.height - 14), dividerPaint);

    // 3. Top inside LED light strip glow
    final ledGlow = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.95),
          const Color(0xFFE0F7F4).withOpacity(0.45),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 30));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 30), ledGlow);

    // 4. Diagonal glass sheen reflection
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.28),
          Colors.white.withOpacity(0.06),
          Colors.transparent,
        ],
      ).createShader(rect);
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.16, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(sheenPath, sheen);

    // 5. Tempered green-tinted thick glass edges (top, left, right)
    final glassEdgePaint = Paint()
      ..color = const Color(0xFF1F423F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawLine(const Offset(0, 1.5), Offset(size.width, 1.5), glassEdgePaint);
    canvas.drawLine(const Offset(1.5, 0), Offset(1.5, size.height), glassEdgePaint);
    canvas.drawLine(Offset(size.width - 1.5, 0), Offset(size.width - 1.5, size.height), glassEdgePaint);

    // Inner bright glass highlight line
    final innerLine = Paint()
      ..color = const Color(0x99C7F0EA)
      ..strokeWidth = 1.0;
    canvas.drawLine(const Offset(4, 4), Offset(size.width - 4, 4), innerLine);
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
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withOpacity(0.75)],
        ),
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
