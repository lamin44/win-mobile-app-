import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:win_mobile_app/main.dart';

class DetailPage extends StatefulWidget {
  final PhonePost post;
  final Future<void> Function(String) onOpen;
  final bool isNight;

  const DetailPage({
    super.key,
    required this.post,
    required this.onOpen,
    required this.isNight,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    const wechatId = 'wxid_88x5114sch6622';
    final p = widget.post;
    final activeImg = _showBack ? p.secondaryImage : p.primaryImage;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.title),
        actions: [
          IconButton(
            tooltip: 'Flip Front/Back',
            icon: const Icon(Icons.flip),
            onPressed: () => setState(() => _showBack = !_showBack),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          GestureDetector(
            onTap: () => setState(() => _showBack = !_showBack),
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: widget.isNight ? Colors.cyanAccent.withOpacity(0.35) : Colors.black12,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isNight ? const Color(0x2800E5FF) : const Color(0x16000000),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _showBack ? math.pi : 0),
                  duration: const Duration(milliseconds: 450),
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
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 3.5,
                          child: Image.network(activeImg, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _showBack
                  ? 'Back View (Tap to Flip / Pinch to Zoom)'
                  : 'Front View (Tap to Flip / Pinch to Zoom)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            p.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Price: ${p.price}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blue),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1EC),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'အာမခံ : Software + Hardware (တစ်ပတ်)',
              style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 14),
          Text(p.summary, style: const TextStyle(fontStyle: FontStyle.italic, height: 1.55)),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => widget.onOpen('https://t.me/mickyway00'),
            child: const Text('Order via Telegram (@mickyway00)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => widget.onOpen('tel:09692583793'),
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
