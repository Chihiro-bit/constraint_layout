import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

// ── Type-safe ids ────────────────────────────────────────────────────────────
const _logo = ConstraintId('logo');
const _title = ConstraintId('title');
const _subtitle = ConstraintId('subtitle');
const _emailField = ConstraintId('emailField');
const _passwordField = ConstraintId('passwordField');
const _forgotBtn = ConstraintId('forgotBtn');
const _loginBtn = ConstraintId('loginBtn');
const _divider = ConstraintId('divider');
const _orText = ConstraintId('orText');
const _socialRow = ConstraintId('socialRow');
const _signupText = ConstraintId('signupText');

/// Classic login page implemented with [ConstraintLayout].
///
/// Demonstrates:
/// - Parent + sibling anchors
/// - start/end constraints for full-width inputs
/// - endToEnd alignment between sibling widgets
/// - bias for positioning
/// - fixed and wrap-content sizing
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ConstraintLayout(
          children: [
            // ── Logo ─────────────────────────────────────────────────────────
            ConstraintItem(
              id: _logo,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 56,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline, color: Colors.white, size: 40),
              ),
            ),

            // ── Title ─────────────────────────────────────────────────────────
            ConstraintItem(
              id: _title,
              topToBottom: _logo,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 24,
              child: Text(
                'Welcome Back',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // ── Subtitle ──────────────────────────────────────────────────────
            ConstraintItem(
              id: _subtitle,
              topToBottom: _title,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 8,
              child: Text(
                'Sign in to continue',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ),

            // ── Email field ───────────────────────────────────────────────────
            ConstraintItem(
              id: _emailField,
              topToBottom: _subtitle,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 40,
              marginStart: 24,
              marginEnd: 24,
              width: ConstraintDimension.matchConstraint,
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // ── Password field ────────────────────────────────────────────────
            ConstraintItem(
              id: _passwordField,
              topToBottom: _emailField,
              startToStart: _emailField,
              endToEnd: _emailField,
              marginTop: 16,
              width: ConstraintDimension.matchConstraint,
              child: TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // ── Forgot password ───────────────────────────────────────────────
            // endToEnd with password field → right-aligned
            ConstraintItem(
              id: _forgotBtn,
              topToBottom: _passwordField,
              endToEnd: _passwordField,
              marginTop: 8,
              child: TextButton(
                onPressed: () {},
                child: const Text('Forgot Password?'),
              ),
            ),

            // ── Login button ──────────────────────────────────────────────────
            ConstraintItem(
              id: _loginBtn,
              topToBottom: _forgotBtn,
              startToStart: _emailField,
              endToEnd: _emailField,
              marginTop: 8,
              width: ConstraintDimension.matchConstraint,
              child: FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Sign In', style: TextStyle(fontSize: 16)),
              ),
            ),

            // ── "Or" divider ──────────────────────────────────────────────────
            ConstraintItem(
              id: _divider,
              topToBottom: _loginBtn,
              startToStart: _emailField,
              endToEnd: _emailField,
              marginTop: 28,
              width: ConstraintDimension.matchConstraint,
              height: const ConstraintDimension.fixed(1),
              child: const Divider(),
            ),

            ConstraintItem(
              id: _orText,
              topToTop: _divider,
              bottomToBottom: _divider,
              startToStart: parent,
              endToEnd: parent,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: TextStyle(color: Colors.grey[500])),
              ),
            ),

            // ── Social login row ──────────────────────────────────────────────
            ConstraintItem(
              id: _socialRow,
              topToBottom: _divider,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 20,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SocialButton(icon: Icons.g_mobiledata, label: 'Google'),
                  const SizedBox(width: 16),
                  _SocialButton(icon: Icons.apple, label: 'Apple'),
                ],
              ),
            ),

            // ── Sign up link ──────────────────────────────────────────────────
            // Pinned to the bottom with verticalBias = 1.0
            ConstraintItem(
              id: _signupText,
              topToBottom: _socialRow,
              bottomToBottom: parent,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 16,
              marginBottom: 16,
              verticalBias: 1.0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Don't have an account? ",
                      style: TextStyle(color: Colors.grey[600])),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Sign Up'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
