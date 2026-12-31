import 'package:flutter/material.dart';
import '../services/router_service.dart';

class DashboardScreen extends StatefulWidget {
  final RouterService routerService;
  final void Function(int tabIndex) onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.routerService,
    required this.onNavigateTab,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await widget.routerService.refreshAll();
    if (mounted) setState(() => _refreshing = false);
  }

  Future<void> _reboot() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة تشغيل الراوتر'),
        content: const Text('هل تريد إعادة تشغيل المودم الآن؟ سينقطع الاتصال مؤقتاً.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('إعادة تشغيل'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await widget.routerService.rebootRouter();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال أمر إعادة التشغيل بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.routerService.currentStatus;
    final tower = widget.routerService.currentTower;
    final devices = widget.routerService.connectedDevices;
    final cs = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.routerService.isDemoMode)
            Card(
              color: cs.secondaryContainer,
              child: const ListTile(
                leading: Icon(Icons.science_outlined),
                title: Text('وضع التجربة نشط'),
                subtitle: Text('تعرض البيانات الحالية محاكاة واقعية لحين ربط الراوتر الفعلي.'),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.router, color: cs.primary, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status.modelName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              '${status.networkMode} • IP: ${status.wanIp}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(status.isConnected ? 'متصل' : 'غير متصل'),
                        backgroundColor: status.isConnected
                            ? Colors.green.withOpacity(0.18)
                            : cs.errorContainer,
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MetricPill(
                        icon: Icons.signal_cellular_alt,
                        label: 'الإشارة',
                        value: '${status.signalBars}/5',
                      ),
                      _MetricPill(
                        icon: Icons.devices,
                        label: 'الأجهزة',
                        value: '${devices.length}',
                      ),
                      _MetricPill(
                        icon: Icons.wifi,
                        label: 'النطاق',
                        value: status.wifiBand,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.cell_tower, color: cs.primary),
              title: Text('البرج المتصل: ${tower.cellId} (PCI ${tower.pci})'),
              subtitle: Text(
                'ضغط البرج: ${tower.congestionLevel} (${tower.estimatedLoadPercent}%) • الترددات: ${tower.activeBands.join(' + ')}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => widget.onNavigateTab(3),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'إجراءات سريعة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _ActionCard(
                icon: Icons.speed,
                title: 'فحص السرعة والبنق',
                onTap: () => widget.onNavigateTab(1),
              ),
              _ActionCard(
                icon: Icons.auto_awesome,
                title: 'مساعد الذكاء Gemini',
                onTap: () => widget.onNavigateTab(4),
              ),
              _ActionCard(
                icon: Icons.devices_other,
                title: 'الأجهزة المتصلة',
                onTap: () => widget.onNavigateTab(2),
              ),
              _ActionCard(
                icon: Icons.restart_alt,
                title: _refreshing ? 'جاري التحديث...' : 'إعادة تشغيل المودم',
                onTap: _reboot,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: cs.primary),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
