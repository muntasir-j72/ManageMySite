import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/user.dart';
import '../../security/validators.dart';
import '../../widgets/manage_my_site_logo.dart';

class RoleSelectionScreen extends StatefulWidget {
  final Future<void> Function(UserRole) onRoleSelected;
  final Future<void> Function(UserRole)? onSignUpSelected;

  const RoleSelectionScreen({
    super.key,
    required this.onRoleSelected,
    this.onSignUpSelected,
  });

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with TickerProviderStateMixin {
  static const _roles = [
    UserRole.builder,
    UserRole.engineer,
    UserRole.contractor,
    UserRole.projectManager,
    UserRole.viewer,
  ];

  UserRole? _selectedRole = UserRole.builder;
  late final AnimationController _entranceController;
  late final AnimationController _blueprintController;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _blueprintController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _blueprintController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Widget _enter(Animation<double> animation, Widget child) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  String _roleTitle(UserRole role) {
    switch (role) {
      case UserRole.contractor:
        return 'Contractor';
      case UserRole.engineer:
        return 'Engineer';
      case UserRole.projectManager:
        return 'Project Manager';
      case UserRole.viewer:
        return 'Viewer';
      case UserRole.builder:
        return 'Builder';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BlueprintPainter(_blueprintController),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _enter(
                              CurvedAnimation(
                                parent: _entranceController,
                                curve: const Interval(0, 0.42),
                              ),
                              const _BrandHeader(),
                            ),
                            const SizedBox(height: 22),
                            _enter(
                              CurvedAnimation(
                                parent: _entranceController,
                                curve: const Interval(0.12, 0.62),
                              ),
                              _HeroSection(floatAnimation: _floatController),
                            ),
                            const SizedBox(height: 158),
                            _StaggeredRoleEntrance(
                              controller: _entranceController,
                              index: 0,
                              child: _RoleLoginForm(
                                roles: _roles,
                                roleTitle: _roleTitle,
                                entranceController: _entranceController,
                                selectedRole: _selectedRole,
                                onRoleChanged: (role) {
                                  setState(() => _selectedRole = role);
                                },
                                onLogin: widget.onRoleSelected,
                                onSignUp: widget.onSignUpSelected == null
                                    ? null
                                    : (role) async {
                                        await widget.onSignUpSelected!(role);
                                      },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _BenefitsStrip(),
                          const SizedBox(height: 8),
                          const Text(
                            'ManageMySite  •  Construction Project Management',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: MMSColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: MMSColors.border)),
      ),
      child: Row(
        children: [
          const ManageMySiteLogo(size: 42),
          const SizedBox(width: 10),
          Text(
            'ManageMySite',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF172B3A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final Animation<double> floatAnimation;

  const _HeroSection({required this.floatAnimation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Build. Track. Deliver.',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: MMSColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AnimatedBuilder(
          animation: floatAnimation,
          child: Container(
            width: 68,
            height: 76,
            decoration: BoxDecoration(
              color: MMSColors.ice.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: MMSColors.border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.apartment_rounded,
                  color: MMSColors.navy,
                  size: 40,
                ),
                Positioned(
                  right: 5,
                  bottom: 5,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: MMSColors.navy,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, (floatAnimation.value * 4) - 2),
              child: child,
            );
          },
        ),
      ],
    );
  }
}

class _BlueprintPainter extends CustomPainter {
  final Animation<double> animation;

  _BlueprintPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final sceneHeight = size.height * 0.64;
    final sceneBounds = Rect.fromLTWH(0, 0, size.width, sceneHeight);
    Shader sceneFade(double opacity) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          MMSColors.navy.withValues(alpha: opacity),
          MMSColors.navy.withValues(alpha: opacity),
          Colors.transparent,
        ],
        stops: const [0, 0.76, 1],
      ).createShader(sceneBounds);
    }

    final linePaint = Paint()
      ..shader = sceneFade(0.085)
      ..strokeWidth = 1;
    const gridSpacing = 32.0;
    final shift = animation.value * gridSpacing;

