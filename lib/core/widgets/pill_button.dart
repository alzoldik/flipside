import 'package:flutter/material.dart';

/// A round button, filled with ink or white with an outline.
class PillButton extends StatelessWidget {
  const PillButton(
    this.label, {
    super.key,
    required this.onTap,
    this.filled = true,
    this.busy = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  /// Shows a spinner, and ignores taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = filled ? scheme.onPrimary : scheme.primary;
    return Semantics(
      button: true,
      child: Material(
        color: filled ? scheme.primary : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(color: scheme.primary, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: SizedBox(
            height: 50,
            child: Center(
              child: busy
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: color,
                      ),
                    )
                  : Text(
                      label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
