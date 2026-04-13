import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/focus_provider.dart';
import '../screens/focus_chamber_screen.dart';
import '../screens/archive_screen.dart';
import '../theme/astryx_theme.dart';

class AstryxShell extends StatefulWidget {
  const AstryxShell({super.key});

  @override
  State<AstryxShell> createState() => _AstryxShellState();
}

class _AstryxShellState extends State<AstryxShell> {
  int _index = 0;

  static const _screens = [
    FocusChamberScreen(),
    ArchiveScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<FocusProvider>(
      builder: (context, fp, _) {
        final isWitch = fp.isWitch;
        final bg = isWitch ? WitchPalette.background : WizardPalette.background;
        final divider = isWitch ? WitchPalette.divider : WizardPalette.divider;
        final accent = isWitch ? WitchPalette.accent : WizardPalette.accent;
        final textSecondary = isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary;

        return Scaffold(
          backgroundColor: bg,
          body: IndexedStack(
            index: _index,
            children: _screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: bg,
              border: Border(top: BorderSide(color: divider, width: 1)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    _NavItem(
                      label: 'CHAMBER',
                      selected: _index == 0,
                      accent: accent,
                      textSecondary: textSecondary,
                      isWitch: isWitch,
                      onTap: () => setState(() => _index = 0),
                    ),
                    _NavItem(
                      label: 'ARCHIVE',
                      selected: _index == 1,
                      accent: accent,
                      textSecondary: textSecondary,
                      isWitch: isWitch,
                      onTap: () => setState(() => _index = 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color textSecondary;
  final bool isWitch;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.selected,
    required this.accent,
    required this.textSecondary,
    required this.isWitch,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 1.5,
                width: selected ? 20 : 0,
                color: accent,
                margin: const EdgeInsets.only(bottom: 5),
              ),
              Text(
                label,
                style: AstryxTheme.labelStyle(isWitch: isWitch, size: 9).copyWith(
                  color: selected ? accent : textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
