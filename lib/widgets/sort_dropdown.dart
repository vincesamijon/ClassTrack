import 'package:flutter/material.dart';

import '../models/student.dart';

class SortDropdown extends StatelessWidget {
  const SortDropdown({super.key, required this.value, required this.onChanged});
  final StudentSort value;
  final ValueChanged<StudentSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<StudentSort>(
      tooltip: 'Choose student sort order',
      padding: EdgeInsets.zero,
      onSelected: onChanged,
      itemBuilder: (context) => const [
        PopupMenuItem(value: StudentSort.surname, child: Text('Surname (A–Z)')),
        PopupMenuItem(
          value: StudentSort.surnameDescending,
          child: Text('Surname (Z–A)'),
        ),
        PopupMenuItem(
          value: StudentSort.id,
          child: Text('Student ID (lowest to highest)'),
        ),
        PopupMenuItem(
          value: StudentSort.idDescending,
          child: Text('Student ID (highest to lowest)'),
        ),
        PopupMenuItem(
          value: StudentSort.yearLevel,
          child: Text('Year level (ascending)'),
        ),
        PopupMenuItem(
          value: StudentSort.yearLevelDescending,
          child: Text('Year level (descending)'),
        ),
      ],
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: Material(
              color: colors.secondaryContainer,
              shape: const CircleBorder(),
              child: Center(
                child: Icon(
                  Icons.swap_vert_rounded,
                  color: colors.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
