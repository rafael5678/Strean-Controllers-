import 'dart:async';
import 'dart:math';

/// Representa una amenaza detectada en tiempo real con más metadatos.
class Threat {
  final String ip;
  final String type;
  final String severity; // LOW, MEDIUM, HIGH, CRITICAL, OMEGA
  final String origin;
  final DateTime timestamp;
  final double damagePerTick;

  Threat({
    required this.ip,
    required this.type,
    required this.severity,
    required this.origin,
    required this.timestamp,
    required this.damagePerTick,
  });
}

/// Estado ultra-complejo de Aegis Sentinel.
class SecuritySystemStatus {
  final double firewallEfficiency;
  final double encryptionStrength;
  final double systemIntegrity;
  final double cpuLoad;
  final double bandwidthUsage; // Nuevo: Uso de banda
  final double threatLevel;    // Nuevo: Nivel de amenaza global (0-100)
  final int activeThreats;
  final bool isRedAlert;
  final bool isRebooting;
  final bool isCountermeasuresActive;

  SecuritySystemStatus({
    required this.firewallEfficiency,
    required this.encryptionStrength,
    required this.systemIntegrity,
    required this.cpuLoad,
    required this.bandwidthUsage,
    required this.threatLevel,
    required this.activeThreats,
    required this.isRedAlert,
    required this.isCountermeasuresActive,
    this.isRebooting = false,
  });

  SecuritySystemStatus copyWith({
    double? firewallEfficiency,
    double? encryptionStrength,
    double? systemIntegrity,
    double? cpuLoad,
    double? bandwidthUsage,
    double? threatLevel,
    int? activeThreats,
    bool? isRedAlert,
    bool? isRebooting,
    bool? isCountermeasuresActive,
  }) {
    return SecuritySystemStatus(
      firewallEfficiency: (firewallEfficiency ?? this.firewallEfficiency).clamp(0.0, 1.0),
      encryptionStrength: (encryptionStrength ?? this.encryptionStrength).clamp(0.0, 1.0),
      systemIntegrity: (systemIntegrity ?? this.systemIntegrity).clamp(0.0, 1.0),
      cpuLoad: (cpuLoad ?? this.cpuLoad).clamp(0.0, 1.0),
      bandwidthUsage: (bandwidthUsage ?? this.bandwidthUsage).clamp(0.0, 1.0),
      threatLevel: (threatLevel ?? this.threatLevel).clamp(0.0, 100.0),
      activeThreats: activeThreats ?? this.activeThreats,
      isRedAlert: isRedAlert ?? this.isRedAlert,
      isRebooting: isRebooting ?? this.isRebooting,
      isCountermeasuresActive: isCountermeasuresActive ?? this.isCountermeasuresActive,
    );
  }
}

