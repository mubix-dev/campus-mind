import 'package:flutter/material.dart';

import '../models.dart';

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
  final String? selected;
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
  final double step;
  final String unit;
  final String? tip;
  final ValueChanged<double> onChanged;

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
                Expanded(
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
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
            if (tip != null) ...[const SizedBox(height: 6), Text(tip!, style: muted)],
          ],
        ),
      ),
    );
  }
}

class PersonalDetailsFields extends StatelessWidget {
  const PersonalDetailsFields({super.key, required this.details, required this.onChanged});
  final PersonalDetails details;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Dropdown(
          label: 'Age',
          value: '${details.age}',
          items: CheckInOptions.ages,
          onChanged: (value) {
            details.age = int.parse(value);
            onChanged();
          },
        ),
        const SizedBox(height: 18),
        ButtonChoice(
          label: 'Gender',
          options: CheckInOptions.genders,
          selected: details.gender,
          onChanged: (value) {
            details.gender = value;
            onChanged();
          },
        ),
        const SizedBox(height: 18),
        Dropdown(
          label: 'Country',
          value: details.country,
          items: CheckInOptions.countries,
          onChanged: (value) {
            details.country = value;
            onChanged();
          },
        ),
      ],
    );
  }
}

class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller, this.enabled = true});
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email', hintText: 'you@email.com'),
      validator: (value) => value!.contains('@') ? null : 'Enter a valid email',
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hint,
    this.validator,
    this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: hidden,
      onChanged: widget.onChanged,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        suffixIcon: IconButton(
          icon: Icon(hidden ? Icons.visibility_off : Icons.visibility, size: 20),
          onPressed: () => setState(() => hidden = !hidden),
        ),
      ),
    );
  }
}

class CodeField extends StatelessWidget {
  const CodeField({super.key, required this.controller, this.onSubmitted});
  final TextEditingController controller;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      maxLength: 6,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w700),
      decoration: const InputDecoration(labelText: 'Code', counterText: ''),
      onSubmitted: onSubmitted,
    );
  }
}
