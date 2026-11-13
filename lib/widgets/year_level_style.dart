import 'package:flutter/material.dart';

Color yearLevelColor(String yearLevel) {
  switch (yearLevel) {
    case '1st Year':
      return const Color(0xff2e9f68);
    case '2nd Year':
      return const Color(0xff3f7edb);
    case '3rd Year':
      return const Color(0xffd39a16);
    case '4th Year':
      return const Color(0xffd65353);
    default:
      return Colors.grey;
  }
}

class YearLevelChip extends StatelessWidget {
  const YearLevelChip({super.key, required this.yearLevel});

  final String yearLevel;

  @override
  Widget build(BuildContext context) {
    final color = yearLevelColor(yearLevel);
    return Chip(
      label: Text(yearLevel),
      labelStyle: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: color.withValues(alpha: 0.13),
      side: BorderSide(color: color.withValues(alpha: 0.28)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}
