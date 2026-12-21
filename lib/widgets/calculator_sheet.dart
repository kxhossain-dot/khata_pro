import 'package:flutter/material.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

Future<void> showCalculatorSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: SingleChildScrollView(child: CalculatorPanel(inSheet: true)),
    ),
  );
}

class CalculatorPanel extends StatefulWidget {
  const CalculatorPanel({super.key, this.inSheet = false});

  final bool inSheet;

  @override
  State<CalculatorPanel> createState() => _CalculatorPanelState();
}

class _CalculatorPanelState extends State<CalculatorPanel> {
  String _expr = '0';
  String _mode = 'expense'; // expense | income | give
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _tapKey(String k) {
    const ops = ['÷', '×', '-', '+'];
    setState(() {
      if (k == 'C') {
        _expr = '0';
      } else if (k == 'BS') {
        _expr = _expr.length > 1 ? _expr.substring(0, _expr.length - 1) : '0';
      } else if (k == '=') {
        final v = KhataStore.evaluateExpression(_expr);
        _expr = v == v.roundToDouble() ? v.round().toString() : v.toString();
      } else if (ops.contains(k)) {
        final last = _expr.isEmpty ? '' : _expr[_expr.length - 1];
        _expr = ops.contains(last)
            ? '${_expr.substring(0, _expr.length - 1)}$k'
            : '$_expr$k';
      } else if (k == '.') {
        final parts = _expr.split(RegExp(r'[÷×\-+]'));
        if (!parts.last.contains('.')) _expr += '.';
      } else {
        _expr = _expr == '0' ? k : '$_expr$k';
      }
    });
  }

  void _save() {
    final store = KhataScope.of(context);
    final amount = KhataStore.evaluateExpression(_expr);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount (৳).')),
      );
      return;
    }

    if (_mode == 'give') {
      final recipient = _nameCtrl.text.trim().isEmpty
          ? 'Quick Recipient'
          : _nameCtrl.text.trim();
      store.addPayout(
        recipientName: recipient,
        category: 'Other',
        amount: amount,
        method: 'Cash',
        note: _noteCtrl.text.trim().isEmpty
            ? 'Quick calculator payout'
            : _noteCtrl.text.trim(),
        date: todayIso(),
        deductFromCash: true,
      );
    } else {
      final isIn = _mode == 'income';
      store.addTransaction(
        title: _noteCtrl.text.trim().isEmpty
            ? (isIn ? 'Quick Cash In' : 'Quick Expense')
            : _noteCtrl.text.trim(),
        category: isIn ? 'Income' : 'Expense',
        method: 'Cash',
        type: isIn ? 'in' : 'out',
        amount: amount,
        date: todayIso(),
      );
    }

    setState(() {
      _expr = '0';
      _nameCtrl.clear();
      _noteCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved ${fmtTakaShort(amount)}!')),
    );
    if (widget.inSheet) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    final keys = [
      '7', '8', '9', '÷',
      '4', '5', '6', '×',
      '1', '2', '3', '-',
      'C', '0', '.', '+',
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.inSheet) ...[
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            store.t('quickCalc'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
        ],
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'expense', label: Text('Expense')),
            ButtonSegment(value: 'income', label: Text('Income')),
            ButtonSegment(value: 'give', label: Text('Give Person')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 10),
        if (_mode == 'give') ...[
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(hintText: 'Recipient name (Not Baki)'),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: _noteCtrl,
          decoration: const InputDecoration(hintText: 'Short note (optional)'),
        ),
        const SizedBox(height: 10),
        KhataCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Text(
                '৳',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _expr,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _tapKey('BS'),
                icon: const Icon(Icons.backspace_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.55,
          children: keys.map((k) {
            final isOp = ['÷', '×', '-', '+'].contains(k);
            return FilledButton.tonal(
              onPressed: () => _tapKey(k),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                k,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: k == 'C'
                      ? AppTheme.expenseRed
                      : (isOp ? accent : null),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 74,
              height: 48,
              child: FilledButton.tonal(
                onPressed: () => _tapKey('='),
                child: const Text('=', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        _mode == 'give' ? AppTheme.payoutAmber : accent,
                    foregroundColor:
                        _mode == 'give' ? Colors.black : Colors.white,
                  ),
                  onPressed: _save,
                  child: Text(
                    store.t('saveToKhata'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
