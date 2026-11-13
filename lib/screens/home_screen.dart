import 'package:flutter/material.dart';

import '../models/subject.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';
import '../widgets/animated_route.dart';
import '../widgets/course_schedule_picker.dart';
import '../widgets/sign_out_dialog.dart';
import '../widgets/theme_color_picker_dialog.dart';
import '../widgets/theme_mode_scope.dart';
import '../widgets/workspace_palette.dart';
import 'add_subject_screen.dart';
import 'edit_subject_screen.dart';
import 'subject_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Subject>> _subjects;

  @override
  void initState() {
    super.initState();
    _subjects = SubjectService().listSubjects();
  }

  Future<void> _addSubject() async {
    final subject = await Navigator.push<Subject>(
      context,
      AnimatedPageRoute(builder: (_) => const AddSubjectScreen()),
    );
    if (subject != null && mounted) {
      final currentSubjects = await _subjects;
      if (!mounted) return;
      setState(() {
        _subjects = Future.value(
          [...currentSubjects, subject]..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
        );
      });
    }
  }

  Future<void> _signOut() => AuthService().signOut();

  Future<void> _confirmSignOut() async {
    final confirmed = await showSignOutDialog(context, onSignOut: _signOut);
    if (confirmed && mounted) setState(() {});
  }

  Future<void> _chooseThemeColor(ThemeModeScope themeMode) async {
    final color = await showDialog<Color>(
      context: context,
      builder: (_) => ThemeColorPickerDialog(initialColor: themeMode.seedColor),
    );
    if (color != null) themeMode.onSeedColorChanged(color);
  }

  Future<void> _editSubject(Subject subject) async {
    final updatedSubject = await Navigator.push<Subject>(
      context,
      AnimatedPageRoute(builder: (_) => EditSubjectScreen(subject: subject)),
    );
    if (updatedSubject == null || !mounted) return;
    final currentSubjects = await _subjects;
    if (!mounted) return;
    setState(() {
      _subjects = Future.value(
        currentSubjects
            .map((item) => item.id == updatedSubject.id ? updatedSubject : item)
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      );
    });
  }

  Future<void> _deleteSubject(Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text(
          'This will permanently delete "${subject.name}" and all students inside it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await SubjectService().deleteSubject(subject.id);
      final currentSubjects = await _subjects;
      if (!mounted) return;
      setState(() {
        _subjects = Future.value(
          currentSubjects.where((item) => item.id != subject.id).toList(),
        );
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete course: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final nickname = user?.userMetadata?['preferred_nickname'] as String?;
    final fullName = user?.userMetadata?['full_name']?.toString().trim();
    final themeMode = ThemeModeScope.of(context);
    final palette = WorkspacePalette(themeMode.seedColor);
    return Scaffold(
      backgroundColor: palette.backgroundDeep,
      appBar: AppBar(
        backgroundColor: palette.backgroundDeep.withValues(alpha: 0.9),
        foregroundColor: const Color(0xffeffbff),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [palette.accent, palette.accentDeep],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.accentBright),
                boxShadow: [
                  BoxShadow(
                    color: palette.accentBright.withValues(alpha: 0.4),
                    blurRadius: 16,
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: const Icon(Icons.school_rounded, size: 26),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ClassTrack',
                  style: TextStyle(fontWeight: FontWeight.w700, height: 1.1),
                ),
                SizedBox(height: 3),
                Text(
                  'Instructor Portal',
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 13,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            offset: const Offset(0, 48),
            popUpAnimationStyle: const AnimationStyle(
              duration: Duration(milliseconds: 220),
              reverseDuration: Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
            onSelected: (action) {
              if (action == 'sign_out') _confirmSignOut();
              if (action == 'theme_color') _chooseThemeColor(themeMode);
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: SizedBox(
                  width: 230,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.person_outline,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              fullName?.isNotEmpty == true
                                  ? fullName!
                                  : 'Instructor account',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'theme_color',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Theme color'),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'sign_out',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout_rounded),
                  title: Text('Sign out'),
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [palette.accent, palette.surface],
                  ),
                  border: Border.all(color: palette.outline),
                  boxShadow: [
                    BoxShadow(
                      color: palette.accentBright.withValues(alpha: 0.28),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 24,
                  color: Color(0xffe6ffff),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSubject,
        icon: const Icon(Icons.add),
        label: const Text('Add course'),
        backgroundColor: palette.accent,
        foregroundColor: const Color(0xfff3ffff),
        elevation: 12,
        shape: const StadiumBorder(),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _WorkspaceAuroraPainter(palette)),
          ),
          SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = (constraints.maxWidth * 0.06)
                    .clamp(16.0, 32.0)
                    .toDouble();
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      children: [
                        _AccountBanner(
                          email: user?.email,
                          nickname: nickname?.trim().isNotEmpty == true
                              ? nickname!.trim()
                              : null,
                          fullName: fullName,
                          horizontalPadding: horizontalPadding,
                          palette: palette,
                        ),
                        Expanded(
                          child: FutureBuilder<List<Subject>>(
                            future: _subjects,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    color: palette.accentBright,
                                  ),
                                );
                              }
                              if (snapshot.hasError) {
                                return _ErrorMessage(
                                  message: snapshot.error.toString(),
                                  onRetry: () => setState(
                                    () => _subjects = SubjectService()
                                        .listSubjects(),
                                  ),
                                );
                              }
                              final subjects = snapshot.data ?? [];
                              if (subjects.isEmpty) {
                                return _EmptyCourses(
                                  onAdd: _addSubject,
                                  palette: palette,
                                );
                              }
                              return RefreshIndicator(
                                color: palette.accentBright,
                                onRefresh: () async => setState(
                                  () => _subjects = SubjectService()
                                      .listSubjects(),
                                ),
                                child: ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    18,
                                    horizontalPadding,
                                    112,
                                  ),
                                  itemCount: subjects.length + 1,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    if (index == 0) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: Text(
                                                'Your courses',
                                                style: TextStyle(
                                                  color: Color(0xffeffbff),
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: -0.3,
                                                ),
                                              ),
                                            ),
                                            _CourseCount(
                                              count: subjects.length,
                                              palette: palette,
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    final subject = subjects[index - 1];
                                    return _SubjectCard(
                                      index: index - 1,
                                      subject: subject,
                                      onEdit: _editSubject,
                                      onDelete: _deleteSubject,
                                      palette: palette,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountBanner extends StatelessWidget {
  const _AccountBanner({
    required this.email,
    required this.nickname,
    required this.fullName,
    required this.horizontalPadding,
    required this.palette,
  });

  final String? email;
  final String? nickname;
  final String? fullName;
  final double horizontalPadding;
  final WorkspacePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(horizontalPadding, 14, horizontalPadding, 0),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding.clamp(18.0, 28.0),
        vertical: 17,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: palette.outline.withValues(alpha: 0.78),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.accentBright.withValues(alpha: 0.32),
            blurRadius: 24,
            spreadRadius: -10,
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.accent.withValues(alpha: 0.62),
            palette.surfaceMid.withValues(alpha: 0.55),
            palette.backgroundDeep.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [palette.accentBright, palette.surface],
              ),
              border: Border.all(color: palette.accentBright, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: palette.accentBright.withValues(alpha: 0.45),
                  blurRadius: 18,
                ),
              ],
            ),
            child: const Icon(
              Icons.school_rounded,
              size: 32,
              color: Color(0xffeaffff),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good to see you,',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xfff0fcff),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  nickname != null
                      ? 'Teacher $nickname'
                      : (fullName?.isNotEmpty == true
                            ? fullName!
                            : 'Instructor'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.accentBright,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  email ?? 'Instructor account',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: palette.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseCount extends StatelessWidget {
  const _CourseCount({required this.count, required this.palette});

  final int count;
  final WorkspacePalette palette;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: palette.outline.withValues(alpha: 0.65)),
      color: palette.surfaceMid.withValues(alpha: 0.62),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 9, color: palette.accentBright),
        const SizedBox(width: 8),
        Text(
          '$count ${count == 1 ? 'course' : 'courses'}',
          style: TextStyle(color: palette.muted, fontSize: 14),
        ),
      ],
    ),
  );
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.index,
    required this.subject,
    required this.onEdit,
    required this.onDelete,
    required this.palette,
  });
  final int index;
  final Subject subject;
  final ValueChanged<Subject> onEdit;
  final ValueChanged<Subject> onDelete;
  final WorkspacePalette palette;

  @override
  Widget build(BuildContext context) {
    final scheduleLabel = CourseSchedulePicker.formatSchedule(
      context,
      schedule: subject.weeklySchedule,
    );
    final hasSchedule = scheduleLabel.isNotEmpty;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 350 + (index * 70)),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: child,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: palette.outline.withValues(alpha: 0.72),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.accentBright.withValues(alpha: 0.28),
              blurRadius: 20,
              spreadRadius: -10,
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.accent.withValues(alpha: 0.52),
              palette.surfaceMid.withValues(alpha: 0.5),
              palette.backgroundDeep.withValues(alpha: 0.72),
            ],
          ),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.accentBright, palette.accentDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: palette.accentBright),
              boxShadow: [
                BoxShadow(
                  color: palette.accentBright.withValues(alpha: 0.35),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Icon(
              _courseIcon(index),
              color: const Color(0xffe9ffff),
              size: 26,
            ),
          ),
          title: Text(
            subject.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xfff0fbff),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subject.code != null && subject.code!.isNotEmpty)
                  Text(subject.code!, style: TextStyle(color: palette.muted))
                else if (!hasSchedule)
                  Text(
                    'Course workspace',
                    style: TextStyle(color: palette.muted),
                  ),
                if (hasSchedule)
                  Padding(
                    padding: EdgeInsets.only(
                      top: subject.code == null || subject.code!.isEmpty
                          ? 0
                          : 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            scheduleLabel,
                            style: TextStyle(color: palette.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            tooltip: 'Course actions',
            iconColor: palette.muted,
            onSelected: (action) {
              if (action == 'edit') onEdit(subject);
              if (action == 'delete') onDelete(subject);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit course')),
              PopupMenuItem(value: 'delete', child: Text('Delete course')),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            AnimatedPageRoute(
              builder: (_) => SubjectDetailScreen(subject: subject),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _courseIcon(int index) {
  const icons = [
    Icons.code_rounded,
    Icons.menu_book_rounded,
    Icons.laptop_chromebook_rounded,
    Icons.science_outlined,
  ];
  return icons[index % icons.length];
}

class _WorkspaceAuroraPainter extends CustomPainter {
  const _WorkspaceAuroraPainter(this.palette);

  final WorkspacePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.background,
            palette.backgroundDeep,
            palette.background,
          ],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      size.width * 0.36,
      Paint()
        ..color = palette.backgroundGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 54),
    );
    canvas.drawCircle(
      Offset(size.width * 0.06, size.height * 0.91),
      size.width * 0.34,
      Paint()
        ..color = palette.backgroundGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48),
    );
    _drawAuroraCurve(canvas, size, [
      Offset(-size.width * 0.1, size.height * 0.2),
      Offset(size.width * 0.22, size.height * 0.04),
      Offset(size.width * 0.28, size.height * 0.01),
      Offset(size.width * 0.62, -size.height * 0.08),
    ], palette.accentBright);
    _drawAuroraCurve(canvas, size, [
      Offset(size.width * 1.08, size.height * 0.33),
      Offset(size.width * 0.7, size.height * 0.37),
      Offset(size.width * 0.82, size.height * 0.55),
      Offset(size.width * 1.1, size.height * 0.62),
    ], palette.accent);
    _drawAuroraCurve(canvas, size, [
      Offset(-size.width * 0.08, size.height * 0.77),
      Offset(size.width * 0.27, size.height * 0.7),
      Offset(size.width * 0.3, size.height * 1.04),
      Offset(size.width * 0.76, size.height * 1.02),
    ], palette.accentBright);
    _drawAuroraOrb(canvas, Offset(size.width * 0.11, size.height * 0.12), 22);
    _drawAuroraOrb(canvas, Offset(size.width * 0.86, size.height * 0.57), 20);
  }

  void _drawAuroraCurve(
    Canvas canvas,
    Size size,
    List<Offset> points,
    Color color,
  ) {
    final path = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..cubicTo(
        points[1].dx,
        points[1].dy,
        points[2].dx,
        points[2].dy,
        points[3].dx,
        points[3].dy,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.72),
    );
  }

  void _drawAuroraOrb(Canvas canvas, Offset center, double radius) {
    final bounds = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-0.4, -0.5),
          colors: [
            palette.accentBright,
            palette.accentDeep,
            palette.backgroundDeep,
          ],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.accentBright.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _WorkspaceAuroraPainter oldDelegate) =>
      palette.accent != oldDelegate.palette.accent;
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xffffb4ab)),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.secondary,
              side: BorderSide(color: Theme.of(context).colorScheme.secondary),
            ),
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

class _EmptyCourses extends StatelessWidget {
  const _EmptyCourses({required this.onAdd, required this.palette});

  final VoidCallback onAdd;
  final WorkspacePalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [palette.accentBright, palette.surface],
                ),
                border: Border.all(color: palette.accentBright),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: palette.accentBright.withValues(alpha: 0.4),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_stories_outlined,
                size: 34,
                color: Color(0xffeaffff),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Start with your first course',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xffeffbff),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a course to organize students and attendance in one place.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.muted),
            ),
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [palette.accent, palette.accentDeep],
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: palette.accentBright.withValues(alpha: 0.4),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: const Color(0xfff3ffff),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add course'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
