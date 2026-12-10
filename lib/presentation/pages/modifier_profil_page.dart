import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/profile_service.dart';

class ModifierProfilPage extends StatefulWidget {
  final String nom;
  final String prenom;
  final String email;
  final String telephone;

  const ModifierProfilPage({
    super.key,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
  });

  @override
  State<ModifierProfilPage> createState() => _ModifierProfilPageState();
}

class _ModifierProfilPageState extends State<ModifierProfilPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  late final TextEditingController _nomController;
  late final TextEditingController _prenomController;
  late final TextEditingController _telephoneController;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.nom);
    _prenomController = TextEditingController(text: widget.prenom);
    _telephoneController = TextEditingController(text: widget.telephone);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Ce champ est obligatoire';
    }

    if (text.length < 2) {
      return 'Minimum 2 caractères';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Le téléphone est obligatoire';
    }

    if (!RegExp(r'^0[67][0-9]{8}$').hasMatch(text)) {
      return 'Numéro invalide (10 chiffres, commence par 06 ou 07)';
    }

    return null;
  }

  Future<void> _enregistrer() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await ProfileService.instance.updateProfile(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        telephone: _telephoneController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil modifié avec succès.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la modification : $e'),
          backgroundColor: AppTheme.terracotta,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _champ({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.terracotta),
          filled: true,
          fillColor: AppTheme.creme,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.caramel, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.beige,
      appBar: AppBar(
        backgroundColor: AppTheme.beige,
        centerTitle: true,
        title: const Text(
          'Modifier le profil',
          style: TextStyle(
            color: AppTheme.brunFonce,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),

              const CircleAvatar(
                radius: 42,
                backgroundColor: AppTheme.creme,
                child: Icon(
                  Icons.edit_outlined,
                  size: 42,
                  color: AppTheme.terracotta,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Mes informations',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.brunFonce,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Modifiez vos informations personnelles',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.terracotta),
              ),

              const SizedBox(height: 30),

              _champ(
                label: 'Nom',
                controller: _nomController,
                icon: Icons.person_outline,
                validator: _validateName,
              ),

              _champ(
                label: 'Prénom',
                controller: _prenomController,
                icon: Icons.badge_outlined,
                validator: _validateName,
              ),

              TextFormField(
                initialValue: widget.email,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Email universitaire',
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: AppTheme.terracotta,
                  ),
                  helperText: 'Adresse non modifiable',
                  filled: true,
                  fillColor: AppTheme.creme,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              _champ(
                label: 'Téléphone',
                controller: _telephoneController,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _isSaving ? null : _enregistrer,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Enregistrement...' : 'Enregistrer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.brunFonce,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                ),
              ),

              const SizedBox(height: 12),

              OutlinedButton(
                onPressed: _isSaving ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.terracotta,
                  side: const BorderSide(color: AppTheme.terracotta),
                  padding: const EdgeInsets.symmetric(vertical: 17),
                ),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
