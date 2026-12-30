import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';

enum _AuthMode { login, register, forgotPassword }

/// Authentication screen supporting login, registration, password reset, and guest login.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authProvider,
    required this.languageProvider,
  });

  final AuthProvider authProvider;
  final LanguageProvider languageProvider;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _selectedState = 'Tamil Nadu';
  _AuthMode _mode = _AuthMode.login;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _feedbackError;
  String? _feedbackSuccess;

  static const List<String> _states = [
    'Tamil Nadu',
    'Kerala',
    'Karnataka',
    'Andhra Pradesh',
    'Maharashtra',
    'Delhi',
    'Other State / UT',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _feedbackError = null;
      _feedbackSuccess = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _feedbackError = null;
      _feedbackSuccess = null;
    });

    AuthResult res;
    switch (_mode) {
      case _AuthMode.login:
        res = await widget.authProvider.login(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      case _AuthMode.register:
        res = await widget.authProvider.register(
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          state: _selectedState,
        );
      case _AuthMode.forgotPassword:
        res = await widget.authProvider.resetPassword(
          email: _emailCtrl.text,
          newPassword: _passwordCtrl.text,
        );
        if (res.success && mounted) {
          setState(() {
            _mode = _AuthMode.login;
            _feedbackSuccess = 'Password updated. Sign in with your new password.';
          });
        }
    }

    if (mounted) {
      setState(() {
        _busy = false;
        if (!res.success) {
          _feedbackError = res.errorMessage;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.languageProvider,
      builder: (context, _) {
        final strings = widget.languageProvider.strings;
        final heading = switch (_mode) {
          _AuthMode.login => strings.welcomeBack,
          _AuthMode.register => strings.createAccount,
          _AuthMode.forgotPassword => strings.resetPassword,
        };

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: AppSpacing.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bookmark, color: Colors.white),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              strings.appName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () =>
                                  widget.languageProvider.setLanguage(
                                widget.languageProvider.isTamil
                                    ? AppLanguage.english
                                    : AppLanguage.tamil,
                              ),
                              child: Text(
                                widget.languageProvider.isTamil
                                    ? 'EN'
                                    : 'தமிழ்',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          heading,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          strings.tagline,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SegmentedButton<_AuthMode>(
                    segments: [
                      ButtonSegment(
                        value: _AuthMode.login,
                        label: Text(strings.login),
                      ),
                      ButtonSegment(
                        value: _AuthMode.register,
                        label: Text(strings.register),
                      ),
                    ],
                    selected: {
                      _mode == _AuthMode.register
                          ? _AuthMode.register
                          : _AuthMode.login,
                    },
                    onSelectionChanged: (sel) => _switchMode(sel.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_feedbackError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: MaterialBanner(
                        content: Text(_feedbackError!),
                        backgroundColor:
                            AppColors.error.withValues(alpha: 0.12),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                setState(() => _feedbackError = null),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  if (_feedbackSuccess != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Card(
                        color: AppColors.secondaryContainer,
                        child: Padding(
                          padding: AppSpacing.cardPadding,
                          child: Text(
                            _feedbackSuccess!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            if (_mode == _AuthMode.register) ...[
                              TextFormField(
                                controller: _nameCtrl,
                                decoration: InputDecoration(
                                  labelText: strings.fullName,
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().length < 2) {
                                    return 'Enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: strings.emailLabel,
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                final text = v?.trim() ?? '';
                                if (!text.contains('@') || !text.contains('.')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (_mode == _AuthMode.register) ...[
                              DropdownButtonFormField<String>(
                                initialValue: _selectedState,
                                decoration: InputDecoration(
                                  labelText: strings.stateLabel,
                                  prefixIcon:
                                      const Icon(Icons.location_on_outlined),
                                ),
                                items: [
                                  for (final st in _states)
                                    DropdownMenuItem(
                                      value: st,
                                      child: Text(st),
                                    ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedState = v);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: _mode == _AuthMode.forgotPassword
                                    ? 'New ${strings.passwordLabel}'
                                    : strings.passwordLabel,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            if (_mode != _AuthMode.login) ...[
                              const SizedBox(height: AppSpacing.md),
                              TextFormField(
                                controller: _confirmCtrl,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: strings.confirmPasswordLabel,
                                  prefixIcon:
                                      const Icon(Icons.lock_reset_outlined),
                                ),
                                validator: (v) {
                                  if (v != _passwordCtrl.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            if (_mode == _AuthMode.login)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () =>
                                      _switchMode(_AuthMode.forgotPassword),
                                  child: Text(strings.forgotPassword),
                                ),
                              )
                            else
                              const SizedBox(height: AppSpacing.md),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _busy ? null : _submit,
                                child: Text(
                                  switch (_mode) {
                                    _AuthMode.login => strings.login,
                                    _AuthMode.register => strings.register,
                                    _AuthMode.forgotPassword =>
                                      strings.resetPassword,
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : widget.authProvider.loginAsGuest,
                    icon: const Icon(Icons.person_search_outlined),
                    label: Text(strings.guestLogin),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
