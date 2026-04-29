import 'dart:async';
import 'dart:math';

/// Representa una amenaza detectada en tiempo real.
class Threat {
  final String ip;
  final String type;
  final String severity; // LOW, MEDIUM, HIGH, CRITICAL
  final String origin;
  final DateTime timestamp;

  Threat({
    required this.ip,
    required this.type,
    required this.severity,
    required this.origin,
    required this.timestamp,
  });
}

/// Estado complejo de integridad del sistema de seguridad.
class SecuritySystemStatus {
  final double firewallEfficiency;
  final double encryptionStrength;
  final double systemIntegrity; // 0.0 a 1.0 (Salud del sistema)
  final double cpuLoad;        // 0.0 a 1.0 (Carga de trabajo)
  final int activeThreats;
  final bool isRedAlert;
  final bool isRebooting;

  SecuritySystemStatus({
    required this.firewallEfficiency,
    required this.encryptionStrength,
    required this.systemIntegrity,
    required this.cpuLoad,
    required this.activeThreats,
    required this.isRedAlert,
    this.isRebooting = false,
  });

  SecuritySystemStatus copyWith({
    double? firewallEfficiency,
    double? encryptionStrength,
    double? systemIntegrity,
    double? cpuLoad,
    int? activeThreats,
    bool? isRedAlert,
    bool? isRebooting,
  }) {
    return SecuritySystemStatus(
      firewallEfficiency: (firewallEfficiency ?? this.firewallEfficiency).clamp(0.0, 1.0),
      encryptionStrength: (encryptionStrength ?? this.encryptionStrength).clamp(0.0, 1.0),
      systemIntegrity: (systemIntegrity ?? this.systemIntegrity).clamp(0.0, 1.0),
      cpuLoad: (cpuLoad ?? this.cpuLoad).clamp(0.0, 1.0),
      activeThreats: activeThreats ?? this.activeThreats,
      isRedAlert: isRedAlert ?? this.isRedAlert,
      isRebooting: isRebooting ?? this.isRebooting,
    );
  }
}

/// Controlador Maestro de Aegis Sentinel: Lógica Progresiva y Realista.
class SecurityStreamController {
  final _threatStreamController = StreamController<Threat>.broadcast();
  final _statusStreamController = StreamController<SecuritySystemStatus>.broadcast();
  final _accessLogController = StreamController<String>.broadcast();

  Stream<Threat> get threatStream => _threatStreamController.stream;
  Stream<SecuritySystemStatus> get statusStream => _statusStreamController.stream;
  Stream<String> get accessLogStream => _accessLogController.stream;

  late SecuritySystemStatus _currentStatus;
  Timer? _mainLoop;
  final Random _random = Random();
  bool _countermeasuresActive = false;

  SecurityStreamController() {
    _resetStatus();
    _startMainLoop();
  }

  void _resetStatus() {
    _currentStatus = SecuritySystemStatus(
      firewallEfficiency: 0.95,
      encryptionStrength: 0.90,
      systemIntegrity: 1.0,
      cpuLoad: 0.15,
      activeThreats: 0,
      isRedAlert: false,
    );
  }

  void _startMainLoop() {
    _mainLoop = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (_currentStatus.isRebooting) return;

      // 1. Lógica de Amenazas
      if (_random.nextDouble() < (0.2 + (1.0 - _currentStatus.firewallEfficiency) * 0.5)) {
        _generateThreat();
      }

      // 2. Degradación por Amenazas Activas
      double integrityLoss = _currentStatus.activeThreats * 0.01;
      double cpuIncrease = _currentStatus.activeThreats * 0.05;
      
      if (_countermeasuresActive) {
        cpuIncrease += 0.3; // Las contramedidas consumen mucha CPU
        integrityLoss -= 0.02; // Pero ayudan a recuperar integridad
      }

      // 3. Actualizar Estado
      _currentStatus = _currentStatus.copyWith(
        systemIntegrity: _currentStatus.systemIntegrity - integrityLoss,
        cpuLoad: (0.1 + cpuIncrease).clamp(0.0, 1.0),
        firewallEfficiency: _currentStatus.firewallEfficiency - 0.005,
      );

      // 4. Verificación de Fallo Crítico
      if (_currentStatus.systemIntegrity <= 0) {
        _triggerSystemReboot();
      } else {
        _statusStreamController.add(_currentStatus);
      }
    });
  }

  void _generateThreat() {
    final types = ["DDoS", "SQLi", "BRUTE-FORCE", "EXPLOIT", "ROOTKIT"];
    final severities = ["LOW", "MEDIUM", "HIGH", "CRITICAL"];
    final origins = ["UNKNOWN", "PROXY-V6", "TOR-NODE", "DEEP-WEB"];
    
    final newThreat = Threat(
      ip: "${_random.nextInt(255)}.${_random.nextInt(255)}.X.X",
      type: types[_random.nextInt(types.length)],
      severity: severities[_random.nextInt(severities.length)],
      origin: origins[_random.nextInt(origins.length)],
      timestamp: DateTime.now(),
    );

    _threatStreamController.add(newThreat);
    
    if (newThreat.severity == "CRITICAL" || newThreat.severity == "HIGH") {
      _currentStatus = _currentStatus.copyWith(isRedAlert: true);
      _addLog("!!! ALERTA DE ALTA PRIORIDAD: ${newThreat.type} !!!");
    }

    _currentStatus = _currentStatus.copyWith(
      activeThreats: _currentStatus.activeThreats + 1,
    );
  }

  void _triggerSystemReboot() {
    _currentStatus = _currentStatus.copyWith(isRebooting: true, isRedAlert: false);
    _statusStreamController.add(_currentStatus);
    _addLog("SISTEMA COMPROMETIDO. REINICIANDO NÚCLEO...");
    
    Timer(const Duration(seconds: 5), () {
      _resetStatus();
      _statusStreamController.add(_currentStatus);
      _addLog("SISTEMA RESTAURADO. INTEGRIDAD AL 100%.");
    });
  }

  // Comandos Reales
  void deployCountermeasures() {
    if (_countermeasuresActive) return;
    
    _countermeasuresActive = true;
    _addLog("INICIANDO PROTOCOLO DE PURGA...");
    
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (_currentStatus.activeThreats > 0) {
        _currentStatus = _currentStatus.copyWith(
          activeThreats: _currentStatus.activeThreats - 1,
          firewallEfficiency: _currentStatus.firewallEfficiency + 0.1,
        );
        _statusStreamController.add(_currentStatus);
      } else {
        _countermeasuresActive = false;
        _currentStatus = _currentStatus.copyWith(isRedAlert: false);
        _addLog("CONTRAMEDIDAS FINALIZADAS. AMENAZAS NEUTRALIZADAS.");
        t.cancel();
      }
    });
  }

  void rotateEncryptionKeys() {
    _addLog("ROTANDO LLAVES... CARGA DE CPU EN AUMENTO.");
    _currentStatus = _currentStatus.copyWith(
      encryptionStrength: 1.0,
      cpuLoad: _currentStatus.cpuLoad + 0.2,
    );
    _statusStreamController.add(_currentStatus);
  }

  void purgeLogs() {
    _addLog("VACIANDO BUFFER DE MEMORIA...");
  }

  void _addLog(String msg) {
    _accessLogController.add(msg);
  }

  void dispose() {
    _mainLoop?.cancel();
    _threatStreamController.close();
    _statusStreamController.close();
    _accessLogController.close();
  }
}
