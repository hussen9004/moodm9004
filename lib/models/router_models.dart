/// Data models for Najm Modem (مودم نجم) router, cell tower, devices, and AI state.

class RouterCredentials {
  final String routerIp;
  final String username;
  final String password;
  final bool demoMode;

  const RouterCredentials({
    required this.routerIp,
    required this.username,
    required this.password,
    this.demoMode = false,
  });
}

class RouterStatus {
  final String modelName;
  final String firmwareVersion;
  final String wanIp;
  final String networkMode; // e.g. 5G SA / 4G+ LTE-A
  final String wifiSsid;
  final String wifiBand; // 2.4GHz / 5GHz / Dual-Band
  final int signalBars; // 1..5
  final int uptimeSeconds;
  final bool isConnected;

  const RouterStatus({
    required this.modelName,
    required this.firmwareVersion,
    required this.wanIp,
    required this.networkMode,
    required this.wifiSsid,
    required this.wifiBand,
    required this.signalBars,
    required this.uptimeSeconds,
    required this.isConnected,
  });

  RouterStatus copyWith({
    String? wifiSsid,
    String? wifiBand,
    int? signalBars,
    bool? isConnected,
  }) {
    return RouterStatus(
      modelName: modelName,
      firmwareVersion: firmwareVersion,
      wanIp: wanIp,
      networkMode: networkMode,
      wifiSsid: wifiSsid ?? this.wifiSsid,
      wifiBand: wifiBand ?? this.wifiBand,
      signalBars: signalBars ?? this.signalBars,
      uptimeSeconds: uptimeSeconds,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

class CellTowerInfo {
  final String cellId;
  final String pci;
  final String earfcn;
  final String operatorName;
  final int rsrp; // dBm (e.g. -85)
  final int rsrq; // dB (e.g. -9)
  final int sinr; // dB (e.g. 14)
  final List<String> activeBands;
  final List<String> supportedBands;
  final String congestionLevel; // منخفض / متوسط / مرتفع
  final int estimatedLoadPercent;

  const CellTowerInfo({
    required this.cellId,
    required this.pci,
    required this.earfcn,
    required this.operatorName,
    required this.rsrp,
    required this.rsrq,
    required this.sinr,
    required this.activeBands,
    required this.supportedBands,
    required this.congestionLevel,
    required this.estimatedLoadPercent,
  });

  CellTowerInfo copyWith({
    List<String>? activeBands,
    String? congestionLevel,
    int? estimatedLoadPercent,
  }) {
    return CellTowerInfo(
      cellId: cellId,
      pci: pci,
      earfcn: earfcn,
      operatorName: operatorName,
      rsrp: rsrp,
      rsrq: rsrq,
      sinr: sinr,
      activeBands: activeBands ?? this.activeBands,
      supportedBands: supportedBands,
      congestionLevel: congestionLevel ?? this.congestionLevel,
      estimatedLoadPercent: estimatedLoadPercent ?? this.estimatedLoadPercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'cellId': cellId,
        'pci': pci,
        'earfcn': earfcn,
        'operatorName': operatorName,
        'rsrp': rsrp,
        'rsrq': rsrq,
        'sinr': sinr,
        'activeBands': activeBands,
        'supportedBands': supportedBands,
        'congestionLevel': congestionLevel,
        'estimatedLoadPercent': estimatedLoadPercent,
      };
}

class ConnectedDevice {
  final String id;
  final String name;
  final String deviceType; // هاتف، لابتوب، تلفاز ذكي...
  final String ipAddress;
  final String macAddress;
  final String connectionInterface; // Wi-Fi 5GHz, Wi-Fi 2.4GHz, LAN
  final int signalDbm;
  final double currentMbps;

  const ConnectedDevice({
    required this.id,
    required this.name,
    required this.deviceType,
    required this.ipAddress,
    required this.macAddress,
    required this.connectionInterface,
    required this.signalDbm,
    required this.currentMbps,
  });
}

class SpeedTestResult {
  final int pingMs;
  final int jitterMs;
  final double downloadMbps;
  final double uploadMbps;
  final DateTime testedAt;

  const SpeedTestResult({
    required this.pingMs,
    required this.jitterMs,
    required this.downloadMbps,
    required this.uploadMbps,
    required this.testedAt,
  });
}

class AiSuggestedConfig {
  final String? recommendedBand;
  final String? recommendedWifiBand;
  final String? summary;

  const AiSuggestedConfig({
    this.recommendedBand,
    this.recommendedWifiBand,
    this.summary,
  });
}

class AiChatMessage {
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final AiSuggestedConfig? suggestedConfig;

  const AiChatMessage({
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.suggestedConfig,
  });
}
