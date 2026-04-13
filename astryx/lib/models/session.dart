enum FocusMode { base, deep }
enum OrbState { idle, running, paused, failed, recovering }

enum Tier {
  orb,
  stars,
  planets,
  galaxy,
  universe,
}

extension TierLabel on Tier {
  String get label {
    switch (this) {
      case Tier.orb:      return 'ORB';
      case Tier.stars:    return 'STARS';
      case Tier.planets:  return 'PLANETS';
      case Tier.galaxy:   return 'GALAXY';
      case Tier.universe: return 'UNIVERSE';
    }
  }

  static Tier fromXp(int xp) {
    if (xp < 500)   return Tier.orb;
    if (xp < 2000)  return Tier.stars;
    if (xp < 6000)  return Tier.planets;
    if (xp < 15000) return Tier.galaxy;
    return Tier.universe;
  }
}

class SessionRecord {
  final FocusMode mode;
  final int durationSeconds;
  final int wizardXp;
  final int witchXp;
  final int mana;
  final DateTime timestamp;

  SessionRecord({
    required this.mode,
    required this.durationSeconds,
    required this.wizardXp,
    required this.witchXp,
    required this.mana,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'mode': mode.index,
    'durationSeconds': durationSeconds,
    'wizardXp': wizardXp,
    'witchXp': witchXp,
    'mana': mana,
    'timestamp': timestamp.toIso8601String(),
  };

  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
    mode: FocusMode.values[j['mode'] as int],
    durationSeconds: j['durationSeconds'] as int,
    wizardXp: j['wizardXp'] as int,
    witchXp: j['witchXp'] as int,
    mana: j['mana'] as int,
    timestamp: DateTime.parse(j['timestamp'] as String),
  );
}
