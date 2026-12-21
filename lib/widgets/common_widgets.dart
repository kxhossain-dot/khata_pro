import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';

final _takaFmt = NumberFormat('#,##,##0.##', 'en_IN');

String fmtTaka(num value) => '৳${_takaFmt.format(value)}';

String fmtTakaShort(num value) =>
    '৳${NumberFormat('#,##,##0', 'en_IN').format(value.round())}';

String todayIso() {
  final n = DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

String initialsOf(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final chars = parts.first.characters.take(2).toString();
    return chars.toUpperCase();
  }
  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}

class KhataCard extends StatelessWidget {
  const KhataCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderColor,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: color,
      shape: borderColor == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderColor!),
            ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: card,
    );
  }
}

/// Interactive cloud backup indicator displayed inside the main AppBar.
class CloudStatusPill extends StatelessWidget {
  const CloudStatusPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final Color fg;
    final IconData icon;
    final String label;

    switch (store.syncState) {
      case 'synced':
        fg = AppTheme.incomeGreen;
        icon = Icons.cloud_done_rounded;
        label = store.t('cloudSynced');
      case 'pending':
        fg = AppTheme.payoutAmber;
        icon = Icons.cloud_upload_rounded;
        label = store.t('cloudPending');
      case 'syncing':
        fg = Theme.of(context).colorScheme.primary;
        icon = Icons.sync_rounded;
        label = store.t('cloudSyncing');
      default:
        fg = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
        icon = Icons.cloud_outlined;
        label = store.t('cloudLocal');
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: fg.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: fg.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
