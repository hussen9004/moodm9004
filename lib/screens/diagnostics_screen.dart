import 'package:flutter/material.dart';
import '../models/router_models.dart';
import '../services/router_service.dart';

class DiagnosticsScreen extends StatefulWidget {
  final RouterService routerService;
  final void Function(SpeedTestResult result) onSpeedTestComplete;

  const DiagnosticsScreen({
    super.key,
    required this.routerService,
    required this.onSpeedTestComplete,
  });

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  bool _running = false;
  SpeedTestResult? _result;
  int? _cloudflarePing;
  int? _googlePing;

  Future<void> _runPingOnly() async {
    setState(() => _running = true);
    final p1 = await widget.routerService.measurePing(url: 'https://1.1.1.1');
    final p2 = await widget.routerService.measurePing(
      url: 'https://www.google.com/generate_204',
    );
    if (!mounted) return;
    setState(() {
      _cloudflarePing = p1;
      _googlePing = p2;
      _running = false;
    });
  }

  Future<void> _runFullSpeedTest() async {
    setState(() => _running = true);
    final res = await widget.routerService.runSpeedTest();
    if (!mounted) return;
    widget.onSpeedTestComplete(res);
    setState(() {
      _result = res;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'فحص الشبكة والبنق والسرعة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'يقيس التطبيق زمن الاستجابة (Ping) وسرعة التحميل والرفع الفعلية.',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _running ? null : _runPingOnly,
                        icon: const Icon(Icons.network_ping),
                        label: const Text('فحص البنق فقط'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _running ? null : _runFullSpeedTest,
                        icon: _running
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.speed),
                        label: const Text('قياس السرعة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_cloudflarePing != null || _googlePing != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  title: const Text('بنق Cloudflare (1.1.1.1)'),
                  trailing: Text(
                    _cloudflarePing != null && _cloudflarePing! > 0
                        ? '${_cloudflarePing} ms'
                        : 'غير متاح',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('بنق Google'),
                  trailing: Text(
                    _googlePing != null && _googlePing! > 0
                        ? '${_googlePing} ms'
                        : 'غير متاح',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_result != null) ...[
          const SizedBox(height: 12),
          Card(
            color: cs.primaryContainer.withOpacity(0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'نتائج القياس',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SpeedStat(
                        label: 'التحميل',
                        value: '${_result!.downloadMbps} Mbps',
                        icon: Icons.download_rounded,
                      ),
                      _SpeedStat(
                        label: 'الرفع',
                        value: '${_result!.uploadMbps} Mbps',
                        icon: Icons.upload_rounded,
                      ),
                      _SpeedStat(
                        label: 'البنق',
                        value: '${_result!.pingMs} ms',
                        icon: Icons.timer_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('التذبذب (Jitter): ${_result!.jitterMs} ms'),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SpeedStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SpeedStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 26),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label),
      ],
    );
  }
}
