import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/user.dart';
import '../security/validators.dart';
import '../widgets/manage_my_site_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.initialRole = UserRole.builder,
    this.startInSignUpMode = false,
    required this.onLogin,
    this.onLoginWithRememberMe,
  });

  final UserRole? initialRole;
  final bool startInSignUpMode;
  final Future<void> Function(UserRole role) onLogin;
  final Future<void> Function(UserRole role, bool rememberMe)?
  onLoginWithRememberMe;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _roles = [
    UserRole.builder,
    UserRole.engineer,
    UserRole.contractor,
    UserRole.projectManager,
    UserRole.viewer,
  ];

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole? _selectedRole;
  late bool _isSignUpMode;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _isSignUpMode = widget.startInSignUpMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final formIsValid = _formKey.currentState?.validate() ?? false;
    final role = _selectedRole;
    if (!formIsValid || role == null) return;

    setState(() => _isLoading = true);
    try {
      if (widget.onLoginWithRememberMe != null) {
        await widget.onLoginWithRememberMe!(role, false);
      } else {
        await widget.onLogin(role);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to log in: $error')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showPasswordResetInfo() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot password?'),
        content: const Text(
          'Password reset is not available in this demo. Please contact your '
          'ManageMySite administrator for help.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _toggleSignUpMode() {
    setState(() {
      _isSignUpMode = !_isSignUpMode;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: MMSColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Card(
                    color: MMSColors.surface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: MMSColors.border),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        constraints.maxWidth < 380 ? 18 : 24,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: ManageMySiteLogo(size: 64)),
                            const SizedBox(height: 12),
                            Text(
                              'Welcome back',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: MMSColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isSignUpMode
                                  ? 'Create a demo account to continue'
                                  : 'Login to your account',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: MMSColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_isSignUpMode) ...[
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                  hintText: 'Enter your name',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) =>
                                    RequiredTextValidator.validate(
                                      value,
                                      fieldName: 'Name',
                                      maxLength: 80,
                                    ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              key: const ValueKey('login-email'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: const [AutofillHints.email],
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'Enter your email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: EmailValidator.validate,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const ValueKey('login-password'),
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: _isSignUpMode
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              decoration: InputDecoration(
                                labelText: 'Password',
                                hintText: 'Enter your password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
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
                              validator: PasswordValidator.validate,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            if (_isSignUpMode) ...[
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirmPasswordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Confirm password',
                                  hintText: 'Re-enter your password',
                                  prefixIcon: Icon(Icons.lock_outline),
                                ),
                                validator: (value) =>
                                    PasswordValidator.validateConfirmation(
                                      value,
                                      password: _passwordController.text,
                                    ),
                                onFieldSubmitted: (_) => _submit(),
                              ),
                            ],
                            const SizedBox(height: 14),
                            const Text(
                              'Login as',
                              style: TextStyle(
                                color: MMSColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<UserRole>(
                              key: const ValueKey('login-role-dropdown'),
                              initialValue: _selectedRole,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              items: _roles
                                  .map(
                                    (role) => DropdownMenuItem<UserRole>(
                                      value: role,
                                      child: Text(_roleName(role)),
                                    ),
                                  )
                                  .toList(),
                              validator: (role) => role == null
                                  ? 'Select a role to continue.'
                                  : null,
                              onChanged: _isLoading
                                  ? null
                                  : (role) =>
                                        setState(() => _selectedRole = role),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                key: const ValueKey('login-submit'),
                                onPressed: _isLoading ? null : _submit,
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _isSignUpMode
                                            ? 'CREATE DEMO ACCOUNT'
                                            : 'LOGIN',
                                      ),
                              ),
                            ),
                            if (!_isSignUpMode) ...[
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : _showPasswordResetInfo,
                                child: const Text('Forgot Password?'),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _isSignUpMode
                                      ? 'Already have an account? '
                                      : 'New to ManageMySite? ',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: MMSColors.textSecondary,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _isLoading
                                      ? null
                                      : _toggleSignUpMode,
                                  child: Text(
                                    _isSignUpMode ? 'Log in' : 'Sign up',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

String _roleName(UserRole role) {
  return switch (role) {
    UserRole.builder => 'Builder',
    UserRole.engineer => 'Engineer',
    UserRole.contractor => 'Contractor',
    UserRole.projectManager => 'Project Manager',
    UserRole.viewer => 'Viewer',
  };
}
