import 'package:flutter/material.dart';
import '../services/router_service.dart';

class TowerBandsScreen extends StatefulWidget {
  final RouterService routerService;

  const TowerBandsScreen({super.key, required this.routerService});

  @override
  State<TowerBandsScreen> createState() => _TowerBandsScreenState();
}

class _TowerBandsScreenState extends State<TowerBandsScreen> {
  late Set<String> _selectedBands;
  late String _selectedWifiBand;
  bool _saving = false;
  bool _checkingTower = false;

  @override
  void initState() {
    super.initState();
    _selectedBands = widget.routerService.currentTower.activeBands.toSet();
    _selectedWifiBand = widget.routerService.currentStatus.wifiBand;
  }

  Future<void> _refreshTower() async {
    setState(() => _checkingTower = true);
    await widget.routerService.refreshAll();
    if (!mounted) return;
    setState(() => _checkingTower = false);
  }

  Future<void> _saveBands() async {
    if (_selectedBands.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر تردداً واحداً على الأقل')),
      );
      return;
    }
    setState(() => _saving = true);
    await widget.routerService.updateFrequencyBands(_selectedBands.toList());
    await widget.routerService.updateWifiBand(_selectedWifiBand);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الترددات ونطاق الواي فاي بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tower = widget.routerService.currentTower;
    final cs = Theme.of(context).colorScheme;
    final loadColor = tower.estimatedLoadPercent >= 75
        ? Colors.red
        : tower.estimatedLoadPercent >= 45
            ? Colors.orange
            : Colors.green;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.cell_tower, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'البرج المتصل: ${tower.cellId}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: _checkingTower ? null : _refreshTower,
                      icon: _checkingTower
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh),
                      tooltip: 'فحص ضغط البرج',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('المشغل: ${tower.operatorName} • PCI: ${tower.pci} • EARFCN: ${tower.earfcn}'),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('حالة الضغط على البرج: ${tower.congestionLevel}'),
                    Text(
                      '${tower.estimatedLoadPercent}%',
                      style: TextStyle(fontWeight: FontWeight.bold, color: loadColor),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: tower.estimatedLoadPercent / 100.0,
                  color: loadColor,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text('RSRP: ${tower.rsrp} dBm')),
                    Chip(label: Text('RSRQ: ${tower.rsrq} dB')),
                    Chip(label: Text('SINR: ${tower.sinr} dB')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الترددات التي يقبلها البرج (4G/5G Bands)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text('اختر الترددات التي ترغب بتثبيت المودم عليها:'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tower.supportedBands.map((band) {
                    final selected = _selectedBands.contains(band);
                    return FilterChip(
                      label: Text(band),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedBands.add(band);
                          } else {
                            _selectedBands.remove(band);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تغيير نطاق الواي فاي (Wi-Fi Band)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: '2.4GHz', label: Text('2.4GHz')),
                    ButtonSegment(value: '5GHz', label: Text('5GHz')),
                    ButtonSegment(value: 'Dual-Band', label: Text('مزدوج')),
                  ],
                  selected: {_selectedWifiBand},
                  onSelectionChanged: (set) {
                    setState(() => _selectedWifiBand = set.first);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _saveBands,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'جاري التطبيق...' : 'حفظ وتطبيق الإعدادات'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
