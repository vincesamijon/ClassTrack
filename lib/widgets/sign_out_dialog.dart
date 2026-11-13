import 'package:flutter/material.dart';

Future<bool> showSignOutDialog(
  BuildContext context, {
  required Future<void> Function() onSignOut,
}) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SignOutDialog(onSignOut: onSignOut),
      ) ??
      false;
}

class _SignOutDialog extends StatefulWidget {
  const _SignOutDialog({required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  State<_SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends State<_SignOutDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  bool _signingOut = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  Future<void> _confirm() async {
    setState(() {
      _signingOut = true;
      _error = null;
    });
    _animation.repeat();
    try {
      await widget.onSignOut();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _animation.stop();
      if (mounted) {
        setState(() {
          _signingOut = false;
          _error = 'Could not sign out. Please try again.';
        });
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      icon: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) => Transform.rotate(
          angle: _signingOut ? _animation.value * 0.35 : 0,
          child: child,
        ),
        child: CircleAvatar(
          radius: 28,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            _signingOut ? Icons.sync_rounded : Icons.logout_rounded,
            color: theme.colorScheme.primary,
            size: 27,
          ),
        ),
      ),
      title: Text(_signingOut ? 'Signing you out' : 'Sign out?'),
      content: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: Text(
          _error ?? (_signingOut ? 'Closing your instructor workspace securely.' : 'You will need to sign in again to manage your courses.'),
          key: ValueKey(_error ?? _signingOut),
          textAlign: TextAlign.center,
        ),
      ),
      actions: _signingOut
          ? [
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                onPressed: _confirm,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
              ),
            ],
    );
  }
}
