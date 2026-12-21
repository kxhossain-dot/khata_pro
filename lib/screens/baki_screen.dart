import 'package:flutter/material.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class BakiScreen extends StatelessWidget {
  const BakiScreen({super.key});

  void _openAddBaki(BuildContext context) {
    final store = KhataScope.of(context);
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var type = 'pabo';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                store.t('addBaki'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                      value: 'pabo', label: Text(store.t('receivable'))),
                  ButtonSegment(value: 'debo', label: Text(store.t('payable'))),
                ],
                selected: {type},
                onSelectionChanged: (s) => setModalState(() => type = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Person / Store'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (৳)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                  if (nameCtrl.text.trim().isEmpty || amt <= 0) return;
                  store.addBaki(
                    name: nameCtrl.text.trim(),
                    type: type,
                    amount: amt,
                    note: noteCtrl.text.trim(),
                    date: todayIso(),
                  );
                  Navigator.of(ctx).pop();
                },
                child: Text(store.t('save')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        KhataCard(
          color: AppTheme.expenseRed.withValues(alpha: 0.1),
          borderColor: AppTheme.expenseRed.withValues(alpha: 0.32),
          child: Text(
            store.t('bakiBanner'),
            style: const TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KhataCard(
                color: AppTheme.incomeGreen.withValues(alpha: 0.12),
                borderColor: AppTheme.incomeGreen.withValues(alpha: 0.38),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.t('receivable'),
                        style: const TextStyle(
                            fontSize: 11.5, color: AppTheme.incomeGreen)),
                    const SizedBox(height: 4),
                    Text(fmtTakaShort(store.totalPabo),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.incomeGreen)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KhataCard(
                color: AppTheme.expenseRed.withValues(alpha: 0.12),
                borderColor: AppTheme.expenseRed.withValues(alpha: 0.38),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.t('payable'),
                        style: const TextStyle(
                            fontSize: 11.5, color: AppTheme.expenseRed)),
                    const SizedBox(height: 4),
                    Text(fmtTakaShort(store.totalDebo),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.expenseRed)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _openAddBaki(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(store.t('addBaki')),
        ),
        const SizedBox(height: 12),
        ...store.bakiList.map((b) {
          final col =
              b.type == 'pabo' ? AppTheme.incomeGreen : AppTheme.expenseRed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Checkbox(
                    value: b.settled,
                    onChanged: (_) => store.toggleBakiSettled(b.id),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            decoration:
                                b.settled ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        Text(
                          '${b.note} • ${b.date}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    fmtTakaShort(b.amount),
                    style: TextStyle(fontWeight: FontWeight.w800, color: col),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppTheme.expenseRed, size: 19),
                    onPressed: () => store.deleteBaki(b.id),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
