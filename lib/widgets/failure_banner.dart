import 'package:flutter/material.dart';

import '../core/app_failure.dart';

class FailureBanner extends StatelessWidget {
  const FailureBanner({
    super.key,
    required this.failure,
    this.onRetry,
    this.onRelogin,
    this.onDismiss,
  });

  final AppFailure failure;
  final VoidCallback? onRetry;
  final VoidCallback? onRelogin;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final Color bgColor;
    final Color borderColor;
    final Color iconColor;
    final IconData icon;

    switch (failure.type) {
      case FailureType.network:
        bgColor = Colors.orange.shade50;
        borderColor = Colors.orange.shade300;
        iconColor = Colors.orange.shade800;
        icon = Icons.wifi_off_rounded;
      case FailureType.sessionExpired:
        bgColor = Colors.red.shade50;
        borderColor = Colors.red.shade300;
        iconColor = Colors.red.shade800;
        icon = Icons.lock_clock_outlined;
      case FailureType.validationOrRejected:
        bgColor = Colors.amber.shade50;
        borderColor = Colors.amber.shade400;
        iconColor = Colors.amber.shade900;
        icon = Icons.error_outline_rounded;
      case FailureType.serverError:
        bgColor = Colors.deepOrange.shade50;
        borderColor = Colors.deepOrange.shade300;
        iconColor = Colors.deepOrange.shade800;
        icon = Icons.dns_outlined;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      failure.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: iconColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      failure.message,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (failure.type == FailureType.sessionExpired &&
                  onRelogin != null)
                FilledButton.icon(
                  onPressed: onRelogin,
                  icon: const Icon(Icons.login_rounded, size: 16),
                  label: const Text('Masuk Ulang'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              if (failure.type != FailureType.sessionExpired &&
                  onRetry != null)
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Coba Lagi'),
                ),
              if (onDismiss != null)
                TextButton(
                  onPressed: onDismiss,
                  child: const Text('Tutup'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
