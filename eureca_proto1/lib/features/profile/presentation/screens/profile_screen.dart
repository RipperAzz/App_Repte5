import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// User profile & personal details screen matching `Perfil d'usuari` mockup.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dniController = TextEditingController();
  final _childIdController = TextEditingController();

  int? _hydratedUserId;
  DateTime _birthDate = DateTime(1995, 1, 1);
  bool _saving = false;
  bool _linkingChild = false;
  bool _downloadingReport = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dniController.dispose();
    _childIdController.dispose();
    super.dispose();
  }

  void _syncControllersIfNeeded(
    int userId,
    String name,
    String email,
    String? dni,
    DateTime birthDate,
  ) {
    if (_hydratedUserId == userId) return;
    _hydratedUserId = userId;
    _nameController.text = name;
    _emailController.text = email;
    _dniController.text = dni ?? '';
    _birthDate = birthDate;
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1910),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(authProvider.notifier).updateUserProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        dni: _dniController.text.trim().toUpperCase(),
        birthDate: _birthDate,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Canvis desats correctament.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error desant canvis: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _linkChild() async {
    final childId = int.tryParse(_childIdController.text.trim());
    if (childId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introdueix un ID d’usuari vàlid.')),
      );
      return;
    }

    setState(() => _linkingChild = true);
    try {
      await ref.read(authProvider.notifier).linkChild(childId);
      _childIdController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Usuari #$childId vinculat correctament.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No s’ha pogut vincular: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _linkingChild = false);
    }
  }

  Future<void> _previewReport(int userId, String format) async {
    final config = ref.read(appConfigProvider);
    if (config.useMockApi) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Exportació ${format.toUpperCase()} disponible amb el servidor FastAPI actiu.',
          ),
        ),
      );
      return;
    }

    setState(() => _downloadingReport = true);
    try {
      final bytes = await ref
          .read(apiClientProvider)
          .getBytes('/reports/$userId/$format');
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Informe ${format.toUpperCase()} generat'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Text(
                format == 'csv'
                    ? utf8.decode(bytes, allowMalformed: true)
                    : 'PDF generat correctament (${bytes.length} bytes) des del servidor FastAPI.',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tancar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generant informe: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloadingReport = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).value;
    final user = session?.user;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    _syncControllersIfNeeded(
      user.id,
      user.name,
      user.email,
      user.dni,
      user.birthDate,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
      children: [
        const Text(
          "Perfil d'usuari",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Consulta i actualitza les dades del teu compte.',
          style: TextStyle(
            fontSize: 13.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider, width: 1.2),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.sagePill,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.account_circle_outlined,
                        color: AppTheme.sageText,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Dades personals',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.sagePill,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${user.age} anys · ID #${user.id}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.sageText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 16),
                const _FieldLabel("Nom d'usuari"),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: "Escriu el teu nom d'usuari",
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Introdueix el teu nom'
                      : null,
                ),
                const SizedBox(height: 14),
                const _FieldLabel('Correu electrònic'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'nom@exemple.cat',
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Correu invàlid'
                      : null,
                ),
                const SizedBox(height: 14),
                const _FieldLabel('DNI / NIE'),
                TextFormField(
                  controller: _dniController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: '12345678A',
                  ),
                  validator: (v) {
                    final cleaned = (v ?? '').trim().toUpperCase();
                    if (cleaned.isEmpty) return null;
                    final valid = RegExp(r'^[0-9XYZ]\d{7}[A-Z]$').hasMatch(cleaned);
                    if (!valid) {
                      return 'Format invàlid (ex. 12345678A)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                const Text(
                  'Introdueix 8 dígits i una lletra, sense espais.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                const _FieldLabel('Data de naixement'),
                InkWell(
                  onTap: _pickBirthDate,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy').format(_birthDate),
                      style: const TextStyle(fontSize: 14.5),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _saving ? null : _saveChanges,
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Desa els canvis'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Supervisió familiar (Pares i Fills)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Vincula un fill/pacient per rebre alertes vermelles i blaves en temps real.',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _childIdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'ID del fill/usuari (ex. 2)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _linkingChild ? null : _linkChild,
                    child: const Text('Vincular'),
                  ),
                ],
              ),
              if (user.children.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Fills / usuaris supervisats:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                for (final child in user.children)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline_rounded),
                    title: Text('${child.name} (#${child.id})'),
                    subtitle: Text('${child.email} · ${child.age} anys'),
                  ),
              ],
              if (user.parents.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Tutors vinculats:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 6),
                for (final parent in user.parents)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.verified_user_outlined),
                    title: Text('${parent.name} (#${parent.id})'),
                    subtitle: Text(parent.email),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informes de salut',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Exporta les lectures i alertes amb format DD/MM/YYYY [HH:MM:SS].',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _downloadingReport
                          ? null
                          : () => _previewReport(user.id, 'csv'),
                      icon: const Icon(Icons.table_chart_outlined, size: 18),
                      label: const Text('Exportar CSV'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _downloadingReport
                          ? null
                          : () => _previewReport(user.id, 'pdf'),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Exportar PDF'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await ref.read(authProvider.notifier).logout();
            if (context.mounted) {
              context.go('/login');
            }
          },
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Tancar sessió'),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
