import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final exp = store.totalDailyExpensesOnly;
    final payouts = store.totalPayouts;
    final bills = store.totalBillsOnly;
    final sav = store.totalSavingsSaved;
    final total = math.max(1.0, exp + payouts + bills + sav);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          store.t('analyticsTitle'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        KhataCard(
          child: Row(
            children: [
              SizedBox(
                width: 122,
                height: 122,
                child: CustomPaint(
                  painter: _DonutPainter(
                    segments: [
                      _Segment(exp, AppTheme.expenseRed),
                      _Segment(payouts, AppTheme.payoutAmber),
                      _Segment(bills, AppTheme.billsCyan),
                      _Segment(sav, AppTheme.incomeGreen),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _legendRow('Expenses', exp / total, AppTheme.expenseRed),
                    _legendRow(
                        'People Payouts', payouts / total, AppTheme.payoutAmber),
                    _legendRow('Bills & Rent', bills / total, AppTheme.billsCyan),
                    _legendRow('Savings', sav / total, AppTheme.incomeGreen),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          store.t('monthlyBudgets'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...store.budgets.map((b) {
          final used = b.category == 'Payout'
              ? payouts
              : (b.category == 'Bills' ? bills : exp);
          final ratio = (used / math.max(1.0, b.limit)).clamp(0.0, 1.0);
          final col = b.category == 'Payout'
              ? AppTheme.payoutAmber
              : (b.category == 'Bills'
                  ? AppTheme.billsCyan
                  : AppTheme.expenseRed);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(b.category,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                          '${fmtTakaShort(used)} / ${fmtTakaShort(b.limit)}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      color: col,
                      backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Text(
          store.t('savingsGoals'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...store.savingsGoals.map((g) {
          final ratio = (g.saved / math.max(1.0, g.target)).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(g.title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      TextButton(
                        onPressed: () => store.depositSavings(g.id, 1000),
                        child: const Text('+ ৳1,000'),
                      ),
                    ],
                  ),
                  LinearProgressIndicator(
                    value: ratio,
                    minHeight: 7,
                    color: AppTheme.incomeGreen,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${fmtTakaShort(g.saved)} / ${fmtTakaShort(g.target)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Text(
          store.t('recurringBills'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        ...store.recurringBills.map(
          (rb) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KhataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: rb.paidThisMonth,
                onChanged: (_) => store.toggleBillPaid(rb.id),
                title: Text(rb.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Due day: ${rb.dueDay}'),
                secondary: Text(
                  fmtTakaShort(rb.amount),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendRow(String name, double ratio, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 12))),
          Text(
            '${(ratio * 100).round()}%',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Segment {
  const _Segment(this.value, this.color);
  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments});
  final List<_Segment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final total =
        segments.fold<double>(0, (s, e) => s + math.max(0, e.value));
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.butt;

    if (total <= 0) {
      paint.color = Colors.grey.withValues(alpha: 0.25);
      canvas.drawArc(rect.deflate(10), 0, math.pi * 2, false, paint);
      return;
    }

    var start = -math.pi / 2;
    for (final seg in segments) {
      final sweep = (seg.value / total) * math.pi * 2;
      if (sweep <= 0) continue;
      paint.color = seg.color;
      canvas.drawArc(rect.deflate(10), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
