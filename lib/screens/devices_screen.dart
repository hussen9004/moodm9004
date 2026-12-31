import 'package:flutter/material.dart';
import '../services/router_service.dart';

class DevicesScreen extends StatefulWidget {
  final RouterService routerService;

  const DevicesScreen({super.key, required this.routerService});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final allDevices = widget.routerService.connectedDevices;
    final filtered = allDevices.where((d) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return d.name.toLowerCase().contains(q) ||
          d.ipAddress.contains(q) ||
          d.macAddress.toLowerCase().contains(q) ||
          d.deviceType.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.devices_rounded),
                  title: Text('إجمالي الأجهزة المتصلة: ${allDevices.length}'),
                  subtitle: const Text('عرض اسم الجهاز، النوع، IP، MAC، ونوع الاتصال'),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'ابحث باسم الجهاز أو IP أو MAC...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final d = filtered[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      d.connectionInterface.contains('LAN')
                          ? Icons.cable
                          : d.deviceType.contains('تلفاز')
                              ? Icons.tv
                              : Icons.smartphone,
                    ),
                  ),
                  title: Text(
                    d.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${d.deviceType}\nIP: ${d.ipAddress} • MAC: ${d.macAddress}\nالاتصال: ${d.connectionInterface}',
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${d.currentMbps} Mbps',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (d.signalDbm != 0)
                        Text(
                          '${d.signalDbm} dBm',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
