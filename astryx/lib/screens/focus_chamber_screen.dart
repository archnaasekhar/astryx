import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/session.dart';
import '../providers/focus_provider.dart';
import '../theme/astryx_theme.dart';
import '../widgets/astryx_orb.dart';

class FocusChamberScreen extends StatelessWidget {
  const FocusChamberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FocusProvider>(
      builder: (context, fp, _) {
        final isWitch = fp.isWitch;
        final bg = isWitch ? WitchPalette.background : WizardPalette.background;
        final bgAlt = isWitch ? WitchPalette.backgroundAlt : WizardPalette.backgroundAlt;
        final textMuted = isWitch ? WitchPalette.textMuted : WizardPalette.textMuted;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: Column(
              children: [
                // ── Top bar ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'ASTRYX',
                        style: AstryxTheme.titleStyle(isWitch: isWitch),
                      ),
                      Text(
                        fp.tier.label,
                        style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Mode chips ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _ModeChip(
                        label: 'BASE',
                        selected: !isWitch,
                        isWitch: isWitch,
                        onTap: () => fp.setMode(FocusMode.base),
                      ),
                      const SizedBox(width: 10),
                      _ModeChip(
                        label: 'DEEP',
                        selected: isWitch,
                        isWitch: isWitch,
                        onTap: () => fp.setMode(FocusMode.deep),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Stats row ───────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatCell(label: 'XP', value: fp.totalXp.toString(), isWitch: isWitch),
                      _StatCell(label: 'MANA', value: fp.mana.toString(), isWitch: isWitch),
                      _StatCell(label: 'STREAK', value: fp.streak.toString(), isWitch: isWitch),
                      _StatCell(label: 'CASTS', value: fp.sessions.toString(), isWitch: isWitch),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Subtle divider
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  color: isWitch
                      ? WitchPalette.divider
                      : WizardPalette.divider,
                ),

                // ── Orb + timer ─────────────────────────────
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AstryxOrb(),

                      const SizedBox(height: 28),

                      // Timer
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: Text(
                          fp.formattedRemaining,
                          key: ValueKey(fp.formattedRemaining),
                          style: AstryxTheme.timerStyle(isWitch: isWitch),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // State label
                      Text(
                        _stateLabel(fp.orbState, isWitch),
                        style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10),
                      ),
                    ],
                  ),
                ),

                // ── Action area ─────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        bg.withAlpha(0),
                        bgAlt.withAlpha(200),
                      ],
                    ),
                  ),
                  child: _buildActions(context, fp, isWitch, textMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _stateLabel(OrbState s, bool isWitch) {
    switch (s) {
      case OrbState.idle:       return isWitch ? 'AWAITING RITUAL' : 'READY TO CAST';
      case OrbState.running:    return isWitch ? 'SPELL IN MOTION' : 'FOCUS FLOWING';
      case OrbState.paused:     return 'SUSPENDED';
      case OrbState.failed:     return 'SPELL FRACTURED';
      case OrbState.recovering: return 'MENDING';
    }
  }

  Widget _buildActions(
      BuildContext context, FocusProvider fp, bool isWitch, Color textMuted) {
    switch (fp.orbState) {
      case OrbState.idle:
        return _CastButton(isWitch: isWitch, onTap: fp.castSpell);

      case OrbState.running:
        return Row(
          children: [
            Expanded(
              child: _SubtleButton(
                label: 'PAUSE',
                isWitch: isWitch,
                onTap: fp.pauseSpell,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SubtleButton(
                label: 'ABANDON',
                isWitch: isWitch,
                danger: true,
                onTap: () => _confirmAbandon(context, fp),
              ),
            ),
          ],
        );

      case OrbState.paused:
        return Row(
          children: [
            Expanded(
              child: _SubtleButton(
                label: 'RESUME',
                isWitch: isWitch,
                onTap: fp.resumeSpell,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SubtleButton(
                label: 'ABANDON',
                isWitch: isWitch,
                danger: true,
                onTap: fp.abandonSpell,
              ),
            ),
          ],
        );

      case OrbState.failed:
      case OrbState.recovering:
        return Center(
          child: Text(
            fp.orbState == OrbState.recovering ? 'restoring...' : 'fragmenting...',
            style: AstryxTheme.labelStyle(isWitch: isWitch, size: 11),
          ),
        );
    }
  }

  void _confirmAbandon(BuildContext context, FocusProvider fp) {
    showDialog(
      context: context,
      builder: (ctx) => _AbandonDialog(fp: fp, isWitch: fp.isWitch),
    );
  }
}

// ─── Mode Chip ────────────────────────────────────────────────────────────────

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isWitch;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.isWitch,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isWitch ? WitchPalette.accent : WizardPalette.accent;
    final border = isWitch ? WitchPalette.chipBorder : WizardPalette.chipBorder;
    final textSecondary = isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? accent.withAlpha(180) : border,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(4),
          color: selected ? accent.withAlpha(20) : Colors.transparent,
        ),
        child: Text(
          label,
          style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10).copyWith(
            color: selected ? accent : textSecondary,
          ),
        ),
      ),
    );
  }
}

