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
          gradient: RadialGradient(
            center: const Alignment(0, -0.25),
            radius: 1.25,
            colors: isNight
                ? const [Color(0xFF0D2342), Color(0xFF050C18), Color(0xFF02050A)]
                : const [Color(0xFFF3F8FC), Color(0xFFDCECF7), Color(0xFFBBD6EC)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              // 1. 3D ဆိုင်းဘုတ် (WIN Mobile Signboard)
              _Cabinet3D(
                radius: 26,
                rimColor: const Color(0xFF60A5FA),
                glowColor: isNight ? const Color(0x662563EB) : const Color(0x28000000),
                depth: 10,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF2563EB), Color(0xFF172554), Color(0xFF09122B)],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFEF08A), Color(0xFFFACC15), Color(0xFFD97706)],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 5)),
                      ],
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
                                shadows: [
                                  Shadow(color: Colors.white70, offset: Offset(0, 2), blurRadius: 2),
                                ],
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Mobile',
                              style: TextStyle(
                                color: Color(0xFF7E22CE),
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                shadows: [
                                  Shadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 4),
                                ],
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
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4C3B7A), Color(0xFF281D45)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white60),
                            boxShadow: const [
                              BoxShadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 3)),
                            ],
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

              // 2. 3D ဖုန်းမှန်ကောင်တာ (Upper Glass Shelf + Extruded Counter Pedestal)
              Column(
                children: [
                  _Cabinet3D(
                    radius: 16,
                    rimColor: const Color(0xFFBAE6FD),
                    glowColor: isNight ? const Color(0x6638BDF8) : const Color(0x220284C7),
                    depth: 8,
                    child: Container(
                      height: 118,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isNight
                              ? [
                                  const Color(0xFF93C5FD),
                                  const Color(0xFF38BDF8),
                                  const Color(0xFF1E3A8A),
                                  const Color(0xFF0B1736),
                                ]
                              : [
                                  const Color(0xFFF0F9FF),
                                  const Color(0xFF7DD3FC),
                                  const Color(0xFF3B82F6),
                                ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(painter: _CounterGlassReflectionPainter()),
                          ),
                          Positioned(
                            top: 8,
                            right: 10,
                            child: InkWell(
                              onTap: () => setState(() => _counterCycle++),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF0284C7), width: 1.4),
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x44000000), blurRadius: 6, offset: Offset(0, 2)),
                                  ],
                                ),
                                child: const Icon(Icons.refresh, size: 16, color: Color(0xFF0F172A)),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 16,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFE0F2FE), Color(0xFF0369A1)],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 18,
                            left: 14,
                            child: Text(
                              _counterCycle == 0 ? 'GLASS COUNTER' : 'COUNTER #${_counterCycle + 1}',
                              style: const TextStyle(
                                color: Color(0xFF091326),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 3D Counter Pedestal with Side Bevels
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: isNight ? const Color(0x880284C7) : const Color(0x331D4ED8),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: _Cabinet3D(
                      radius: 18,
                      rimColor: const Color(0xFF93C5FD),
                      glowColor: const Color(0x551D4ED8),
                      depth: 14,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF60A5FA),
                              Color(0xFF1D4ED8),
                              Color(0xFF0F296B),
                              Color(0xFF06112E),
                            ],
                          ),
                        ),
                        child: Column(
                          children: [
                            Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0018)
                                ..rotateX(-0.18),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF3B82F6), Color(0xFF1E3A8A), Color(0xFF081952)],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: Colors.white.withOpacity(0.9), width: 2.2),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xAA000000),
                                      blurRadius: 18,
                                      offset: Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'SAMSUNG',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.4,
                                    shadows: [
                                      Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF081A46).withOpacity(0.75),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white38),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
                                ],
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
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // 3. 3D လိပ်စာ / ဆက်သွယ်ရန် Card
              _Cabinet3D(
                radius: 22,
                rimColor: const Color(0xFF38BDF8),
                glowColor: isNight ? const Color(0x550284C7) : const Color(0x22000000),
                depth: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF12325A), Color(0xFF09182C), Color(0xFF040B14)],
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
    );
  }
}

class _Cabinet3D extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color rimColor;
  final Color glowColor;
  final double depth;

  const _Cabinet3D({
    required this.child,
    required this.radius,
    required this.rimColor,
    required this.glowColor,
    this.depth = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: glowColor, blurRadius: 24, offset: Offset(0, depth + 2)),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Stack(
                children: [
                  child,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _CounterGlassReflectionPainter()),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(color: rimColor.withOpacity(0.9), width: 1.8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 3D extruded glass thickness lip
          Container(
            height: depth,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius * 0.6)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  rimColor.withOpacity(0.75),
                  const Color(0xFF071329),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterGlassReflectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sheen = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.36),
          Colors.white.withOpacity(0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.28, 0.65],
      ).createShader(Offset.zero & size);

    final diagonal = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.72, 0)
      ..lineTo(size.width * 0.32, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(diagonal, sheen);

    final edgePaint = Paint()
      ..color = Colors.white.withOpacity(0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(12, 2), Offset(size.width - 12, 2), edgePaint);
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
      width: 56,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withOpacity(1.0), color.withOpacity(0.65)],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white38),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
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
              boxShadow: [BoxShadow(color: dotColor.withOpacity(0.8), blurRadius: 6)],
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