    for (var x = -gridSpacing + shift; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, sceneHeight), linePaint);
    }
    for (var y = 0.0; y < sceneHeight; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final buildingPaint = Paint()
      ..shader = sceneFade(0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final buildingWidth = math.min(size.width * 0.25, 112.0);
    final buildingHeight = sceneHeight * 0.22;
    final building = Rect.fromLTWH(
      size.width - buildingWidth - 18,
      sceneHeight - buildingHeight - 14,
      buildingWidth,
      buildingHeight,
    );
    canvas.drawRect(building, buildingPaint);
    for (var row = 1; row < 4; row++) {
      final floorY = building.top + (building.height * row / 4);
      canvas.drawLine(
        Offset(building.left, floorY),
        Offset(building.right, floorY),
        buildingPaint,
      );
    }
    for (var column = 1; column < 4; column++) {
      final columnX = building.left + (building.width * column / 4);
      canvas.drawLine(
        Offset(columnX, building.top),
        Offset(columnX, building.bottom),
        buildingPaint,
      );
    }
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        canvas.drawRect(
          Rect.fromLTWH(
            building.left + 7 + (column * building.width / 3),
            building.top + 6 + (row * building.height / 4),
            building.width / 8,
            building.height / 9,
          ),
          buildingPaint,
        );
      }
    }

    final cranePaint = Paint()
      ..shader = sceneFade(0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7;
    final mastX = size.width * 0.70;
    final mastTop = sceneHeight * 0.08;
    final baseY = sceneHeight * 0.84;
    final jibY = sceneHeight * 0.17;
    final jibStart = size.width * 0.26;
    final jibEnd = size.width * 0.96;
    final counterJibEnd = size.width * 0.53;

    canvas.drawLine(Offset(mastX, mastTop), Offset(mastX, baseY), cranePaint);
    canvas.drawLine(Offset(jibStart, jibY), Offset(jibEnd, jibY), cranePaint);
    canvas.drawLine(
      Offset(counterJibEnd, jibY),
      Offset(mastX, jibY),
      cranePaint,
    );
    canvas.drawLine(Offset(mastX, mastTop), Offset(jibStart, jibY), cranePaint);
    canvas.drawLine(Offset(mastX, mastTop), Offset(jibEnd, jibY), cranePaint);
    canvas.drawLine(Offset(mastX, jibY), Offset(mastX, mastTop), cranePaint);
    for (var braceY = mastTop + 12; braceY < baseY; braceY += 18) {
      canvas.drawLine(
        Offset(mastX - 5, braceY),
        Offset(mastX + 5, braceY),
        cranePaint,
      );
    }
    final counterweight = Rect.fromLTWH(counterJibEnd - 8, jibY - 5, 15, 10);
    canvas.drawRect(counterweight, cranePaint);
    canvas.drawLine(
      Offset(mastX - 5, baseY),
      Offset(mastX + 5, baseY),
      cranePaint,
    );

    final phase = animation.value * math.pi * 2;
    final trolleyProgress = 0.5 - (0.5 * math.cos(phase));
    final trolleyX = jibStart + (mastX - jibStart) * trolleyProgress;
    final swing = math.sin(phase - 0.65) * 4.5;
    final hookX = trolleyX + swing;
    final hookY = sceneHeight * 0.50;
    final trolley = Rect.fromCenter(
      center: Offset(trolleyX, jibY + 3),
      width: 10,
      height: 6,
    );
    canvas.drawRect(trolley, cranePaint);
    canvas.drawLine(
      Offset(trolleyX, jibY + 6),
      Offset(hookX, hookY),
      cranePaint,
    );
    final load = Rect.fromCenter(
      center: Offset(hookX + 2, hookY + 6),
      width: 9,
      height: 10,
    );
    canvas.drawRect(load, cranePaint);
    canvas.drawLine(
      Offset(hookX, hookY),
      Offset(hookX + 5, hookY + 1),
      cranePaint,
    );

    final sitePulse = 0.5 + 0.5 * math.sin(phase);
    final markerPaint = Paint()
      ..color = const Color.fromARGB(
        255,
        126,
        161,
        232,
      ).withValues(alpha: 0.16 + sitePulse * 0.14);
    canvas.drawCircle(
      Offset(building.right + 5, building.top + 8),
      2 + sitePulse,
      markerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BlueprintPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class _RoleLoginForm extends StatefulWidget {
  final List<UserRole> roles;
  final String Function(UserRole) roleTitle;
  final AnimationController entranceController;
  final UserRole? selectedRole;
  final ValueChanged<UserRole?> onRoleChanged;
  final Future<void> Function(UserRole) onLogin;
  final Future<void> Function(UserRole)? onSignUp;

  const _RoleLoginForm({
    required this.roles,
    required this.roleTitle,
    required this.entranceController,
    required this.selectedRole,
    required this.onRoleChanged,
    required this.onLogin,
    required this.onSignUp,
  });

  @override
  State<_RoleLoginForm> createState() => _RoleLoginFormState();
}

class _RoleLoginFormState extends State<_RoleLoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final role = widget.selectedRole;
    if (role == null) return;

    setState(() => _isLoading = true);
    try {
      await widget.onLogin(role);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const ValueKey('role-selection-email'),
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
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('role-selection-password'),
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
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
          const SizedBox(height: 12),
          _RoleSectionEntrance(
            controller: widget.entranceController,
            child: const Text(
              'Login as',
              style: TextStyle(
                color: MMSColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<UserRole>(
            key: const ValueKey('role-selection-dropdown'),
            initialValue: widget.selectedRole,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            items: widget.roles
                .map(
                  (role) => DropdownMenuItem<UserRole>(
                    value: role,
                    child: Text(widget.roleTitle(role)),
                  ),
                )
                .toList(),
            validator: (role) =>
                role == null ? 'Select a role to continue.' : null,
            onChanged: _isLoading ? null : widget.onRoleChanged,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              key: const ValueKey('role-selection-submit'),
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
                  : const Text('LOGIN'),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _isLoading ? null : _showPasswordResetInfo,
            child: const Text('Forgot Password?'),
          ),
          const SizedBox(height: 2),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'New to ManageMySite? ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: MMSColors.textSecondary,
                ),
              ),
              TextButton(
                key: const ValueKey('role-selection-sign-up'),
                onPressed: _isLoading || widget.onSignUp == null
                    ? null
                    : () => widget.onSignUp!(widget.selectedRole!),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StaggeredRoleEntrance extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final Widget child;

  const _StaggeredRoleEntrance({
    required this.controller,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final start = index * 0.16;
        final progress = ((controller.value - start) / 0.42).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(progress);
        return Opacity(
          opacity: eased,
          child: Transform.scale(
            scale: 0.90 + (0.10 * eased),
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - eased)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _RoleSectionEntrance extends StatelessWidget {
  final AnimationController controller;
  final Widget child;

  const _RoleSectionEntrance({required this.controller, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final progress = ((controller.value - 0.18) / 0.36).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(progress);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - eased)),
            child: child,
          ),
        );
      },
    );
  }
}

class _BenefitsStrip extends StatelessWidget {
  const _BenefitsStrip();

  @override
  Widget build(BuildContext context) {
    const benefits = [
      'Real-time progress',
      'Verified updates',
      'Team collaboration',
      'Project transparency',
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final benefit in benefits)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: MMSColors.ice.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: MMSColors.navy,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  benefit,
                  style: const TextStyle(
                    color: MMSColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
