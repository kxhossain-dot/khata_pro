import 'package:flutter/material.dart';

import '../models/khata_models.dart';
import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/calculator_sheet.dart';
import '../widgets/common_widgets.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  void _openAddTxModal(BuildContext context, String type) {
    final store = KhataScope.of(context);
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String method = 'Cash';
    String category = type == 'in' ? 'Income' : 'Expense';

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
                type == 'in' ? store.t('addCashIn') : store.t('addExpense'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color:
                      type == 'in' ? AppTheme.incomeGreen : AppTheme.expenseRed,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title / Reason'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount (৳)'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: method,
                      decoration: const InputDecoration(labelText: 'Method'),
                      items: ['Cash', 'bKash', 'Nagad', 'Bank']
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => method = v ?? 'Cash'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: (type == 'in'
                              ? ['Income']
                              : ['Expense', 'Bills'])
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => setModalState(
                        () => category = v ?? (type == 'in' ? 'Income' : 'Expense'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                  if (amt <= 0) return;
                  store.addTransaction(
                    title: titleCtrl.text.trim().isEmpty
                        ? (type == 'in' ? 'Cash In' : 'Expense')
                        : titleCtrl.text.trim(),
                    category: category,
                    method: method,
                    type: type,
                    amount: amt,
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
    switch (store.settings.homeLayout) {
      case HomeLayoutChoice.ledger:
        return _buildLedgerLayout(context, store);
      case HomeLayoutChoice.calc:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _heroBalanceCard(context, store),
            const SizedBox(height: 14),
            const CalculatorPanel(),
            const SizedBox(height: 14),
            _recentTxSection(context, store, limit: 4),
          ],
        );
      case HomeLayoutChoice.multi:
        return _buildMultiDeckLayout(context, store);
      case HomeLayoutChoice.bento:
        return _buildBentoLayout(context, store);
    }
  }

  Widget _heroBalanceCard(BuildContext context, KhataStore store) {
    final accent = AppTheme.accentOf(store.settings.accentKey);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [accent.dark, const Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                store.t('netBalance'),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  store.settings.activeKhata,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            fmtTaka(store.netBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.18), height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${store.t('cashIn')}: ${fmtTakaShort(store.totalCashIn)}',
                style: const TextStyle(
                  color: Color(0xFF6EE7B7),
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              Text(
                '${store.t('cashOut')}: ${fmtTakaShort(store.totalCashOut)}',
                style: const TextStyle(
                  color: Color(0xFFFDA4AF),
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBentoLayout(BuildContext context, KhataStore store) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _heroBalanceCard(context, store),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.incomeGreen.withValues(alpha: 0.16),
                  foregroundColor: AppTheme.incomeGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => _openAddTxModal(context, 'in'),
                icon: const Icon(Icons.south_rounded, size: 18),
                label: Text(store.t('addCashIn'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.expenseRed.withValues(alpha: 0.16),
                  foregroundColor: AppTheme.expenseRed,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => _openAddTxModal(context, 'out'),
                icon: const Icon(Icons.north_rounded, size: 18),
                label: Text(store.t('addExpense'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.42,
          children: [
            KhataCard(
              color: AppTheme.payoutAmber.withValues(alpha: 0.12),
              borderColor: AppTheme.payoutAmber.withValues(alpha: 0.45),
              onTap: () => onNavigateTab(1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          store.t('peoplePayouts'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.payoutAmber,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.payoutAmber,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          store.t('notBaki'),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    fmtTakaShort(store.totalPayouts),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${store.paidPeopleCount} people • ${store.totalPayoutEntriesCount} times',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            KhataCard(
              onTap: () => onNavigateTab(2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    store.t('bakiUdhar'),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fmtTakaShort(store.totalPabo),
                        style: const TextStyle(
                          color: AppTheme.incomeGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        fmtTakaShort(store.totalDebo),
                        style: const TextStyle(
                          color: AppTheme.expenseRed,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(store.t('receivable'),
                          style: const TextStyle(
                              fontSize: 9.5, color: Colors.grey)),
                      Text(store.t('payable'),
                          style: const TextStyle(
                              fontSize: 9.5, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _recentTxSection(context, store),
      ],
    );
  }

  Widget _buildLedgerLayout(BuildContext context, KhataStore store) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _heroBalanceCard(context, store),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _openAddTxModal(context, 'in'),
                child: Text(store.t('addCashIn')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => _openAddTxModal(context, 'out'),
                child: Text(store.t('addExpense')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.payoutAmber,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => onNavigateTab(1),
                child: Text(store.t('giveMoney')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: Text('Entry',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            ),
            SizedBox(
              width: 78,
              child: Text('Cash In',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.incomeGreen)),
            ),
            SizedBox(
              width: 78,
              child: Text('Cash Out',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.expenseRed)),
            ),
          ],
        ),
        const Divider(),
        ...store.transactions.map(
          (tx) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: KhataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tx.title,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        Text('${tx.date} • ${tx.khata} • ${tx.method}',
                            style: const TextStyle(
                                fontSize: 10.5, color: Colors.grey)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 78,
                    child: Text(
                      tx.type == 'in' ? fmtTakaShort(tx.amount) : '—',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: AppTheme.incomeGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 78,
                    child: Text(
                      tx.type == 'out' ? fmtTakaShort(tx.amount) : '—',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: tx.category == 'Payout'
                            ? AppTheme.payoutAmber
                            : AppTheme.expenseRed,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMultiDeckLayout(BuildContext context, KhataStore store) {
    final accent = Theme.of(context).colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: store.khatas.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final k = store.khatas[i];
              final active = k == store.settings.activeKhata;
              final bal = store.transactions
                  .where((t) => t.khata == k)
                  .fold<double>(
                    0,
                    (s, t) => s + (t.type == 'in' ? t.amount : -t.amount),
                  );
              return SizedBox(
                width: 146,
                child: KhataCard(
                  borderColor: active ? accent : null,
                  onTap: () => store.updateSettings(
                    store.settings.copyWith(activeKhata: k),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(k,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: active ? accent : null)),
                      const SizedBox(height: 4),
                      Text(fmtTakaShort(bal),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _heroBalanceCard(context, store),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            _deckTile(Icons.south_rounded, 'Cash In', AppTheme.incomeGreen,
                () => _openAddTxModal(context, 'in')),
            _deckTile(Icons.north_rounded, 'Expense', AppTheme.expenseRed,
                () => _openAddTxModal(context, 'out')),
            _deckTile(Icons.groups_rounded, 'Payouts', AppTheme.payoutAmber,
                () => onNavigateTab(1)),
            _deckTile(Icons.menu_book_rounded, 'Baki', Colors.indigoAccent,
                () => onNavigateTab(2)),
          ],
        ),
        const SizedBox(height: 14),
        _recentTxSection(context, store),
      ],
    );
  }

  Widget _deckTile(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return KhataCard(
      padding: const EdgeInsets.all(8),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _recentTxSection(BuildContext context, KhataStore store, {int limit = 8}) {
    final list = store.transactions.take(limit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          store.t('recentTx'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...list.map((tx) {
          final col = tx.type == 'in'
              ? AppTheme.incomeGreen
              : (tx.category == 'Payout'
                  ? AppTheme.payoutAmber
                  : AppTheme.expenseRed);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: col.withValues(alpha: 0.16),
                    child: Icon(
                      tx.type == 'in'
                          ? Icons.south_rounded
                          : Icons.north_rounded,
                      color: col,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        Text(
                          '${tx.khata} • ${tx.method} • ${tx.date}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tx.type == 'in' ? '+' : '-'}${fmtTakaShort(tx.amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: col,
                      fontSize: 13.5,
                    ),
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
