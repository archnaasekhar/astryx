# ASTRYX

> A ritual-based focus system. Time = energy. Focus sessions = spells.

---

## Overview

Astryx is a minimal, immersive focus app built in Flutter. It operates in two modes:

- **Base Focus (Wizard)** — calm, warm gold, dreamy
- **Deep Focus (Witch)** — intense, deep purple, near-black

The central orb is a living, breathing entity. It responds to your focus state.

---

## Setup

### Requirements

- Flutter SDK `>=3.0.0`
- Dart `>=3.0.0`

### Install

```bash
cd astryx
flutter pub get
flutter run
```

### Dependencies

- `provider: ^6.1.1` — state management
- `shared_preferences: ^2.2.2` — persistence
- `google_fonts: ^6.1.0` — Cinzel (title) + Jost (body)

---

## Architecture

```
lib/
├── main.dart                    # Entry point, MaterialApp + Provider setup
├── models/
│   └── session.dart             # FocusMode, OrbState, Tier, SessionRecord
├── providers/
│   └── focus_provider.dart      # Core state: timer, XP, history, persistence
├── theme/
│   └── astryx_theme.dart        # WizardPalette, WitchPalette, text styles
├── widgets/
│   ├── orb_painter.dart         # CustomPainter: mist orb, breathing, cracks
│   ├── astryx_orb.dart          # AnimatedWidget wrapping OrbPainter
│   └── astryx_shell.dart        # Bottom nav shell (Chamber / Archive)
└── screens/
    ├── focus_chamber_screen.dart # Main focus screen
    └── archive_screen.dart       # Stats + session history
```

---

## Orb States

| State       | Behavior                                           |
|-------------|---------------------------------------------------|
| `idle`      | Slow calm breathing (3.6s), low glow              |
| `running`   | Slightly stronger breath (3.2s), subtle pulse     |
| `paused`    | Very slow breath (4.8s), reduced glow             |
| `failed`    | Breath stops, organic cracks grow from center     |
| `recovering`| Cracks fade over 2.8s, breath returns             |

---

## Progression

| Tier     | Total XP        |
|----------|-----------------|
| Orb      | 0–499           |
| Stars    | 500–1999        |
| Planets  | 2000–5999       |
| Galaxy   | 6000–14999      |
| Universe | 15000+          |

XP gains per minute:
- **Base Focus**: 10 Wizard XP + 2 Witch XP + 5 Mana
- **Deep Focus**: 2 Wizard XP + 15 Witch XP + 8 Mana

---

## Design Principles

- No external animation libraries — only `AnimationController`
- No Material UI defaults — all components custom-styled
- `CustomPainter` for the orb — mist, glow, cracks all painted manually
- Theme switches automatically with mode — no toggle
- Generous empty space, intentional asymmetry

---

## Fonts

- **ASTRYX title**: Cinzel (ancient, slightly mystical)
- **All other text**: Jost (clean, modern, minimal)

---

## Notes

The crack system uses a seeded `math.Random(42)` for deterministic, organic-looking fractures — always the same shape but feeling hand-drawn rather than algorithmic.

The orb's breathing and pulse use two separate `AnimationController`s with slightly different durations (3.6s breath, 2.2s pulse) so they never sync perfectly — creating an organic, living feel.
