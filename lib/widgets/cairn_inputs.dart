import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';

/// Labeled text field matching the Cairn input styling.
class CairnTextField extends StatefulWidget {
  const CairnTextField({
    super.key,
    this.label,
    required this.controller,
    this.hintText,
    this.helperText,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
  });

  final String? label;
  final TextEditingController controller;
  final String? hintText;
  final String? helperText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  State<CairnTextField> createState() => _CairnTextFieldState();
}

class _CairnTextFieldState extends State<CairnTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: CairnTypography.label(color: CairnColors.textSecondary),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: widget.controller,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          style: CairnTypography.bodyLarge(color: CairnColors.textPrimary),
          cursorColor: CairnColors.primary,
          decoration: InputDecoration(
            hintText: widget.hintText,
            suffixIcon: widget.obscureText
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: CairnColors.textSecondary,
                    ),
                  )
                : null,
          ),
        ),
        if (widget.helperText != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.helperText!,
            style: CairnTypography.label(color: CairnColors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// Rounded search bar matching `06-teams.png`.
class CairnSearchField extends StatelessWidget {
  const CairnSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: CairnTypography.bodyLarge(color: CairnColors.textPrimary),
      cursorColor: CairnColors.primary,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: CairnColors.textSecondary,
          size: 20,
        ),
      ),
    );
  }
}

/// Checkbox row matching the consent checkbox on `02-signup.png`.
class CairnCheckboxRow extends StatelessWidget {
  const CairnCheckboxRow({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: value ? CairnColors.primary : CairnColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: value ? CairnColors.primary : CairnColors.border,
              ),
            ),
            child: value
                ? const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: CairnColors.onPrimary,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: CairnTypography.body(color: CairnColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill segmented toggle (`Free | Cairn Plus`, `Dark | Light`).
class CairnSegmentedControl extends StatelessWidget {
  const CairnSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CairnColors.surface,
        borderRadius: BorderRadius.circular(CairnRadius.input),
        border: Border.all(color: CairnColors.border, width: 1),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final selected = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? CairnColors.surfaceElevated
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  options[i],
                  style: CairnTypography.subtitle(
                    color: selected
                        ? CairnColors.textPrimary
                        : CairnColors.textSecondary,
                  ).copyWith(fontSize: 14.5),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Custom toggle switch matching `23-settings.png`.
class CairnSwitch extends StatelessWidget {
  const CairnSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? CairnColors.primary : CairnColors.surfaceElevated,
          borderRadius: BorderRadius.circular(CairnRadius.pill),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? Colors.white : CairnColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable filter/track/time pill chip (`04-interests.png`, `06-teams.png`, `08-create.png`, `17-mentors.png`, `18-booking.png`).
class CairnSelectChip extends StatelessWidget {
  const CairnSelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheckWhenSelected = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheckWhenSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CairnRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? CairnColors.emeraldTintBg : CairnColors.surface,
          borderRadius: BorderRadius.circular(CairnRadius.pill),
          border: Border.all(
            color: selected ? CairnColors.primary : CairnColors.border,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected && showCheckWhenSelected) ...[
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: CairnColors.primary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: CairnTypography.bodyLarge(
                color: selected ? CairnColors.primary : CairnColors.textPrimary,
              ).copyWith(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Minus / Plus square stepper button used for Team Size on `08-create.png`.
class CairnStepperButton extends StatelessWidget {
  const CairnStepperButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: CairnColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CairnColors.border, width: 1),
        ),
        child: Icon(icon, size: 18, color: CairnColors.textPrimary),
      ),
    );
  }
}
