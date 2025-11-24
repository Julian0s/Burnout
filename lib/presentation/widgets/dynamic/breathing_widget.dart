import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class BreathingWidget extends ConsumerStatefulWidget {
  final Map<String, dynamic>? params;
  final VoidCallback? onComplete;

  const BreathingWidget({
    super.key,
    this.params,
    this.onComplete,
  });

  @override
  ConsumerState<BreathingWidget> createState() => _BreathingWidgetState();
}

class _BreathingWidgetState extends ConsumerState<BreathingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  int _currentRound = 0;
  int _totalRounds = AppConstants.defaultBreathingRounds;
  String _currentPhase = 'ready';
  bool _isRunning = false;

  int _inhaleDuration = AppConstants.defaultInhaleDuration;
  int _holdDuration = AppConstants.defaultHoldDuration;
  int _exhaleDuration = AppConstants.defaultExhaleDuration;

  @override
  void initState() {
    super.initState();

    // Parse parameters
    if (widget.params != null) {
      _inhaleDuration = widget.params!['inhale'] ?? _inhaleDuration;
      _holdDuration = widget.params!['hold'] ?? _holdDuration;
      _exhaleDuration = widget.params!['exhale'] ?? _exhaleDuration;
      _totalRounds = widget.params!['rounds'] ?? _totalRounds;
    }

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _inhaleDuration),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startBreathingExercise() async {
    setState(() {
      _isRunning = true;
      _currentRound = 0;
    });

    for (int i = 0; i < _totalRounds; i++) {
      _currentRound = i + 1;
      await _performBreathingCycle();
      if (!_isRunning) break;
    }

    if (_isRunning) {
      setState(() {
        _currentPhase = 'complete';
        _isRunning = false;
      });
      widget.onComplete?.call();
    }
  }

  Future<void> _performBreathingCycle() async {
    if (!_isRunning) return;

    // Inhale
    setState(() => _currentPhase = 'inhale');
    _controller.duration = Duration(seconds: _inhaleDuration);
    await _controller.forward();

    if (!_isRunning) return;

    // Hold
    setState(() => _currentPhase = 'hold');
    await Future.delayed(Duration(seconds: _holdDuration));

    if (!_isRunning) return;

    // Exhale
    setState(() => _currentPhase = 'exhale');
    _controller.duration = Duration(seconds: _exhaleDuration);
    await _controller.reverse();

    if (!_isRunning) return;

    // Brief pause
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _stopExercise() {
    setState(() {
      _isRunning = false;
      _currentPhase = 'ready';
      _currentRound = 0;
    });
    _controller.stop();
    _controller.reset();
  }

  String _getPhaseText(AppLocalizations l10n) {
    switch (_currentPhase) {
      case 'inhale':
        return l10n.breathingInhale;
      case 'hold':
        return l10n.breathingHold;
      case 'exhale':
        return l10n.breathingExhale;
      case 'complete':
        return l10n.breathingComplete;
      default:
        return l10n.breathingTitle;
    }
  }

  Color _getPhaseColor() {
    switch (_currentPhase) {
      case 'inhale':
        return AppTheme.secondaryLight;
      case 'hold':
        return AppTheme.accentLight;
      case 'exhale':
        return AppTheme.primaryLight;
      case 'complete':
        return AppTheme.moodVeryGood;
      default:
        return AppTheme.primaryLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              l10n.breathingTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _getPhaseColor().withOpacity(0.3),
                        _getPhaseColor().withOpacity(0.1),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _getPhaseColor().withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _getPhaseColor(),
                      ),
                      child: Center(
                        child: Text(
                          _getPhaseText(l10n),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            if (_isRunning)
              Text(
                l10n.breathingRound(_currentRound, _totalRounds),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            const SizedBox(height: 16),
            if (!_isRunning && _currentPhase != 'complete')
              ElevatedButton(
                onPressed: _startBreathingExercise,
                child: Text(l10n.breathingStart),
              )
            else if (_isRunning)
              ElevatedButton(
                onPressed: _stopExercise,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                ),
                child: Text(l10n.cancel),
              ),
          ],
        ),
      ),
    );
  }
}