// ─── Stat Cell ────────────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final bool isWitch;

  const _StatCell({
    required this.label,
    required this.value,
    required this.isWitch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AstryxTheme.statValueStyle(isWitch: isWitch)),
        const SizedBox(height: 2),
        Text(label, style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9)),
      ],
    );
  }
}

// ─── Cast Button ──────────────────────────────────────────────────────────────

class _CastButton extends StatefulWidget {
  final bool isWitch;
  final VoidCallback onTap;

  const _CastButton({required this.isWitch, required this.onTap});

  @override
  State<_CastButton> createState() => _CastButtonState();
}

class _CastButtonState extends State<_CastButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.isWitch ? WitchPalette.accent : WizardPalette.accent;

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _ctrl.forward();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _ctrl.reverse();
      },
      child: ScaleTransition(
        scale: _scale,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: accent.withAlpha(_pressed ? 255 : 180),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(4),
              color: accent.withAlpha(_pressed ? 35 : 18),
            ),
            child: Text(
              'CAST SPELL',
              style: AstryxTheme.labelStyle(isWitch: widget.isWitch, size: 12)
                  .copyWith(color: accent, letterSpacing: 3.5),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Subtle Button ────────────────────────────────────────────────────────────

class _SubtleButton extends StatelessWidget {
  final String label;
  final bool isWitch;
  final bool danger;
  final VoidCallback onTap;

  const _SubtleButton({
    required this.label,
    required this.isWitch,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = danger
        ? const Color(0xFF7A3030)
        : (isWitch ? WitchPalette.textMuted : WizardPalette.textMuted);
    final Color textColor = danger
        ? const Color(0xFFB06060)
        : (isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: color.withAlpha(80), width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            label,
            style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10)
                .copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}

// ─── Abandon Dialog ───────────────────────────────────────────────────────────

class _AbandonDialog extends StatelessWidget {
  final FocusProvider fp;
  final bool isWitch;

  const _AbandonDialog({required this.fp, required this.isWitch});

  @override
  Widget build(BuildContext context) {
    final bg = isWitch ? WitchPalette.surface : WizardPalette.surface;
    final textPrimary = isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary;
    final textSecondary = isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary;

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: (isWitch ? WitchPalette.chipBorder : WizardPalette.chipBorder),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ABANDON SPELL',
              style: AstryxTheme.labelStyle(isWitch: isWitch, size: 11),
            ),
            const SizedBox(height: 12),
            Text(
              'The spell will fracture. No energy is preserved.',
              style: TextStyle(
                color: textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isWitch
                              ? WitchPalette.chipBorder
                              : WizardPalette.chipBorder,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text(
                          'CONTINUE',
                          style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10)
                              .copyWith(color: textPrimary),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      fp.abandonSpell();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF7A3030).withAlpha(100),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                        color: const Color(0xFF7A3030).withAlpha(25),
                      ),
                      child: Center(
                        child: Text(
                          'ABANDON',
                          style: AstryxTheme.labelStyle(isWitch: isWitch, size: 10)
                              .copyWith(color: const Color(0xFFB06060)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
