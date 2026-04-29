import 'package:flutter/material.dart';
import 'bio_data_controller.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:math' as math;

void main() {
  runApp(const AegisSentinelApp());
}

class AegisSentinelApp extends StatelessWidget {
  const AegisSentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AEGIS SENTINEL',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),
      home: const SOCDashboard(),
    );
  }
}

class SOCDashboard extends StatefulWidget {
  const SOCDashboard({super.key});

  @override
  State<SOCDashboard> createState() => _SOCDashboardState();
}

class _SOCDashboardState extends State<SOCDashboard> {
  final SecurityStreamController _controller = SecurityStreamController();
  final List<Threat> _threatHistory = [];
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    // Escuchar el stream de amenazas para mantener un historial local para la lista
    _controller.threatStream.listen((threat) {
      setState(() {
        _threatHistory.insert(0, threat);
        if (_threatHistory.length > 20) _threatHistory.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SecuritySystemStatus>(
      stream: _controller.statusStream,
      builder: (context, snapshot) {
        final status = snapshot.data ?? SecuritySystemStatus(
          firewallEfficiency: 1.0,
          encryptionStrength: 1.0,
          systemIntegrity: 1.0,
          cpuLoad: 0.1,
          bandwidthUsage: 0.05,
          threatLevel: 0.0,
          activeThreats: 0,
          isRedAlert: false,
          isCountermeasuresActive: false,
        );

        if (status.isRebooting) {
          return const RebootScreen();
        }

        final themeColor = status.isRedAlert ? Colors.redAccent : Colors.cyanAccent;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              if (status.isRedAlert) const RedAlertOverlay(),
              const Positioned.fill(child: SecurityGrid()),
              const LaserScanner(),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      _buildHeader(status, themeColor),
                      const SizedBox(height: 25),
                      _buildTopStats(status, themeColor),
                      const SizedBox(height: 25),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(flex: 3, child: _buildThreatPanel(themeColor)),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 2, 
                              child: Column(
                                children: [
                                  _buildDataPulse(themeColor),
                                  const SizedBox(height: 20),
                                  Expanded(child: _buildLogPanel(themeColor)),
                                ],
                              )
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      _buildIntegrityBar(status, themeColor),
                      const SizedBox(height: 25),
                      _buildControlCenter(themeColor, status.isCountermeasuresActive),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataPulse(Color color) {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: WaveformVisualizer(color: color),
    );
  }

  Widget _buildControlCenter(Color color, bool isActive) {
    return Row(
      children: [
        _buildControlButton(
          isActive ? "PROCESANDO..." : "DESPLEGAR CONTRAMEDIDAS", 
          isActive ? Icons.sync : Icons.shield, 
          isActive ? Colors.orangeAccent : color, 
          isActive ? () {} : _controller.deployCountermeasures
        ),
        const SizedBox(width: 10),
        _buildControlButton("ROTAR LLAVES", Icons.vpn_key, color, _controller.rotateEncryptionKeys),
        const SizedBox(width: 10),
        _buildControlButton("PURGAR LOGS", Icons.delete_sweep, color, _controller.purgeLogs),
      ],
    );
  }

  Widget _buildIntegrityBar(SecuritySystemStatus status, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("NÚCLEO DE INTEGRIDAD", style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
            Text("${(status.systemIntegrity * 100).toInt()}%", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: status.systemIntegrity,
            backgroundColor: color.withOpacity(0.1),
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(SecuritySystemStatus status, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "AEGIS SENTINEL v4.0",
              style: TextStyle(
                color: color,
                letterSpacing: 5,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              status.isRedAlert ? "ESTADO: ¡INTRUSIÓN DETECTADA!" : "ESTADO: SISTEMA PROTEGIDO",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status.isRedAlert ? "LEVEL: CRITICAL" : "LEVEL: SECURE",
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildTopStats(SecuritySystemStatus status, Color color) {
    return Row(
      children: [
        _buildStatCard("FIREWALL", "${(status.firewallEfficiency * 100).toInt()}%", color),
        const SizedBox(width: 10),
        _buildStatCard("BANDWIDTH", "${(status.bandwidthUsage * 100).toInt()}%", status.bandwidthUsage > 0.7 ? Colors.orange : color),
        const SizedBox(width: 10),
        _buildStatCard("THREAT LEVEL", "${status.threatLevel.toInt()}", status.threatLevel > 70 ? Colors.red : color),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          border: Border(left: BorderSide(color: color, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildThreatPanel(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("DETECCIÓN DE AMENAZAS EN TIEMPO REAL", style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.2)),
              color: Colors.black.withOpacity(0.5),
            ),
            child: ListView.builder(
              itemCount: _threatHistory.length,
              itemBuilder: (context, index) {
                final threat = _threatHistory[index];
                final threatColor = threat.severity == "CRITICAL" ? Colors.red : 
                                  threat.severity == "HIGH" ? Colors.orange : Colors.yellow;
                
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: color.withOpacity(0.1))),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.gpp_bad, color: threatColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${threat.type} FROM ${threat.origin}", 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text("IP: ${threat.ip} | SEVERITY: ${threat.severity}", 
                                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
                          ],
                        ),
                      ),
                      Text(threat.timestamp.toString().substring(11, 19), 
                          style: TextStyle(color: color, fontSize: 10)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogPanel(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("SYSTEM ACCESS LOGS", style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF050505),
              border: Border.all(color: color.withOpacity(0.1)),
            ),
            child: StreamBuilder<String>(
              stream: _controller.accessLogStream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  _logs.insert(0, snapshot.data!);
                  if (_logs.length > 30) _logs.removeLast();
                }
                return ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Text(
                        _logs[index],
                        style: TextStyle(
                          color: _logs[index].contains("!!!") ? Colors.redAccent : color.withOpacity(0.7),
                          fontSize: 9,
                          fontFamily: 'Courier',
                          shadows: [
                            Shadow(color: color.withOpacity(0.3), blurRadius: 2),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return Expanded(
      child: MaterialButton(
        onPressed: onPressed,
        color: color.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: color),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class SecurityGrid extends StatelessWidget {
  const SecurityGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GridPainter(),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey.withOpacity(0.05)
      ..strokeWidth = 0.5;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RedAlertOverlay extends StatefulWidget {
  const RedAlertOverlay({super.key});

  @override
  State<RedAlertOverlay> createState() => _RedAlertOverlayState();
}

class _RedAlertOverlayState extends State<RedAlertOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.0, end: 0.2).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.red.withOpacity(_animation.value * 2), width: 10),
            color: Colors.red.withOpacity(_animation.value),
          ),
        );
      },
    );
  }
}

class LaserScanner extends StatefulWidget {
  const LaserScanner({super.key});

  @override
  State<LaserScanner> createState() => _LaserScannerState();
}

class _LaserScannerState extends State<LaserScanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          top: MediaQuery.of(context).size.height * _animation.value,
          left: 0,
          right: 0,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.cyanAccent.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class RebootScreen extends StatelessWidget {
  const RebootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const SecurityGrid(),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.sync_problem, color: Colors.red, size: 80),
                const SizedBox(height: 20),
                const Text(
                  "CRITICAL SYSTEM FAILURE",
                  style: TextStyle(color: Colors.red, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4),
                ),
                const SizedBox(height: 10),
                const Text(
                  "REBOOTING AEGIS CORE...",
                  style: TextStyle(color: Colors.white, fontFamily: 'Courier'),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    color: Colors.red,
                    backgroundColor: Colors.red.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WaveformVisualizer extends StatefulWidget {
  final Color color;
  const WaveformVisualizer({super.key, required this.color});

  @override
  State<WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<WaveformVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: WaveformPainter(color: widget.color, animationValue: _controller.value),
        );
      },
    );
  }
}

class WaveformPainter extends CustomPainter {
  final Color color;
  final double animationValue;

  WaveformPainter({required this.color, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    final midY = size.height / 2;
    
    for (double x = 0; x < size.width; x++) {
      final y = midY + math.sin((x / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * (size.height / 3);
      if (x == 0) path.moveTo(x, y);
      else path.lineTo(x, y);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
