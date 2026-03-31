import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/view_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _empresaController = TextEditingController();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _registerMode = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedPlan = 'BASICO';
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    _empresaController.dispose();
    _nombreController.dispose();
    _telefonoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthViewModel viewModel) async {
    setState(() {
      _localError = null;
    });

    final email = _emailController.text.trim();
    final empresaNombre = _empresaController.text.trim();
    final nombre = _nombreController.text.trim();
    final telefono = _telefonoController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _localError = 'Correo y contrasena son obligatorios.';
      });
      return;
    }

    if (_registerMode) {
      if (empresaNombre.isEmpty) {
        setState(() {
          _localError = 'Ingresa el nombre de la empresa.';
        });
        return;
      }

      if (nombre.isEmpty) {
        setState(() {
          _localError = 'Ingresa el nombre del administrador.';
        });
        return;
      }

      if (telefono.isEmpty) {
        setState(() {
          _localError = 'Ingresa un telefono valido.';
        });
        return;
      }

      if (confirmPassword.isEmpty) {
        setState(() {
          _localError = 'Confirma tu contrasena.';
        });
        return;
      }

      if (confirmPassword != password) {
        setState(() {
          _localError = 'Las contrasenas no coinciden.';
        });
        return;
      }

      await viewModel.register(
        empresaNombre: empresaNombre,
        plan: _selectedPlan,
        email: email,
        nombre: nombre,
        telefono: telefono,
        password: password,
        confirmPassword: confirmPassword,
      );

      if (!mounted) {
        return;
      }

      if (viewModel.status == ViewStatus.success) {
        _empresaController.clear();
        _nombreController.clear();
        _telefonoController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();

        setState(() {
          _selectedPlan = 'BASICO';
          _registerMode = false;
        });

        viewModel.clearStatus();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro exitoso. Ahora inicia sesion.'),
          ),
        );
      }
      return;
    }

    await viewModel.login(email: email, password: password);
  }

  void _toggleMode(AuthViewModel viewModel) {
    setState(() {
      _registerMode = !_registerMode;
      _localError = null;
    });
    viewModel.clearStatus();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final isLoading = viewModel.status == ViewStatus.loading;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE7F5F2), Color(0xFFF3F7FD)],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: -120,
                right: -70,
                child: _BackgroundShape(size: 260, color: Color(0x3317816D)),
              ),
              const Positioned(
                bottom: -140,
                left: -80,
                child: _BackgroundShape(size: 300, color: Color(0x332563EB)),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 760;

                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: compact ? 16 : 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.maxHeight - (compact ? 32 : 48),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const _BrandHeader(),
                            const SizedBox(height: 24),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 430),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOut,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: const Color(0x330F172A),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x220B132B),
                                      blurRadius: 28,
                                      spreadRadius: -8,
                                      offset: Offset(0, 20),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    22,
                                    20,
                                    18,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 240,
                                        ),
                                        child: Text(
                                          _registerMode
                                              ? 'Crear cuenta'
                                              : 'Bienvenido de nuevo',
                                          key: ValueKey(_registerMode),
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF0F172A),
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _registerMode
                                            ? 'Completa los datos de tu empresa para registrarte.'
                                            : 'Ingresa para administrar tus rutas y entregas.',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: const Color(0xFF475569),
                                              height: 1.3,
                                            ),
                                      ),
                                      const SizedBox(height: 18),
                                      _AuthInput(
                                        controller: _emailController,
                                        label: 'Correo electronico',
                                        hint: 'admin@empresa.com',
                                        icon: Icons.alternate_email_rounded,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: _registerMode
                                            ? TextInputAction.next
                                            : TextInputAction.done,
                                      ),
                                      if (_registerMode) ...[
                                        const SizedBox(height: 12),
                                        _AuthInput(
                                          controller: _empresaController,
                                          label: 'Nombre de la empresa',
                                          icon: Icons.apartment_outlined,
                                          textInputAction: TextInputAction.next,
                                        ),
                                        const SizedBox(height: 12),
                                        _AuthInput(
                                          controller: _nombreController,
                                          label: 'Nombre del administrador',
                                          icon: Icons.badge_outlined,
                                          textInputAction: TextInputAction.next,
                                        ),
                                        const SizedBox(height: 12),
                                        _AuthInput(
                                          controller: _telefonoController,
                                          label: 'Telefono',
                                          icon: Icons.phone_outlined,
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.next,
                                        ),
                                        const SizedBox(height: 12),
                                        DropdownButtonFormField<String>(
                                          value: _selectedPlan,
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'BASICO',
                                              child: Text('BASICO'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'PRO',
                                              child: Text('PRO'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'EMPRESA',
                                              child: Text('EMPRESA'),
                                            ),
                                          ],
                                          onChanged: (value) {
                                            if (value == null) {
                                              return;
                                            }
                                            setState(() {
                                              _selectedPlan = value;
                                            });
                                          },
                                          decoration: const InputDecoration(
                                            labelText: 'Plan',
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      _AuthInput(
                                        controller: _passwordController,
                                        label: 'Contrasena',
                                        icon: Icons.lock_outline_rounded,
                                        obscureText: _obscurePassword,
                                        textInputAction: _registerMode
                                            ? TextInputAction.next
                                            : TextInputAction.done,
                                        suffix: IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                          ),
                                        ),
                                      ),
                                      if (_registerMode) ...[
                                        const SizedBox(height: 12),
                                        _AuthInput(
                                          controller:
                                              _confirmPasswordController,
                                          label: 'Confirmar contrasena',
                                          icon: Icons.verified_user_outlined,
                                          obscureText: _obscureConfirmPassword,
                                          textInputAction: TextInputAction.done,
                                          suffix: IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _obscureConfirmPassword =
                                                    !_obscureConfirmPassword;
                                              });
                                            },
                                            icon: Icon(
                                              _obscureConfirmPassword
                                                  ? Icons
                                                        .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 18),
                                      SizedBox(
                                        height: 52,
                                        child: FilledButton(
                                          onPressed: isLoading
                                              ? null
                                              : () => _submit(viewModel),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF0F766E,
                                            ),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            child: isLoading
                                                ? const SizedBox(
                                                    key: ValueKey('loading'),
                                                    width: 22,
                                                    height: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2.4,
                                                          color: Colors.white,
                                                        ),
                                                  )
                                                : Text(
                                                    key: const ValueKey('idle'),
                                                    _registerMode
                                                        ? 'Crear cuenta'
                                                        : 'Entrar',
                                                  ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Align(
                                        alignment: Alignment.center,
                                        child: TextButton(
                                          onPressed: isLoading
                                              ? null
                                              : () => _toggleMode(viewModel),
                                          style: TextButton.styleFrom(
                                            foregroundColor: const Color(
                                              0xFF1D4ED8,
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          child: Text(
                                            _registerMode
                                                ? 'Ya tengo una cuenta'
                                                : 'Crear nueva cuenta',
                                          ),
                                        ),
                                      ),
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        child: _buildErrorView(viewModel),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Al continuar aceptas politicas de privacidad y terminos.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF64748B),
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
        ),
      ),
    );
  }

  Widget _buildErrorView(AuthViewModel viewModel) {
    final message =
        _localError ??
        (viewModel.status == ViewStatus.error ? viewModel.errorMessage : null);

    if (message == null || message.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      key: const ValueKey('error'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDA4AF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline,
              size: 18,
              color: Color(0xFFBE123C),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF9F1239),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthInput extends StatelessWidget {
  const _AuthInput({
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      textInputAction: textInputAction,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD0D8E2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD0D8E2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.7),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF2563EB)],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x4417807C),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_shipping_outlined,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'PYMES',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Control logistica en tiempo real',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _BackgroundShape extends StatelessWidget {
  const _BackgroundShape({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
