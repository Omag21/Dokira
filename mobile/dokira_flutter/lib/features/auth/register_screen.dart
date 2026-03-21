import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.initialRole});

  final UserRole initialRole;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _selectedRole;

  final _fields = <String, TextEditingController>{
    'nom': TextEditingController(),
    'prenom': TextEditingController(),
    'email': TextEditingController(),
    'password': TextEditingController(),
    'confirm_password': TextEditingController(),
    'telephone': TextEditingController(),
    'specialite': TextEditingController(),
    'numero_ordre': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _requiredForRole(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return ['nom', 'prenom', 'email', 'password', 'confirm_password', 'telephone'];
      case UserRole.medecin:
        return [
          'nom',
          'prenom',
          'email',
          'password',
          'confirm_password',
          'telephone',
          'specialite',
          'numero_ordre',
        ];
      case UserRole.admin:
        return ['nom', 'prenom', 'email', 'password', 'confirm_password'];
    }
  }

  Future<void> _submit() async {
    final requiredFields = _requiredForRole(_selectedRole);
    if (!_formKey.currentState!.validate()) return;

    final payload = <String, dynamic>{};
    for (final key in requiredFields) {
      payload[key] = _fields[key]!.text.trim();
    }

    final auth = context.read<AuthController>();
    final ok = await auth.register(role: _selectedRole, payload: payload);

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inscription envoyée avec succès.')),
      );
      Navigator.of(context).pop();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.error ?? 'Échec inscription')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final requiredFields = _requiredForRole(_selectedRole);

    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<UserRole>(
                        segments: UserRole.values
                            .map((role) => ButtonSegment<UserRole>(
                                  value: role,
                                  label: Text(role.label),
                                ))
                            .toList(),
                        selected: {_selectedRole},
                        onSelectionChanged: (selection) {
                          setState(() => _selectedRole = selection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      ...requiredFields.map(
                        (key) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TextFormField(
                            controller: _fields[key],
                            obscureText: key.contains('password'),
                            keyboardType: key == 'email'
                                ? TextInputType.emailAddress
                                : (key == 'telephone' ? TextInputType.phone : TextInputType.text),
                            decoration: InputDecoration(
                              labelText: key,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return '$key requis';
                              }
                              if (key == 'confirm_password' &&
                                  v != _fields['password']!.text) {
                                return 'Les mots de passe ne correspondent pas';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: auth.isLoading ? null : _submit,
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Valider inscription'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

