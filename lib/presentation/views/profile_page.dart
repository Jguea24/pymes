import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/config/env.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/view_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nombreController;
  late final TextEditingController _apellidoController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _birthController;

  final ImagePicker _imagePicker = ImagePicker();
  Uint8List? _pickedPhotoBytes;
  String? _pickedPhotoName;

  DateTime? _birthDate;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().currentUser;

    _nombreController = TextEditingController(text: user?.firstName ?? '');
    _apellidoController = TextEditingController(text: user?.lastName ?? '');
    _telefonoController = TextEditingController(text: user?.phone ?? '');

    final birth = user?.birthDate?.trim() ?? '';
    if (birth.isNotEmpty) {
      _birthDate = DateTime.tryParse(birth);
    }
    _birthController = TextEditingController(
      text: _birthDate == null ? '' : _formatDate(_birthDate!),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _telefonoController.dispose();
    _birthController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final initial = _birthDate ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950, 1, 1),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _birthDate = picked;
      _birthController.text = _formatDate(picked);
    });
  }

  Future<void> _pickPhoto() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    if (!mounted) {
      return;
    }
    setState(() {
      _pickedPhotoBytes = bytes;
      _pickedPhotoName = file.name;
    });
  }

  Future<void> _save() async {
    final authVm = context.read<AuthViewModel>();
    final currentUser = authVm.currentUser;

    if (currentUser == null) {
      setState(() {
        _localError = 'No se pudo cargar el usuario actual.';
      });
      return;
    }

    final nombre = _nombreController.text.trim();
    final apellido = _apellidoController.text.trim();
    final telefono = _telefonoController.text.trim();

    if (nombre.isEmpty) {
      setState(() {
        _localError = 'El nombre es obligatorio.';
      });
      return;
    }

    setState(() {
      _localError = null;
    });

    final updatedUser = currentUser.copyWith(
      firstName: nombre,
      lastName: apellido.isNotEmpty ? apellido : null,
      phone: telefono,
      birthDate: _birthDate?.toIso8601String() ?? currentUser.birthDate,
    );

    final success = await authVm.updateProfile(
      updatedUser,
      photoBytes: _pickedPhotoBytes,
      photoName: _pickedPhotoName,
    );
    if (!mounted) {
      return;
    }

    if (success) {
      authVm.clearStatus();
      Navigator.pop(context);
      return;
    }

    setState(() {
      _localError = authVm.errorMessage ?? 'No se pudo guardar el perfil.';
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  String _resolveImageUrl(String rawPath) {
    final raw = rawPath.trim();
    if (raw.isEmpty) {
      return '';
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    if (raw.startsWith('/')) {
      return '${Env.baseUrl}$raw';
    }
    return '${Env.baseUrl}/$raw';
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final user = authVm.currentUser;
    final isSaving = authVm.status == ViewStatus.loading;
    final countryCode = (user?.phoneCountryCode ?? '+593').trim();
    final roleLabel = (user?.role ?? '').trim();
    final empresaLabel = (user?.empresaNombre ?? '').trim();
    final photoUrl = _resolveImageUrl(user?.photoUrl ?? '');

    final ImageProvider? avatarProvider = _pickedPhotoBytes != null
        ? MemoryImage(_pickedPhotoBytes!)
        : (photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: isSaving ? null : _save,
            child: const Text('Guardar'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFBFDBFE), width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: avatarProvider != null
                      ? Image(
                          image: avatarProvider,
                          fit: BoxFit.cover,
                          width: 130,
                          height: 130,
                        )
                      : const Icon(
                          Icons.person,
                          size: 60,
                          color: Color(0xFF9CA3AF),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: _pickPhoto,
                child: const Text('Cambiar foto de perfil'),
              ),
            ),
            const SizedBox(height: 18),
            const _SectionTitle('DATOS PERSONALES'),
            const SizedBox(height: 10),
            _LabeledField(
              label: 'Nombre',
              controller: _nombreController,
            ),
            const SizedBox(height: 14),
            _LabeledField(
              label: 'Apellido',
              controller: _apellidoController,
            ),
            const SizedBox(height: 14),
            _LabeledField(
              label: 'Fecha de Nacimiento',
              controller: _birthController,
              readOnly: true,
              onTap: _pickBirthDate,
              suffix: const Icon(Icons.calendar_month, color: Color(0xFF0EA5E9)),
            ),
            const SizedBox(height: 22),
            const _SectionTitle('INFORMACION DE CONTACTO'),
            const SizedBox(height: 10),
            _ReadOnlyTile(
              label: 'Correo Electronico',
              value: user?.email ?? '- ',
              helperText: 'El correo no puede ser modificado por seguridad.',
            ),
            const SizedBox(height: 14),
            _ReadOnlyTile(
              label: 'Rol',
              value: roleLabel.isEmpty ? '-' : roleLabel,
              helperText: 'Rol asignado en tu cuenta.',
            ),
            const SizedBox(height: 14),
            _ReadOnlyTile(
              label: 'Empresa',
              value: empresaLabel.isEmpty ? '-' : empresaLabel,
              helperText: 'Empresa asociada al usuario.',
            ),
            const SizedBox(height: 14),
            _LabeledField(
              label: 'Telefono / WhatsApp',
              controller: _telefonoController,
              keyboardType: TextInputType.phone,
              prefixText: countryCode.isEmpty ? '+593 ' : '$countryCode ',
            ),
            if (_localError != null || authVm.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _localError ?? authVm.errorMessage ?? '',
                style: const TextStyle(color: Colors.red),
              ),
            ],
            if (isSaving) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(minHeight: 2),
            ],
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0EA5E9),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: isSaving ? null : _save,
              child: const Text(
                'Guardar Cambios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      await authVm.logout();
                      if (!mounted) {
                        return;
                      }
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
              child: const Text('Salir'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: const Color(0xFF9CA3AF),
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.keyboardType,
    this.prefixText,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onTap: onTap,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixText: prefixText,
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReadOnlyTile extends StatelessWidget {
  const _ReadOnlyTile({
    required this.label,
    required this.value,
    required this.helperText,
  });

  final String label;
  final String value;
  final String helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          helperText,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: const Color(0xFF9CA3AF)),
        ),
      ],
    );
  }
}

