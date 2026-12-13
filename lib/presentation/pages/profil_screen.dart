
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'modifier_profil_page.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mon Profil')),
        body: const Center(
          child: Text('Veuillez vous connecter pour voir votre profil.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.beige,
      appBar: AppBar(
        backgroundColor: AppTheme.beige,
        title: const Text(
          'Mon Profil',
          style: TextStyle(
            color: AppTheme.brunFonce,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder(
        stream: ProfileService.instance.getProfile(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Impossible de charger le profil.'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text('Profil introuvable.'),
            );
          }

          final data = snapshot.data!.data() ?? {};

          final nom = (data['nom'] ?? '').toString();
          final prenom = (data['prenom'] ?? '').toString();
          final email = (data['email'] ?? user.email ?? '').toString();
          final telephone = (data['telephone'] ?? '').toString();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),

                const CircleAvatar(
                  radius: 43,
                  backgroundColor: AppTheme.creme,
                  child: Icon(
                    Icons.person_outline,
                    size: 48,
                    color: AppTheme.terracotta,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  '$prenom $nom'.trim().isEmpty
                      ? 'Étudiant UniMarket'
                      : '$prenom $nom'.trim(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.brunFonce,
                  ),
                ),

                const SizedBox(height: 28),

                _ProfileField(
                  icon: Icons.person_outline,
                  label: 'Nom',
                  value: nom,
                ),

                _ProfileField(
                  icon: Icons.badge_outlined,
                  label: 'Prénom',
                  value: prenom,
                ),

                _ProfileField(
                  icon: Icons.email_outlined,
                  label: 'Email universitaire',
                  value: email,
                ),

                _ProfileField(
                  icon: Icons.phone_outlined,
                  label: 'Téléphone',
                  value: telephone,
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ModifierProfilPage(
                          nom: nom,
                          prenom: prenom,
                          email: email,
                          telephone: telephone,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier le profil'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.brunFonce,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      await AuthService.instance.signOut();

                      if (!context.mounted) return;

                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/bienvenue',
                        (route) => false,
                      );
                    } catch (_) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Erreur lors de la déconnexion.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.terracotta,
                    side: const BorderSide(
                      color: AppTheme.terracotta,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.creme,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.terracotta),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.terracotta,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.trim().isEmpty ? 'Non renseigné' : value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.brunFonce,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
