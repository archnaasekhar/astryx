import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/session.dart';
import '../providers/focus_provider.dart';
import '../theme/astryx_theme.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FocusProvider>(
      builder: (context, fp, _) {
        final isWitch = fp.isWitch;
        final bg = isWitch ? WitchPalette.background : WizardPalette.background;
        final divider = isWitch ? WitchPalette.divider : WizardPalette.divider;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // ── Header ────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ARCHIVE',
                          style: AstryxTheme.titleStyle(isWitch: isWitch),
                        ),
                        const SizedBox(height: 28),

                        // ── Summary stats ────────────────
                        Row(
                          children: [
                            Expanded(
                              child: _BigStat(
                                label: 'FOCUS TIME',
                                value: fp.formattedTotalFocus,
                                isWitch: isWitch,
                              ),
                            ),
                            Expanded(
                              child: _BigStat(
                                label: 'TOTAL XP',
                                value: fp.totalXp.toString(),
                                isWitch: isWitch,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _BigStat(
                                label: 'MANA',
                                value: fp.mana.toString(),
                                isWitch: isWitch,
                              ),
                            ),
                            Expanded(
                              child: _BigStat(
                                label: 'STREAK',
                                value: '${fp.streak} days',
                                isWitch: isWitch,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _BigStat(
                          label: 'SESSIONS',
                          value: fp.sessions.toString(),
                          isWitch: isWitch,
                        ),

                        const SizedBox(height: 8),

                        // Energy split
                        _EnergyBar(
                          wizardXp: fp.wizardXp,
                          witchXp: fp.witchXp,
                          isWitch: isWitch,
                        ),

                        const SizedBox(height: 28),
                        Container(height: 1, color: divider),
                        const SizedBox(height: 20),

                        Text(
                          'SESSION HISTORY',
                          style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── History list ──────────────────────────
                fp.history.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Text(
                              'no sessions yet\ncast your first spell',
                              textAlign: TextAlign.center,
                              style: AstryxTheme.labelStyle(
                                      isWitch: isWitch, size: 11)
                                  .copyWith(height: 2),
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final s = fp.history[i];
                            return _SessionTile(
                              session: s,
                              index: i,
                              isWitch: isWitch,
                            );
                          },
                          childCount: fp.history.length,
                        ),
                      ),

                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Big Stat ─────────────────────────────────────────────────────────────────

class _BigStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isWitch;

  const _BigStat({
    required this.label,
    required this.value,
    required this.isWitch,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isWitch ? WitchPalette.surfaceAlt : WizardPalette.surfaceAlt;
    final border = isWitch ? WitchPalette.chipBorder : WizardPalette.chipBorder;

    return Container(
      margin: const EdgeInsets.only(right: 8, bottom: 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: border, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.jost(
              fontSize: 22,
              fontWeight: FontWeight.w200,
              color: isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9)),
        ],
      ),
    );
  }
}

// ─── Energy Bar ───────────────────────────────────────────────────────────────

class _EnergyBar extends StatelessWidget {
  final int wizardXp;
  final int witchXp;
  final bool isWitch;

  const _EnergyBar({
    required this.wizardXp,
    required this.witchXp,
    required this.isWitch,
  });

  @override
  Widget build(BuildContext context) {
    final total = wizardXp + witchXp;
    final wizFrac = total == 0 ? 0.5 : wizardXp / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'ENERGY SPLIT',
          style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 3,
            child: Row(
              children: [
                Expanded(
                  flex: (wizFrac * 100).round(),
                  child: Container(color: WizardPalette.orbGlow.withAlpha(160)),
                ),
                Expanded(
                  flex: 100 - (wizFrac * 100).round(),
                  child: Container(color: WitchPalette.orbGlow.withAlpha(160)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'wizard $wizardXp',
              style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9)
                  .copyWith(color: WizardPalette.orbGlow.withAlpha(160)),
            ),
            Text(
              'witch $witchXp',
              style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9)
                  .copyWith(color: WitchPalette.orbGlow.withAlpha(160)),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Session Tile ─────────────────────────────────────────────────────────────

class _SessionTile extends StatelessWidget {
  final SessionRecord session;
  final int index;
  final bool isWitch;

  const _SessionTile({
    required this.session,
    required this.index,
    required this.isWitch,
  });

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m == 0) return '${s}s';
    if (s == 0) return '${m}m';
    return '${m}m ${s}s';
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'today';
    if (diff.inDays == 1) return 'yesterday';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final divider = isWitch ? WitchPalette.divider : WizardPalette.divider;
    final textPrimary = isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary;
    final textSecondary = isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary;
    final modeColor = session.mode == FocusMode.deep
        ? WitchPalette.orbGlow.withAlpha(160)
        : WizardPalette.orbGlow.withAlpha(160);

    final xpGained = session.wizardXp + session.witchXp;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: divider, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Mode dot
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: modeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),

          // Duration
          Text(
            _formatDuration(session.durationSeconds),
            style: GoogleFonts.jost(
              fontSize: 15,
              fontWeight: FontWeight.w300,
              color: textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 10),

          Text(
            session.mode == FocusMode.deep ? 'DEEP' : 'BASE',
            style: AstryxTheme.labelStyle(isWitch: isWitch, size: 8)
                .copyWith(color: modeColor),
          ),

          const Spacer(),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+$xpGained xp',
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                _formatTimestamp(session.timestamp),
                style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
