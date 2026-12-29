import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/coffee_supply_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/failure_banner.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _showEditServerDialog(
    BuildContext context,
    AuthProvider auth,
  ) async {
    final controller = TextEditingController(text: auth.apiBaseUrl);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('URL Server REST'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Base URL',
            hintText: 'http://127.0.0.1:8080',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.isNotEmpty) {
      await auth.updateApiBaseUrl(updated);
      if (context.mounted && auth.session != null) {
        await context
            .read<CoffeeSupplyProvider>()
            .syncWithServer(auth.session!.token);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final supply = context.watch<CoffeeSupplyProvider>();
    final session = auth.session;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            'Akun & Sinkronisasi',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.espressoDark,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (supply.lastFailure != null) ...[
                FailureBanner(
                  failure: supply.lastFailure!,
                  onRetry: session == null
                      ? null
                      : () => supply.syncWithServer(session.token),
                  onRelogin: () => auth.logout(reason: supply.lastFailure),
                  onDismiss: supply.clearFailure,
                ),
                const SizedBox(height: 16),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: AppTheme.espresso,
                        child: Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session?.businessName ?? 'Pengguna',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              session?.email ?? '-',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppTheme.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Sinkronisasi & Server',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'URL Server: ${auth.apiBaseUrl}',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Antrean offline belum tersinkron: ${supply.pendingSyncCount} operasi',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: supply.pendingSyncCount > 0
                              ? Colors.orange.shade800
                              : Colors.green.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: supply.isSyncing || session == null
                                ? null
                                : () => supply.syncWithServer(session.token),
                            icon: supply.isSyncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              supply.isSyncing
                                  ? 'Menyinkronkan...'
                                  : 'Sinkronkan Sekarang',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _showEditServerDialog(context, auth),
                            icon: const Icon(Icons.link, size: 18),
                            label: const Text('Ubah URL Server'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Uji Ketahanan Sesi (G2)',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gunakan tombol ini untuk mensimulasikan token rusak/kedaluwarsa agar server mengembalikan 401 Unauthorized.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppTheme.mutedText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await auth.corruptTokenForTesting();
                          if (context.mounted && auth.session != null) {
                            await supply.syncWithServer(auth.session!.token);
                          }
                        },
                        icon: const Icon(Icons.key_off_outlined, size: 18),
                        label: const Text('Simulasi Token Rusak (Uji 401)'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await supply.initializeForSession(null);
                    await auth.logout();
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Keluar dari Akun'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
