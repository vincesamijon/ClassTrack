import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/student.dart';
import '../services/student_service.dart';
import '../widgets/animated_route.dart';
import '../widgets/year_level_style.dart';

class EditStudentScreen extends StatefulWidget {
  const EditStudentScreen({super.key, required this.subjectId, required this.student});

  final String subjectId;
  final Student student;

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _address;
  late final TextEditingController _email;
  late final TextEditingController _contact;
  late final AnimationController _entrance;

  String? _yearLevel;
  bool _loading = false;
  String? _error;

  static const _levels = ['1st Year', '2nd Year', '3rd Year', '4th Year'];
  static final _namePattern = RegExp(r'^[A-Za-z]+(?:[ -][A-Za-z]+)*$');
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phonePattern = RegExp(r'^09\d{9}$');

  @override
  void initState() {
    super.initState();
    final student = widget.student;
    _name = TextEditingController(text: student.name);
    _age = TextEditingController(text: '${student.age}');
    _address = TextEditingController(text: student.address);
    _email = TextEditingController(text: student.email);
    _contact = TextEditingController(text: student.contactNumber);
    _yearLevel = student.yearLevel;
    _entrance = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
  }

  String? _nameValidator(String? value) => value == null || !_namePattern.hasMatch(value.trim()) ? 'Use letters and spaces only.' : null;

  String? _ageValidator(String? value) {
    final age = int.tryParse(value ?? '');
    return age == null || age < 15 || age > 100 ? 'Enter an age from 15 to 100.' : null;
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'This field is required.' : null;
  String? _emailValidator(String? value) => value == null || !_emailPattern.hasMatch(value.trim()) ? 'Enter a valid email address.' : null;
  String? _phoneValidator(String? value) => value == null || !_phonePattern.hasMatch(value.trim()) ? 'Enter an 11-digit PH mobile number starting with 09.' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final updated = await StudentService().updateStudent(
        id: widget.student.id,
        name: _name.text,
        age: int.parse(_age.text),
        address: _address.text,
        yearLevel: _yearLevel!,
        email: _email.text,
        contactNumber: _contact.text,
      );
      if (mounted) Navigator.pop(context, updated);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _name.dispose();
    _age.dispose();
    _address.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numeric = [FilteringTextInputFormatter.digitsOnly];
    return Scaffold(
      appBar: AppBar(title: const Text('Edit student'), scrolledUnderElevation: 0),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            StaggeredEntrance(
              animation: _entrance,
              delay: 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: theme.colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(22)),
                child: Row(children: [
                  Icon(Icons.edit_note_rounded, size: 38, color: theme.colorScheme.onSecondaryContainer),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Update student profile', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${widget.student.studentId} will remain unchanged.'),
                  ])),
                ]),
              ),
            ),
            const SizedBox(height: 22),
            StaggeredEntrance(animation: _entrance, delay: 0.15, child: Text('Personal information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            const SizedBox(height: 12),
            StaggeredEntrance(animation: _entrance, delay: 0.22, child: TextFormField(controller: _name, textCapitalization: TextCapitalization.words, validator: _nameValidator, decoration: const InputDecoration(labelText: 'Full name *', prefixIcon: Icon(Icons.badge_outlined)))),
            const SizedBox(height: 14),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.3,
              child: Row(children: [
                Expanded(child: TextFormField(controller: _age, keyboardType: TextInputType.number, inputFormatters: numeric, validator: _ageValidator, decoration: const InputDecoration(labelText: 'Age *', prefixIcon: Icon(Icons.cake_outlined)))),
                const SizedBox(width: 12),
                Expanded(child: DropdownButtonFormField<String>(
                  initialValue: _yearLevel,
                  validator: (value) => value == null ? 'Select year.' : null,
                  decoration: InputDecoration(labelText: 'Year level *', prefixIcon: Icon(Icons.school_outlined, color: yearLevelColor(_yearLevel ?? ''))),
                  items: _levels.map((level) { final color = yearLevelColor(level); return DropdownMenuItem(value: level, child: Row(children: [Icon(Icons.circle, size: 11, color: color), const SizedBox(width: 8), Text(level)])); }).toList(),
                  onChanged: (value) => setState(() => _yearLevel = value),
                )),
              ]),
            ),
            const SizedBox(height: 14),
            StaggeredEntrance(animation: _entrance, delay: 0.38, child: TextFormField(controller: _address, validator: _required, maxLines: 2, decoration: const InputDecoration(labelText: 'Address *', prefixIcon: Icon(Icons.location_on_outlined)))),
            const SizedBox(height: 22),
            StaggeredEntrance(animation: _entrance, delay: 0.46, child: Text('Contact information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            const SizedBox(height: 12),
            StaggeredEntrance(animation: _entrance, delay: 0.54, child: TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, validator: _emailValidator, decoration: const InputDecoration(labelText: 'Email address *', prefixIcon: Icon(Icons.email_outlined)))),
            const SizedBox(height: 14),
            StaggeredEntrance(animation: _entrance, delay: 0.62, child: TextFormField(controller: _contact, keyboardType: TextInputType.phone, inputFormatters: numeric, validator: _phoneValidator, decoration: const InputDecoration(labelText: 'Contact number *', hintText: '09XXXXXXXXX', prefixIcon: Icon(Icons.phone_outlined)))),
            if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: TextStyle(color: theme.colorScheme.error))],
            const SizedBox(height: 28),
            StaggeredEntrance(animation: _entrance, delay: 0.7, child: SizedBox(height: 52, child: FilledButton.icon(onPressed: _loading ? null : _save, icon: _loading ? const SizedBox.shrink() : const Icon(Icons.check_rounded), label: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save changes')))),
          ],
        ),
      ),
    );
  }
}
