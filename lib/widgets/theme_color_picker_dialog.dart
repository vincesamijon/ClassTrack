import 'package:flutter/material.dart';

class ThemeColorPickerDialog extends StatefulWidget {
  const ThemeColorPickerDialog({super.key, required this.initialColor});

  final Color initialColor;

  @override
  State<ThemeColorPickerDialog> createState() => _ThemeColorPickerDialogState();
}

class _ThemeColorPickerDialogState extends State<ThemeColorPickerDialog> {
  static const _presets = [
    Color(0xff0b6e69),
    Color(0xff2563a6),
    Color(0xff34764a),
    Color(0xffa5414b),
    Color(0xffa55c18),
    Color(0xff7351a6),
    Color(0xffa53d79),
    Color(0xff485b68),
  ];

  late final TextEditingController _hexController;
  late Color _selectedColor;
  bool _validHex = true;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
    _hexController = TextEditingController(text: _hex(widget.initialColor));
  }

  String _hex(Color color) => color
      .toARGB32()
      .toRadixString(16)
      .padLeft(8, '0')
      .substring(2)
      .toUpperCase();

  Color? _colorFromHex(String value) {
    final hex = value.trim().replaceFirst('#', '');
    if (hex.length != 6) return null;
    final parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(0xff000000 | parsed);
  }

  void _selectPreset(Color color) {
    setState(() {
      _selectedColor = color;
      _hexController.text = _hex(color);
      _validHex = true;
    });
  }

  void _updateHex(String value) {
    final color = _colorFromHex(value);
    setState(() {
      _validHex = color != null;
      if (color != null) _selectedColor = color;
    });
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Theme color'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose a color',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in _presets)
                  Tooltip(
                    message: '#${_hex(color)}',
                    child: InkWell(
                      onTap: () => _selectPreset(color),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor.toARGB32() == color.toARGB32()
                                ? scheme.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: _selectedColor.toARGB32() == color.toARGB32()
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 19,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _hexController,
              maxLength: 6,
              onChanged: _updateHex,
              decoration: InputDecoration(
                labelText: 'Custom hex color',
                prefixText: '#',
                counterText: '',
                errorText: _validHex ? null : 'Enter a 6-digit hex color.',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _selectedColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                ),
                const SizedBox(width: 8),
                Text('#${_hex(_selectedColor)}'),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _validHex
              ? () => Navigator.pop(context, _selectedColor)
              : null,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
