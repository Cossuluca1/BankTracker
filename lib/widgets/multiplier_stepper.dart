import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Compact inline "−  3 rate  +" or "−  3  +" integer stepper.
class MultiplierStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final String suffix;
  final ValueChanged<int> onChanged;

  const MultiplierStepper({
    super.key,
    required this.value,
    this.min = 2,
    this.max = 60,
    this.suffix = 'rate',
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const accent = AppColors.fixedAccent;

    return Container(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accent.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepButton(
            icon: Icons.remove_rounded,
            enabled: value > min,
            color: accent,
            tooltip: 'Diminuisci',
            onTap: () => onChanged(value - 1),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 46),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              suffix.isEmpty ? '$value' : '$value $suffix',
              style: MoneyFormatter.tabular(TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: theme.brightness == Brightness.dark
                    ? const Color(0xFFA5B4FC)
                    : accent,
              )),
            ),
          ),
          _stepButton(
            icon: Icons.add_rounded,
            enabled: value < max,
            color: accent,
            tooltip: 'Aumenta',
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required bool enabled,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: enabled ? onTap : null,
      child: Tooltip(
        message: tooltip,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 16,
            color: enabled ? color : color.withValues(alpha: 0.28),
          ),
        ),
      ),
    );
  }
}
