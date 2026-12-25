import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../preferences/domain/entities/app_preferences.dart';
import '../../../preferences/presentation/providers/preferences_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Token sesi akan dihapus dari perangkat. API key AI yang tersimpan '
          'tetap dipertahankan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authStateProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preferences =
        ref.watch(preferencesProvider).asData?.value ?? const AppPreferences();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth > 760
              ? (constraints.maxWidth - 720) / 2
              : 20.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          'MP',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mahasiswa Polinema',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'mahasiswa@polinema.ac.id',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Akun demo',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _SectionTitle(title: 'Preferensi'),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: preferences.darkMode,
                      onChanged: (value) => ref
                          .read(preferencesProvider.notifier)
                          .setDarkMode(value),
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Mode gelap'),
                      subtitle: const Text(
                        'Nyaman dibaca di malam hari, tersimpan di perangkat.',
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      value: preferences.notificationsEnabled,
                      onChanged: (value) => ref
                          .read(preferencesProvider.notifier)
                          .setNotificationsEnabled(value),
                      secondary: const Icon(
                        Icons.notifications_active_outlined,
                      ),
                      title: const Text('Notifikasi pengumuman'),
                      subtitle: const Text(
                        'Preferensi lokal. Push FCM belum aktif di versi demo.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _SectionTitle(title: 'Keamanan & privasi'),
              const SizedBox(height: 8),
              const Card(
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.shield_outlined,
                      title: 'Sesi aman',
                      subtitle: 'Token login disimpan di secure storage.',
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16),
                    _InfoTile(
                      icon: Icons.backup_outlined,
                      title: 'Backup dinonaktifkan',
                      subtitle: 'Data lokal tidak dicadangkan ke cloud.',
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16),
                    _InfoTile(
                      icon: Icons.key_outlined,
                      title: 'API key AI terpisah',
                      subtitle:
                          'Disimpan di secure storage, tidak ikut terhapus '
                          'saat logout.',
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16),
                    _InfoTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Input sensitif ditolak',
                      subtitle:
                          'NIK, nomor telepon, dan email tidak dikirim ke AI.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _SectionTitle(title: 'Tentang aplikasi'),
              const SizedBox(height: 8),
              const Card(
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.campaign_rounded,
                      title: 'Campus Notify',
                      subtitle: 'Versi 1.1.0 (2) · Final Project Expo',
                    ),
                    Divider(height: 1, indent: 16, endIndent: 16),
                    _InfoTile(
                      icon: Icons.science_outlined,
                      title: 'Data demo',
                      subtitle:
                          'Autentikasi dan pengumuman masih mock lokal; '
                          'belum terhubung backend produksi.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
                  minimumSize: const Size.fromHeight(50),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari akun'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle),
    );
  }
}
