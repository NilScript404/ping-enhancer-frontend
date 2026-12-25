import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/session/session_manager.dart';
import '../../../core/theme/figma_palette.dart';

class AuthScreen extends StatefulWidget {
  final String? hwid;
  final VoidCallback? onAuthSuccess;

  const AuthScreen({
    super.key,
    this.hwid,
    this.onAuthSuccess,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _isRegister = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = context.read<SessionManager>();
      final email = _email.text.trim();
      if (_isRegister) {
        final derivedName = email.contains('@') ? email.split('@').first : email;
        await session.register(
          name: derivedName.isEmpty ? 'User' : derivedName,
          email: email,
          password: _password.text,
        );
      } else {
        await session.login(
          email: email,
          password: _password.text,
        );
      }
      if (!mounted) return;
      _password.clear();
      _confirmPassword.clear();
      if (widget.onAuthSuccess != null) {
        widget.onAuthSuccess!();
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _switchMode(bool register) {
    if (_isRegister == register || _busy) return;
    setState(() {
      _isRegister = register;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = FigmaPalette.of(context);
    final session = context.watch<SessionManager>();
    final isLoggedIn = session.isLoggedIn;

    final formContent = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segmented Tab Switcher (Sign In | Create Account)
              Container(
                height: 42,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    _modeTab(
                      p: p,
                      label: 'Sign In',
                      selected: !_isRegister,
                      onTap: () => _switchMode(false),
                    ),
                    _modeTab(
                      p: p,
                      label: 'Create Account',
                      selected: _isRegister,
                      onTap: () => _switchMode(true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Main Form Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Email Address
                    Text(
                      'Email Address',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                        height: 14 / 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildField(
                      p: p,
                      controller: _email,
                      hintText: 'you@pingenhancer.gg',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || !v.trim().contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // Password Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Password',
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                            height: 14 / 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (!_isRegister)
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Password reset coming soon.',
                                    style: TextStyle(color: p.textPrimary),
                                  ),
                                  backgroundColor: p.cardBg,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: Text(
                              'Forgot?',
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 11,
                                height: 14 / 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildField(
                      p: p,
                      controller: _password,
                      hintText: '••••••••••••',
                      icon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
                      onToggleObscure: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Password must be at least 6 characters'
                          : null,
                    ),

                    // Confirm Password (Create Account only)
                    if (_isRegister) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Confirm Password',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                          height: 14 / 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildField(
                        p: p,
                        controller: _confirmPassword,
                        hintText: '••••••••••••',
                        icon: Icons.lock_outline_rounded,
                        obscureText: _obscureConfirm,
                        onToggleObscure: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                        ),
                        validator: (v) {
                          if (v == null || v != _password.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],

                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: TextStyle(color: p.danger, fontSize: 11),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Primary CTA Pill (42px)
                    GestureDetector(
                      onTap: _busy ? null : _submit,
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: _busy
                              ? p.accent.withValues(alpha: 0.6)
                              : p.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Center(
                          child: _busy
                              ? SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.onAccent,
                            ),
                          )
                              : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isRegister
                                    ? 'Create Account'
                                    : 'Sign In',
                                style: TextStyle(
                                  color: p.onAccent,
                                  fontSize: 12,
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: p.onAccent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Device HWID Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Device HWID',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 12,
                            height: 16 / 12,
                          ),
                        ),
                        Text(
                          (widget.hwid != null && widget.hwid!.isNotEmpty)
                              ? widget.hwid!
                              : 'Auto-bound',
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                            height: 15 / 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No account needed to test. Every device receives 500 MB daily free traffic automatically bound to its hardware ID.',
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        height: 18 / 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: p.scaffoldBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            ignoring: isLoggedIn,
            child: isLoggedIn
                ? ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Opacity(opacity: 0.55, child: formContent),
            )
                : formContent,
          ),
          if (isLoggedIn)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 320),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.accentBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: p.accentSoftBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.verified_user_outlined,
                          color: p.accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You are already logged in',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        session.user?.email?.isNotEmpty == true
                            ? 'Signed in as ${session.user!.email}'
                            : 'Manage your account and settings in Profile.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11.5,
                          height: 16 / 11.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          if (widget.onAuthSuccess != null) {
                            widget.onAuthSuccess!();
                          } else if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Container(
                          height: 42,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Go to Profile',
                                style: TextStyle(
                                  color: p.onAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: p.onAccent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _modeTab({
    required FigmaPalette p,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? p.onAccent : p.textMuted,
              fontSize: 12,
              height: 16 / 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required FigmaPalette p,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(
        color: p.textPrimary,
        fontSize: 12,
        height: 16 / 12,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
        filled: true,
        fillColor: p.scaffoldBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        prefixIcon: Icon(icon, size: 16, color: p.textSubtle),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        suffixIcon: onToggleObscure != null
            ? GestureDetector(
          onTap: onToggleObscure,
          child: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 16,
            color: p.textSubtle,
          ),
        )
            : null,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.accent),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: p.danger),
        ),
        errorStyle: TextStyle(color: p.danger, fontSize: 10),
      ),
    );
  }
}