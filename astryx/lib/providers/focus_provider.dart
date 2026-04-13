import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/session.dart';

class FocusProvider extends ChangeNotifier {
  // ── Mode ──────────────────────────────────────────────────
  FocusMode _mode = FocusMode.base;
  FocusMode get mode => _mode;

  bool get isWitch => _mode == FocusMode.deep;

  void setMode(FocusMode m) {
    if (_orbState == OrbState.running) return; // lock during session
    _mode = m;
    notifyListeners();
  }

  // ── Timer ─────────────────────────────────────────────────
  // Default: 25 min for Base, 50 min for Deep
  int get defaultDuration => _mode == FocusMode.base ? 25 * 60 : 50 * 60;

  int _remainingSeconds = 25 * 60;
  int get remainingSeconds => _remainingSeconds;

  Timer? _ticker;

  // ── Orb state ─────────────────────────────────────────────
  OrbState _orbState = OrbState.idle;
  OrbState get orbState => _orbState;

  // ── Progression ───────────────────────────────────────────
  int _wizardXp = 0;
  int _witchXp  = 0;
  int _mana     = 0;
  int _streak   = 0;
  int _sessions = 0;

  int get wizardXp  => _wizardXp;
  int get witchXp   => _witchXp;
  int get totalXp   => _wizardXp + _witchXp;
  int get mana      => _mana;
  int get streak    => _streak;
  int get sessions  => _sessions;

  Tier get tier => TierLabel.fromXp(totalXp);

  // Sessions history
  List<SessionRecord> _history = [];
  List<SessionRecord> get history => List.unmodifiable(_history);

  int get totalFocusSeconds =>
      _history.fold(0, (s, r) => s + r.durationSeconds);

  // ── Init ──────────────────────────────────────────────────
  FocusProvider() {
    _loadState();
  }

  void _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _wizardXp = prefs.getInt('wizardXp') ?? 0;
    _witchXp  = prefs.getInt('witchXp')  ?? 0;
    _mana     = prefs.getInt('mana')     ?? 0;
    _streak   = prefs.getInt('streak')   ?? 0;
    _sessions = prefs.getInt('sessions') ?? 0;

    final raw = prefs.getStringList('history') ?? [];
    _history = raw
        .map((s) => SessionRecord.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();

    _remainingSeconds = defaultDuration;
    notifyListeners();
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wizardXp', _wizardXp);
    await prefs.setInt('witchXp',  _witchXp);
    await prefs.setInt('mana',     _mana);
    await prefs.setInt('streak',   _streak);
    await prefs.setInt('sessions', _sessions);
    final raw = _history.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList('history', raw);
  }

  // ── Actions ───────────────────────────────────────────────
  void castSpell() {
    if (_orbState == OrbState.running) return;
    _remainingSeconds = defaultDuration;
    _orbState = OrbState.running;
    _startTicker();
    notifyListeners();
  }

  void pauseSpell() {
    if (_orbState != OrbState.running) return;
    _ticker?.cancel();
    _orbState = OrbState.paused;
    notifyListeners();
  }

  void resumeSpell() {
    if (_orbState != OrbState.paused) return;
    _orbState = OrbState.running;
    _startTicker();
    notifyListeners();
  }

  void abandonSpell() {
    _ticker?.cancel();
    _orbState = OrbState.failed;
    notifyListeners();

    // recover after 3 seconds
    Future.delayed(const Duration(milliseconds: 200), () {
      _orbState = OrbState.recovering;
      notifyListeners();
    });
    Future.delayed(const Duration(seconds: 3), () {
      _orbState = OrbState.idle;
      _remainingSeconds = defaultDuration;
      notifyListeners();
    });
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) {
        _completeSession();
      } else {
        _remainingSeconds--;
        notifyListeners();
      }
    });
  }

  void _completeSession() {
    _ticker?.cancel();
    final elapsed = defaultDuration - _remainingSeconds;

    int wXp, tXp, manaGain;
    if (_mode == FocusMode.base) {
      wXp     = (elapsed / 60 * 10).round();
      tXp     = (elapsed / 60 * 2).round();
      manaGain = (elapsed / 60 * 5).round();
    } else {
      wXp     = (elapsed / 60 * 2).round();
      tXp     = (elapsed / 60 * 15).round();
      manaGain = (elapsed / 60 * 8).round();
    }

    _wizardXp += wXp;
    _witchXp  += tXp;
    _mana     += manaGain;
    _sessions++;
    _streak++;

    _history.insert(0, SessionRecord(
      mode: _mode,
      durationSeconds: elapsed,
      wizardXp: wXp,
      witchXp: tXp,
      mana: manaGain,
      timestamp: DateTime.now(),
    ));

    _orbState = OrbState.idle;
    _remainingSeconds = defaultDuration;
    _saveState();
    notifyListeners();
  }

  String get formattedRemaining {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get formattedTotalFocus {
    final h = totalFocusSeconds ~/ 3600;
    final m = (totalFocusSeconds % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
