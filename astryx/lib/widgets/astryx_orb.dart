import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/session.dart';
import '../providers/focus_provider.dart';
import 'orb_painter.dart';

class AstryxOrb extends StatefulWidget {
  const AstryxOrb({super.key});

  @override
  State<AstryxOrb> createState() => _AstryxOrbState();
}

class _AstryxOrbState extends State<AstryxOrb>
    with TickerProviderStateMixin {
  late final AnimationController _breathController;
  late final AnimationController _pulseController;
  late final AnimationController _crackController;
  late final AnimationController _healController;

  late final Animation<double> _breathAnim;
  late final Animation<double> _pulseAnim;

  OrbState _lastState = OrbState.idle;

  @override
  void initState() {
    super.initState();

    // Main breathing — 3.6 second cycle
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);

    _breathAnim = CurvedAnimation(
      parent: _breathController,
      curve: Curves.easeInOut,
    );

    // Subtle pulse — 2.2 second, slightly offset from breath
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseAnim = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    // Crack animation — grows over 1.4 seconds
    _crackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Heal animation — fades over 2.8 seconds
    _healController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  void _handleStateChange(OrbState newState) {
    if (newState == _lastState) return;
    _lastState = newState;

    switch (newState) {
      case OrbState.idle:
        _breathController.duration = const Duration(milliseconds: 3600);
        break;

      case OrbState.running:
        _breathController.duration = const Duration(milliseconds: 3200);
        break;

      case OrbState.paused:
        _breathController.duration = const Duration(milliseconds: 4800);
        break;

      case OrbState.failed:
        _crackController.reset();
        _crackController.forward();
        _breathController.stop();
        break;

      case OrbState.recovering:
        _healController.reset();
        _healController.forward().then((_) {
          _breathController.repeat(reverse: true);
        });
        break;
    }
  }

  @override
  void dispose() {
    _breathController.dispose();
    _pulseController.dispose();
    _crackController.dispose();
    _healController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FocusProvider>(
      builder: (context, fp, _) {
        _handleStateChange(fp.orbState);

        return AnimatedBuilder(
          animation: Listenable.merge([
            _breathAnim,
            _pulseAnim,
            _crackController,
            _healController,
          ]),
          builder: (context, _) {
            return SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(
                painter: OrbPainter(
                  breathValue:    _breathAnim.value,
                  pulseValue:     _pulseAnim.value,
                  crackProgress:  _crackController.value,
                  healProgress:   _healController.value,
                  state:          fp.orbState,
                  isWitch:        fp.isWitch,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