/// Controlador Maestro V4: El Caos Controlado.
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
  final List<Threat> _internalThreats = [];

  SecurityStreamController() {
    _resetStatus();
    _startMainLoop();
  }

  void _resetStatus() {
    _currentStatus = SecuritySystemStatus(
      firewallEfficiency: 0.98,
      encryptionStrength: 0.95,
      systemIntegrity: 1.0,
      cpuLoad: 0.1,
      bandwidthUsage: 0.05,
      threatLevel: 0.0,
      activeThreats: 0,
      isRedAlert: false,
      isCountermeasuresActive: false,
    );
    _internalThreats.clear();
  }

  void _startMainLoop() {
    _mainLoop = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (_currentStatus.isRebooting) return;

      // 1. Probabilidad de Ataque escalada por nivel de amenaza
      double attackChance = 0.15 + (_currentStatus.threatLevel / 200);
      if (_random.nextDouble() < attackChance) {
        _generateThreat();
      }

      // 2. Cálculo de Daño Realista
      double totalDamage = 0.0;
      for (var threat in _internalThreats) {
        totalDamage += threat.damagePerTick;
      }

      // El firewall bloquea parte del daño
      double actualDamage = totalDamage * (1.0 - _currentStatus.firewallEfficiency);
      
      // 3. Gestión de Recursos
      double targetCpu = 0.05 + (_internalThreats.length * 0.08);
      double targetBandwidth = 0.02 + (_internalThreats.length * 0.12);

      if (_currentStatus.isCountermeasuresActive) {
        targetCpu += 0.4;
        targetBandwidth += 0.2;
        actualDamage *= 0.5; // Las contramedidas reducen el daño a la mitad mientras purgan
      }

      // 4. Actualización de Estado Progresiva
      _currentStatus = _currentStatus.copyWith(
        systemIntegrity: _currentStatus.systemIntegrity - actualDamage,
        cpuLoad: _currentStatus.cpuLoad + (targetCpu - _currentStatus.cpuLoad) * 0.2,
        bandwidthUsage: _currentStatus.bandwidthUsage + (targetBandwidth - _currentStatus.bandwidthUsage) * 0.2,
        threatLevel: (_internalThreats.length * 10.0).clamp(0.0, 100.0),
        firewallEfficiency: _currentStatus.firewallEfficiency - 0.002,
      );

      // Alerta Roja automática
      if (_currentStatus.threatLevel > 70 || _currentStatus.systemIntegrity < 0.3) {
        if (!_currentStatus.isRedAlert) {
          _currentStatus = _currentStatus.copyWith(isRedAlert: true);
          _addLog("!!! ESTADO CRÍTICO DETECTADO: ACTIVANDO PROTOCOLO OMEGA !!!");
        }
      }

      if (_currentStatus.systemIntegrity <= 0) {
        _triggerSystemReboot();
      } else {
        _statusStreamController.add(_currentStatus);
      }
    });
  }

  void _generateThreat() {
    final types = [
      {"name": "DDoS", "dmg": 0.02, "sev": "HIGH"},
      {"name": "SQLi", "dmg": 0.01, "sev": "MEDIUM"},
      {"name": "ZERO-DAY", "dmg": 0.05, "sev": "CRITICAL"},
      {"name": "RANSOMWARE", "dmg": 0.08, "sev": "OMEGA"},
      {"name": "BRUTE-FORCE", "dmg": 0.01, "sev": "LOW"},
    ];
    
    final selected = types[_random.nextInt(types.length)];
    final newThreat = Threat(
      ip: "${_random.nextInt(255)}.${_random.nextInt(255)}.${_random.nextInt(255)}.X",
      type: selected["name"] as String,
      severity: selected["sev"] as String,
      origin: ["DARK-NET", "VIRTUAL-NODE", "UNKNOWN-PROXY", "SAT-LINK"][_random.nextInt(4)],
      timestamp: DateTime.now(),
      damagePerTick: selected["dmg"] as double,
    );

    _internalThreats.add(newThreat);
    _threatStreamController.add(newThreat);
    _addLog("DETECCIÓN: ${newThreat.type} desde ${newThreat.origin}");
    
    _currentStatus = _currentStatus.copyWith(activeThreats: _internalThreats.length);
  }

  void _triggerSystemReboot() {
    _currentStatus = _currentStatus.copyWith(isRebooting: true, isRedAlert: false, isCountermeasuresActive: false);
    _statusStreamController.add(_currentStatus);
    _addLog("!!! FALLO TOTAL DEL SISTEMA !!! INICIANDO RECARGA DE NÚCLEO...");
    
    Timer(const Duration(seconds: 6), () {
      _resetStatus();
      _statusStreamController.add(_currentStatus);
      _addLog("SISTEMA RESTAURADO. ESCUDOS ACTIVOS.");
    });
  }

  // INTERACCIONES LÉTALES
  void deployCountermeasures() {
    if (_currentStatus.isCountermeasuresActive || _internalThreats.isEmpty) return;
    
    _currentStatus = _currentStatus.copyWith(isCountermeasuresActive: true);
    _statusStreamController.add(_currentStatus);
    _addLog("INICIANDO ELIMINACIÓN SELECTIVA DE AMENAZAS...");
    
    Timer.periodic(const Duration(milliseconds: 800), (t) {
      if (_internalThreats.isNotEmpty) {
        _internalThreats.removeAt(0);
        _currentStatus = _currentStatus.copyWith(
          activeThreats: _internalThreats.length,
          firewallEfficiency: _currentStatus.firewallEfficiency + 0.05,
        );
        _statusStreamController.add(_currentStatus);
      } else {
        _currentStatus = _currentStatus.copyWith(isCountermeasuresActive: false, isRedAlert: false);
        _statusStreamController.add(_currentStatus);
        _addLog("LIMPIEZA COMPLETADA. AMENAZAS 0.");
        t.cancel();
      }
    });
  }

  void rotateEncryptionKeys() {
    _addLog("GENERANDO NUEVAS LLAVES CUÁNTICAS...");
    _currentStatus = _currentStatus.copyWith(
      encryptionStrength: 1.0,
      cpuLoad: _currentStatus.cpuLoad + 0.25,
    );
    _statusStreamController.add(_currentStatus);
  }

  void purgeLogs() {
    _addLog("LOGS ENCRIPTADOS Y ARCHIVADOS.");
  }

  void _addLog(String msg) {
    _accessLogController.add("> $msg");
  }

  void dispose() {
    _mainLoop?.cancel();
    _threatStreamController.close();
    _statusStreamController.close();
    _accessLogController.close();
  }
}
