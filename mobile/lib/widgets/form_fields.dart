// The question types used in the check-in form.
import 'package:flutter/material.dart';

/// Dropdown list (age, country, purpose…).
class Dropdown extends StatelessWidget {
  const Dropdown({super.key, required this.label, required this.value, required this.items, required this.onChanged});
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [for (final item in items) DropdownMenuItem(value: item, child: Text(item))],
      onChanged: (newValue) => onChanged(newValue!),
    );
  }
}

/// Row of joined buttons where one can be chosen (gender, stress level).
class ButtonChoice extends StatelessWidget {
  const ButtonChoice({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final List<String> options;
  final String? selected; // null until the user picks one
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: [for (final option in options) ButtonSegment(value: option, label: Text(option))],
            selected: selected == null ? {} : {selected!},
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            onSelectionChanged: (set) => onChanged(set.isEmpty ? null : set.first),
          ),
        ),
      ],
    );
  }
}

/// Pill-shaped chips where one can be chosen (the most used app).
class ChipChoice extends StatelessWidget {
  const ChipChoice({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option),
                selected: option == selected,
                showCheckmark: false,
                selectedColor: colors.primary,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: option == selected ? colors.onPrimary : colors.onSurface,
                ),
                shape: const StadiumBorder(),
                onSelected: (_) => onChanged(option),
              ),
          ],
        ),
      ],
    );
  }
}

/// Slider in a card: label and value on top, min / middle / max below, optional tip.
class SliderField extends StatelessWidget {
  const SliderField({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 0,
    this.step = 0.5,
    this.unit = '',
    this.tip,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final double step; // how much one move of the slider changes the value
  final String unit; // e.g. ' h'
  final String? tip;
  final ValueChanged<double> onChanged;

  /// "5.5" for half-hour sliders, "120" for whole numbers.
  String format(double number) => number.toStringAsFixed(step < 1 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant);
    final valueText = '${format(value)}$unit';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(valueText, style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) / step).round(),
              label: valueText,
              onChanged: onChanged,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(format(min), style: muted),
                Text(format((min + max) / 2), style: muted),
                Text(format(max), style: muted),
              ],
            ),
            if (tip != null) ...[
              const SizedBox(height: 6),
              Text(tip!, style: muted),
            ],
          ],
        ),
      ),
    );
  }
}
