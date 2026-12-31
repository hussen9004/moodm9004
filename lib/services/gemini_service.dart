import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/router_models.dart';

/// Client for Gemini API features (advanced AI search, smart router tuning,
/// and Arabic troubleshooting guidance) using the Interactions API (`gemini-4-hydrogen`).
class GeminiService {
  String backendUrl;
  String? devApiKey;
  String? _lastInteractionId;

  GeminiService({
    this.backendUrl = 'http://localhost:3000',
    this.devApiKey,
  });

  void resetConversation() {
    _lastInteractionId = null;
  }

  /// Sends a prompt with live router & tower telemetry to Gemini API.
  Future<AiChatMessage> askAssistant({
    required String userQuery,
    required RouterStatus status,
    required CellTowerInfo tower,
    SpeedTestResult? lastSpeed,
  }) async {
    final telemetryContext = {
      'routerModel': status.modelName,
      'networkMode': status.networkMode,
      'wifiBand': status.wifiBand,
      'signalBars': status.signalBars,
      'tower': tower.toJson(),
      if (lastSpeed != null)
        'lastSpeedTest': {
          'pingMs': lastSpeed.pingMs,
          'downloadMbps': lastSpeed.downloadMbps,
          'uploadMbps': lastSpeed.uploadMbps,
        },
    };

    // 1) Prefer calling the local/hosted Node.js Gemini API backend (@google/genai).
    try {
      final res = await http
          .post(
            Uri.parse('$backendUrl/api/ai/assist'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'query': userQuery,
              'telemetry': telemetryContext,
              'previousInteractionId': _lastInteractionId,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        _lastInteractionId = data['interactionId'] as String?;
        final rec = data['recommendation'] as Map<String, dynamic>?;
        return AiChatMessage(
          isUser: false,
          text: (data['reply'] as String?) ?? 'تم استلام الرد.',
          timestamp: DateTime.now(),
          suggestedConfig: rec == null
              ? null
              : AiSuggestedConfig(
                  recommendedBand: rec['recommendedBand'] as String?,
                  recommendedWifiBand: rec['recommendedWifiBand'] as String?,
                  summary: rec['summary'] as String?,
                ),
        );
      }
    } catch (_) {
      // Fall through to direct dev API key or smart offline fallback.
    }

    // 2) Optional direct Gemini Interactions API REST call for local development.
    if (devApiKey != null && devApiKey!.trim().isNotEmpty) {
      try {
        final systemPrompt =
            'أنت مساعد ذكي لتطبيق مودم نجم. حلل بيانات الراوتر والبرج وأجب باللغة العربية باختصار ووضوح مع خطوات عملية آمنة فقط (بدون أي طرق اختراق أو كسر حماية).';
        final res = await http
            .post(
              Uri.parse('https://generativelanguage.googleapis.com/v1/interactions'),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': devApiKey!.trim(),
              },
              body: jsonEncode({
                'model': 'gemini-4-hydrogen',
                'system_instruction': systemPrompt,
                'input': 'بيانات الشبكة الحالية: ${jsonEncode(telemetryContext)}\n\nسؤال المستخدم: $userQuery',
                if (_lastInteractionId != null)
                  'previous_interaction_id': _lastInteractionId,
              }),
            )
            .timeout(const Duration(seconds: 20));

        if (res.statusCode == 200) {
          final json = jsonDecode(res.body) as Map<String, dynamic>;
          _lastInteractionId = json['id'] as String?;
          final text = _extractOutputText(json);
          return AiChatMessage(
            isUser: false,
            text: text,
            timestamp: DateTime.now(),
            suggestedConfig: _inferSuggestion(tower),
          );
        }
      } catch (_) {}
    }

    // 3) Smart local diagnostic fallback when backend/API key is not configured yet.
    final suggestion = _inferSuggestion(tower);
    return AiChatMessage(
      isUser: false,
      text: 'تحليل مبدئي لحالة مودم نجم (الوضع المحلي — قم بتشغيل خادم Gemini API أو إضافة مفتاح التطوير للحصول على استجابة Gemini 4 Hydrogen الحية):\n'
          '• البرج المتصل: ${tower.cellId} (ضغط البرج: ${tower.congestionLevel} - ${tower.estimatedLoadPercent}%)\n'
          '• جودة الإشارة: RSRP ${tower.rsrp} dBm | SINR ${tower.sinr} dB\n'
          '• التوصية: ${suggestion.summary}',
      timestamp: DateTime.now(),
      suggestedConfig: suggestion,
    );
  }

  String _extractOutputText(Map<String, dynamic> interactionJson) {
    final steps = interactionJson['steps'] as List<dynamic>? ?? [];
    final buffer = StringBuffer();
    for (final step in steps) {
      if (step is Map<String, dynamic> && step['type'] == 'model_output') {
        final content = step['content'] as List<dynamic>? ?? [];
        for (final part in content) {
          if (part is Map<String, dynamic> && part['type'] == 'text') {
            buffer.write(part['text'] ?? '');
          }
        }
      }
    }
    final result = buffer.toString().trim();
    return result.isEmpty ? 'لم يتم استلام نص من Gemini.' : result;
  }

  AiSuggestedConfig _inferSuggestion(CellTowerInfo tower) {
    if (tower.estimatedLoadPercent >= 70) {
      return const AiSuggestedConfig(
        recommendedBand: 'B1 (2100MHz)',
        recommendedWifiBand: '5GHz',
        summary: 'البرج مزدحم حالياً؛ يُنصح بتثبيت تردد B1 أو n78 مع نطاق واي فاي 5GHz لتقليل التداخل.',
      );
    }
    return const AiSuggestedConfig(
      recommendedBand: 'B3 (1800MHz)',
      recommendedWifiBand: 'Dual-Band',
      summary: 'حالة البرج مستقرة؛ الإعداد الموصى به هو B3 + n78 مع Dual-Band لأفضل توازن بين المدى والسرعة.',
    );
  }
}
