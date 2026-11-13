import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/supabase_config.dart';
import 'screens/auth_gate.dart';
import 'screens/configuration_screen.dart';
import 'widgets/theme_mode_scope.dart';
import 'widgets/workspace_palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InstructorManagerApp());
}

class InstructorManagerApp extends StatefulWidget {
  const InstructorManagerApp({super.key});

  @override
  State<InstructorManagerApp> createState() => _InstructorManagerAppState();
}

class _InstructorManagerAppState extends State<InstructorManagerApp> {
  static const _themeColorPreferenceKey = 'theme_seed_color';
  static const _defaultSeedColor = Color(0xff0b6e69);
  static const _workspaceForeground = Color(0xffeffbff);
  Color _seedColor = _defaultSeedColor;

  @override
  void initState() {
    super.initState();
    _loadThemeColorPreference();
  }

  Future<void> _loadThemeColorPreference() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _seedColor = Color(
          preferences.getInt(_themeColorPreferenceKey) ??
              _defaultSeedColor.toARGB32(),
        );
      });
    }
  }

  Future<void> _setSeedColor(Color color) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_themeColorPreferenceKey, color.toARGB32());
    if (mounted) setState(() => _seedColor = color);
  }

  ThemeData _workspaceTheme(Brightness brightness) {
    final palette = WorkspacePalette(_seedColor);
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: brightness,
        ).copyWith(
          primary: palette.accent,
          onPrimary: palette.backgroundDeep,
          secondary: palette.accentBright,
          onSecondary: palette.backgroundDeep,
          surface: palette.surface,
          onSurface: _workspaceForeground,
          primaryContainer: palette.surfaceHigh,
          onPrimaryContainer: _workspaceForeground,
          secondaryContainer: palette.surfaceMid,
          onSecondaryContainer: _workspaceForeground,
          tertiaryContainer: palette.surface,
          onTertiaryContainer: _workspaceForeground,
          surfaceContainer: palette.surfaceMid,
          surfaceContainerHighest: palette.surfaceHigh,
          onSurfaceVariant: palette.muted,
          outline: palette.outline,
          outlineVariant: palette.outlineMuted,
          error: const Color(0xffffb4ab),
          onError: const Color(0xff601410),
          errorContainer: const Color(0xff5d2528),
          onErrorContainer: const Color(0xffffdad6),
        );
    final baseTheme = ThemeData(
      fontFamily: '.SF Pro Text',
      fontFamilyFallback: const [
        '.SF Pro Display',
        'SF Pro Text',
        'Roboto',
        'sans-serif',
      ],
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      useMaterial3: true,
    );
    final foregroundTheme = baseTheme.textTheme.apply(
      bodyColor: _workspaceForeground,
      displayColor: _workspaceForeground,
    );

    return baseTheme.copyWith(
      textTheme: foregroundTheme,
      primaryTextTheme: baseTheme.primaryTextTheme.apply(
        bodyColor: _workspaceForeground,
        displayColor: _workspaceForeground,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.backgroundDeep.withValues(alpha: 0.9),
        foregroundColor: _workspaceForeground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: palette.surface.withValues(alpha: 0.78),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: palette.accentBright.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.outline.withValues(alpha: 0.56)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.glassFill,
        labelStyle: TextStyle(color: palette.muted),
        hintStyle: TextStyle(color: palette.muted.withValues(alpha: 0.88)),
        prefixIconColor: const Color(0xffd8f8fc),
        suffixIconColor: const Color(0xffd8f8fc),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.outline.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.outline.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.accentBright, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffffb4ab)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffffb4ab), width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.backgroundDeep,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accentBright,
          side: BorderSide(color: palette.accentBright),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: palette.accentBright),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: _workspaceForeground,
        shape: StadiumBorder(),
      ),
      dividerTheme: DividerThemeData(
        color: palette.outline.withValues(alpha: 0.4),
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accentBright,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: _workspaceForeground),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: foregroundTheme.titleLarge,
        contentTextStyle: foregroundTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.outline.withValues(alpha: 0.65)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceMid,
        contentTextStyle: TextStyle(color: _workspaceForeground),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.muted,
        textColor: _workspaceForeground,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClassTrack',
      debugShowCheckedModeBanner: false,
      theme: _workspaceTheme(Brightness.dark),
      builder: (context, child) => ThemeModeScope(
        seedColor: _seedColor,
        onSeedColorChanged: _setSeedColor,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WorkspaceBackgroundPainter(
                  WorkspacePalette(_seedColor),
                ),
              ),
            ),
            child ?? const SizedBox.shrink(),
          ],
        ),
      ),
      home: SupabaseConfig.isConfigured
          ? FutureBuilder<void>(
              future: Supabase.initialize(
                url: SupabaseConfig.url,
                publishableKey: SupabaseConfig.anonKey,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ConfigurationScreen(error: snapshot.error.toString());
                }
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return const AuthGate();
              },
            )
          : const ConfigurationScreen(),
    );
  }
}

class _WorkspaceBackgroundPainter extends CustomPainter {
  const _WorkspaceBackgroundPainter(this.palette);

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
    _drawGlow(
      canvas,
      Offset(size.width * 0.96, size.height * 0.13),
      size.width * 0.34,
      palette.backgroundGlow,
    );
    _drawGlow(
      canvas,
      Offset(size.width * 0.04, size.height * 0.82),
      size.width * 0.31,
      palette.backgroundGlow,
    );
    _drawCurve(canvas, size, [
      Offset(-size.width * 0.08, size.height * 0.19),
      Offset(size.width * 0.19, size.height * 0.08),
      Offset(size.width * 0.27, size.height * 0.01),
      Offset(size.width * 0.61, -size.height * 0.04),
    ], palette.accentBright);
    _drawCurve(canvas, size, [
      Offset(size.width * 1.08, size.height * 0.36),
      Offset(size.width * 0.74, size.height * 0.41),
      Offset(size.width * 0.82, size.height * 0.59),
      Offset(size.width * 1.09, size.height * 0.63),
    ], palette.accent);
    _drawCurve(canvas, size, [
      Offset(-size.width * 0.1, size.height * 0.76),
      Offset(size.width * 0.26, size.height * 0.69),
      Offset(size.width * 0.34, size.height * 1.02),
      Offset(size.width * 0.78, size.height * 1.05),
    ], palette.accentBright);
  }

  void _drawGlow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 52),
    );
  }

  void _drawCurve(Canvas canvas, Size size, List<Offset> points, Color color) {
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
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _WorkspaceBackgroundPainter oldDelegate) =>
      palette.accent != oldDelegate.palette.accent;
}
