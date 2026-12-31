import 'package:flutter/material.dart';
import '../models/router_models.dart';
import '../services/gemini_service.dart';
import '../services/router_service.dart';

class AiAssistantScreen extends StatefulWidget {
  final RouterService routerService;
  final GeminiService geminiService;
  final SpeedTestResult? lastSpeedTest;

  const AiAssistantScreen({
    super.key,
    required this.routerService,
    required this.geminiService,
    this.lastSpeedTest,
  });

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _controller = TextEditingController();
  final List<AiChatMessage> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      AiChatMessage(
        isUser: false,
        text: 'مرحباً بك في مساعد مودم نجم الذكي (Gemini 4 Hydrogen).\n'
            'يمكنك البحث عن حلول الشبكة، طلب ضبط الترددات والنطاق بالذكاء الاصطناعي، أو الحصول على إرشادات حول ضغط البرج.',
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> _send(String prompt) async {
    final q = prompt.trim();
    if (q.isEmpty || _loading) return;

    _controller.clear();
    setState(() {
      _messages.add(AiChatMessage(isUser: true, text: q, timestamp: DateTime.now()));
      _loading = true;
    });

    final reply = await widget.geminiService.askAssistant(
      userQuery: q,
      status: widget.routerService.currentStatus,
      tower: widget.routerService.currentTower,
      lastSpeed: widget.lastSpeedTest,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _loading = false;
    });
  }

  Future<void> _applySuggestion(AiSuggestedConfig cfg) async {
    if (cfg.recommendedBand != null) {
      await widget.routerService.updateFrequencyBands([cfg.recommendedBand!]);
    }
    if (cfg.recommendedWifiBand != null) {
      await widget.routerService.updateWifiBand(cfg.recommendedWifiBand!);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تطبيق توصية الذكاء الاصطناعي على الراوتر')),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: const Text('اضبط الإعدادات تلقائياً'),
                onPressed: () => _send('حلل حالة البرج والراوتر واقترح أفضل تردد ونطاق حالياً'),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.cell_tower, size: 18),
                label: const Text('فحص ضغط البرج'),
                onPressed: () => _send('هل البرج المتصل به عليه ضغط وما التردد البديل الأفضل؟'),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.help_outline, size: 18),
                label: const Text('تحسين البنق للألعاب'),
                onPressed: () => _send('أعطني إرشادات عملية لتقليل البنق وتحسين الاستقرار'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final align = msg.isUser ? Alignment.centerRight : Alignment.centerLeft;
              final bg = msg.isUser ? cs.primaryContainer : cs.surfaceContainerHighest;
              return Align(
                alignment: align,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 520),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.text),
                      if (msg.suggestedConfig != null) ...[
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () => _applySuggestion(msg.suggestedConfig!),
                          icon: const Icon(Icons.auto_fix_high, size: 18),
                          label: Text(
                            'تطبيق التوصية (${msg.suggestedConfig!.recommendedBand ?? ''} / ${msg.suggestedConfig!.recommendedWifiBand ?? ''})',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_loading) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: const InputDecoration(
                    hintText: 'ابحث أو اسأل المساعد الذكي عن الراوتر...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _loading ? null : () => _send(_controller.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
