import 'package:flutter/material.dart';

import '../models/khata_models.dart';
import '../services/khata_store.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PayoutsScreen extends StatefulWidget {
  const PayoutsScreen({super.key});

  @override
  State<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends State<PayoutsScreen> {
  String _search = '';
  String _category = 'All';
  String _sort = 'highest';

  static const _categories = [
    'All',
    'Wages/Staff',
    'Family',
    'Service',
    'Donation/Help',
    'Gift',
    'Other',
  ];

  void _openGiveMoneyModal(BuildContext context, {String? presetId}) {
    final store = KhataScope.of(context);
    var mode = presetId != null || store.recipients.isNotEmpty
        ? 'existing'
        : 'new';
    String? selectedId =
        presetId ?? (store.recipients.isNotEmpty ? store.recipients.first.id : null);
    String category = 'Wages/Staff';
    String method = 'Cash';
    bool deduct = true;
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${store.t('giveMoney')} (${store.t('notBaki')})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.payoutAmber,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'existing',
                      label: Text(store.t('existingPerson')),
                    ),
                    ButtonSegment(
                      value: 'new',
                      label: Text(store.t('newPerson')),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) =>
                      setModalState(() => mode = s.first),
                ),
                const SizedBox(height: 10),
                if (mode == 'existing' && store.recipients.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: selectedId,
                    decoration: const InputDecoration(labelText: 'Recipient'),
                    items: store.recipients
                        .map(
                          (r) => DropdownMenuItem(
                            value: r.id,
                            child: Text('${r.name} (${r.category})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedId = v),
                  )
                else
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Recipient Full Name'),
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
                        initialValue: category,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .where((c) => c != 'All')
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setModalState(
                            () => category = v ?? 'Wages/Staff'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: method,
                        decoration: const InputDecoration(labelText: 'Method'),
                        items: ['Cash', 'bKash', 'Nagad', 'Bank']
                            .map((m) =>
                                DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => method = v ?? 'Cash'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Purpose / Note',
                    hintText: 'e.g. Weekly wage / family support',
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(store.t('deductCash'),
                      style: const TextStyle(fontSize: 12.5)),
                  value: deduct,
                  onChanged: (v) => setModalState(() => deduct = v),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.payoutAmber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                    if (amt <= 0) return;
                    if (mode == 'new' && nameCtrl.text.trim().isEmpty) return;
                    store.addPayout(
                      recipientId: mode == 'existing' ? selectedId : null,
                      recipientName: mode == 'new' ? nameCtrl.text.trim() : null,
                      category: category,
                      amount: amt,
                      method: method,
                      note: noteCtrl.text.trim(),
                      date: todayIso(),
                      deductFromCash: deduct,
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: Text(store.t('save'),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openBulkPaySheet(BuildContext context) {
    final store = KhataScope.of(context);
    final selected = <String, TextEditingController>{};
    final equalCtrl = TextEditingController(text: '1000');
    String method = 'Cash';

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  store.t('bulkPay'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.payoutAmber,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: equalCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Equal Amount (৳)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: () {
                        for (final c in selected.values) {
                          c.text = equalCtrl.text.trim();
                        }
                        setModalState(() {});
                      },
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: const InputDecoration(labelText: 'Method'),
                  items: ['Cash', 'bKash', 'Nagad', 'Bank']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setModalState(() => method = v ?? 'Cash'),
                ),
                const SizedBox(height: 8),
                ...store.recipients.map((r) {
                  final checked = selected.containsKey(r.id);
                  return CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: checked,
                    title: Text(r.name),
                    secondary: checked
                        ? SizedBox(
                            width: 90,
                            child: TextField(
                              controller: selected[r.id],
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                isDense: true,
                                prefixText: '৳',
                              ),
                            ),
                          )
                        : null,
                    onChanged: (v) {
                      setModalState(() {
                        if (v == true) {
                          selected[r.id] =
                              TextEditingController(text: equalCtrl.text);
                        } else {
                          selected.remove(r.id)?.dispose();
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.payoutAmber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    for (final entry in selected.entries) {
                      final amt = double.tryParse(entry.value.text.trim()) ?? 0;
                      if (amt > 0) {
                        store.addPayout(
                          recipientId: entry.key,
                          amount: amt,
                          method: method,
                          note: 'Bulk payout',
                          date: todayIso(),
                          deductFromCash: true,
                        );
                      }
                    }
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Save All Selected Payouts'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPersonHistory(BuildContext context, PayoutRecipient person) {
    final store = KhataScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ListenableBuilder(
        listenable: store,
        builder: (ctx, _) {
          final current = store.recipients.firstWhere(
            (r) => r.id == person.id,
            orElse: () => person,
          );
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            builder: (ctx, scrollCtrl) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            Color(current.colorValue).withValues(alpha: 0.2),
                        child: Text(
                          initialsOf(current.name),
                          style: TextStyle(
                            color: Color(current.colorValue),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${current.category} • ${store.t('notBaki')}',
                              style: const TextStyle(
                                  color: AppTheme.payoutAmber, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        fmtTaka(current.totalGiven),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.payoutAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: current.entries.length,
                      itemBuilder: (_, i) {
                        final en = current.entries[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: KhataCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(en.purpose,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(
                                        '${en.date} • ${en.method} • ${en.khata}',
                                        style: const TextStyle(
                                            fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  fmtTakaShort(en.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.payoutAmber,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppTheme.expenseRed, size: 20),
                                  onPressed: () =>
                                      store.deletePayoutEntry(current.id, en.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.payoutAmber,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _openGiveMoneyModal(context, presetId: current.id);
                          },
                          child: Text(store.t('giveAgain')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => PdfService.exportPersonSlip(current),
                          icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                          label: Text(store.t('pdfSlip')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final list = store.recipients.where((p) {
      final matchesQ = p.name.toLowerCase().contains(_search.toLowerCase());
      final matchesC = _category == 'All' || p.category == _category;
      return matchesQ && matchesC;
    }).toList();

    if (_sort == 'highest') {
      list.sort((a, b) => b.totalGiven.compareTo(a.totalGiven));
    } else {
      list.sort((a, b) => (b.lastEntry?.date ?? '')
          .compareTo(a.lastEntry?.date ?? ''));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        KhataCard(
          color: AppTheme.payoutAmber.withValues(alpha: 0.14),
          borderColor: AppTheme.payoutAmber.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.t('payoutBanner'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.payoutAmber,
                ),
              ),
              const SizedBox(height: 4),
              Text(store.t('payoutSub'), style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _kpiCard(store.t('totalGiven'), fmtTakaShort(store.totalPayouts), AppTheme.payoutAmber)),
            const SizedBox(width: 8),
            Expanded(child: _kpiCard(store.t('peoplePaid'), '${store.paidPeopleCount}', null)),
            const SizedBox(width: 8),
            Expanded(child: _kpiCard(store.t('payments'), '${store.totalPayoutEntriesCount}', null)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.payoutAmber,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => _openGiveMoneyModal(context),
                child: Text(store.t('giveMoney'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openBulkPaySheet(context),
                icon: const Icon(Icons.group_add_rounded, size: 18),
                label: Text(store.t('bulkPay')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: store.t('searchPeople'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ActionChip(
              label: Text(
                _sort == 'highest' ? store.t('sortHighest') : store.t('sortRecent'),
              ),
              onPressed: () => setState(
                () => _sort = _sort == 'highest' ? 'recent' : 'highest',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final c = _categories[i];
              return ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 11.5)),
                selected: _category == c,
                selectedColor: AppTheme.payoutAmber,
                onSelected: (_) => setState(() => _category = c),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ...list.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              onTap: () => _openPersonHistory(context, p),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: Color(p.colorValue).withValues(alpha: 0.2),
                    child: Text(
                      initialsOf(p.name),
                      style: TextStyle(
                        color: Color(p.colorValue),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14)),
                        Text(
                          '${p.category} • ${p.entries.length} times • Last: ${p.lastEntry?.date ?? '—'}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fmtTakaShort(p.totalGiven),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.payoutAmber,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        store.t('notBaki'),
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, Color? color) {
    return KhataCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Column(
        children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
