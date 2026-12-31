import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../services/router_service.dart';

class SettingsScreen extends StatefulWidget {
  final RouterService routerService;
  final GeminiService geminiService;
  final VoidCallback onLogout;

  const SettingsScreen({
    super.key,
    required this.routerService,
    required this.geminiService,
    required this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _ssidController;
  final _wifiPassController = TextEditingController();
  late TextEditingController _backendUrlController;
  final _apiKeyController = TextEditingController();
  bool _developerMode = false;

  @override
  void initState() {
    super.initState();
    _ssidController = TextEditingController(
      text: widget.routerService.currentStatus.wifiSsid,
    );
    _backendUrlController = TextEditingController(
      text: widget.geminiService.backendUrl,
    );
    _apiKeyController.text = widget.geminiService.devApiKey ?? '';
  }

  Future<void> _saveWifi() async {
    final ok = await widget.routerService.updateWifiCredentials(
      newSsid: _ssidController.text,
      newPassword: _wifiPassController.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'تم تحديث اسم الشبكة وكلمة سر الواي فاي'
              : 'تأكد من كتابة اسم الشبكة وكلمة مرور من 8 أحرف على الأقل',
        ),
      ),
    );
  }

  void _saveGeminiConfig() {
    widget.geminiService.backendUrl = _backendUrlController.text.trim();
    widget.geminiService.devApiKey = _apiKeyController.text.trim();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ إعدادات Gemini API')),
    );
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _wifiPassController.dispose();
    _backendUrlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tower = widget.routerService.currentTower;
    final status = widget.routerService.currentStatus;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تغيير اسم الشبكة وكلمة سر الواي فاي',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ssidController,
                  decoration: const InputDecoration(
                    labelText: 'اسم شبكة الواي فاي (SSID)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _wifiPassController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة السر الجديدة (8 أحرف فأكثر)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saveWifi,
                    child: const Text('تحديث كلمة سر الواي فاي'),
                  ),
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
                  'إعدادات الذكاء الاصطناعي (Gemini API)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _backendUrlController,
                  decoration: const InputDecoration(
                    labelText: 'رابط خادم Gemini Backend',
                    hintText: 'http://localhost:3000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _apiKeyController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'مفتاح Gemini API (للتطوير فقط)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _saveGeminiConfig,
                    child: const Text('حفظ إعدادات Gemini'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile.adaptive(
                title: const Text('وضع المطور والتشخيص المتقدم'),
                subtitle: const Text('عرض القراءات الهندسية الخام وسجلات النظام الرسمية'),
                value: _developerMode,
                onChanged: (v) => setState(() => _developerMode = v),
              ),
              if (_developerMode)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      Text('Firmware: ${status.firmwareVersion} | WAN: ${status.wanIp}'),
                      Text('Cell ID: ${tower.cellId} | PCI: ${tower.pci} | EARFCN: ${tower.earfcn}'),
                      const SizedBox(height: 8),
                      const Text(
                        'سجل التشخيص:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.routerService.developerLogs.join('\n'),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: Colors.greenAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('تسجيل الخروج من الراوتر'),
        ),
      ],
    );
  }
}
