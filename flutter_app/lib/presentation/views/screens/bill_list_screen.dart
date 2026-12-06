// Bill list with date-range filter and revenue summary — GET /api/bills?from=&to=.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/date_utils.dart';
import '../../../data/models/bill_model.dart';
import '../../viewmodels/bill_viewmodel.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/clinic_widgets.dart';

class BillListScreen extends ConsumerStatefulWidget {
  const BillListScreen({super.key});

  @override
  ConsumerState<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends ConsumerState<BillListScreen> {
  DateTime? _from;
  DateTime? _to;
  int _index = 2; // Bills section (admin)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _pickDate(bool isFrom) async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDate: (isFrom ? _from : _to) ?? DateTime.now(),
    );
    if (d != null) {
      setState(() {
        if (isFrom) {
          _from = d;
        } else {
          _to = d;
        }
      });
    }
  }

  void _reload() {
    ref.read(billViewModelProvider.notifier).load(
          from: _from != null ? AppDateUtils.startOfDayIso(_from!) : null,
          to: _to != null ? AppDateUtils.endOfDayIso(_to!) : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(billViewModelProvider);

    return ClinicScaffold(
      body: Column(
        children: [
          // Filter bar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'From',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          subtitle: Text(
                            _from != null ? DateFormat('d MMM yyyy').format(_from!) : 'Select',
                          ),
                          trailing: const Icon(Icons.calendar_today, size: 20),
                          onTap: () => _pickDate(true),
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'To',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          subtitle: Text(
                            _to != null ? DateFormat('d MMM yyyy').format(_to!) : 'Select',
                          ),
                          trailing: const Icon(Icons.calendar_today, size: 20),
                          onTap: () => _pickDate(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClinicButton(
                    text: 'Apply Filter',
                    onPressed: _reload,
                    fullWidth: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Summary
          if (state.summary != null) ...[
            Row(
              children: [
                Expanded(
                  child: _SummaryChip(
                    label: 'Total Revenue',
                    value: moneyDisplay(
                      double.tryParse(state.summary!.totalRevenue) ?? 0,
                    ),
                    color: context.teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryChip(
                    label: 'Paid',
                    value: moneyDisplay(double.tryParse(state.summary!.paidRevenue) ?? 0),
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                Expanded(
                  child: _SummaryChip(
                    label: 'Pending',
                    value: moneyDisplay(double.tryParse(state.summary!.pendingRevenue) ?? 0),
                    color: context.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: state.isLoading
                ? const ClinicLoading()
                : state.error != null
                    ? ClinicError(message: state.error.toString(), onRetry: _reload)
                    : state.bills.isEmpty
                        ? const ClinicEmpty(
                            icon: Icons.receipt_outlined,
                            title: 'No bills',
                            subtitle: 'No bills found for the selected range.',
                          )
                        : ListView.builder(
                            itemCount:
                                state.bills.length + (state.message != null ? 1 : 0),
                            itemBuilder: (_, i) {
                              if (i == state.bills.length) {
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  color: context.teal.withValues(alpha: 0.1),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Color(0xFF0F7C7B),
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.message!,
                                          style: const TextStyle(
                                              color: Color(0xFF0F7C7B),
                                              fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return _BillRow(bill: state.bills[i]);
                            },
                          ),
          ),
        ],
      ),
      title: 'Bills & Revenue',
      currentIndex: _index,
      onIndexChanged: (i) => setState(() => _index = i),
    );
  }
}

class _BillRow extends StatelessWidget {
  final BillModel bill;
  const _BillRow({required this.bill});

  @override
  Widget build(BuildContext context) {
    final appt = bill.appointment ?? const {};
    final patient = appt['patient'] as Map? ?? const {};
    final doctor = appt['doctor'] as Map? ?? const {};
    return ClinicListCard(
      leading: CircleAvatar(
        backgroundColor: context.purple.withValues(alpha: 0.15),
        child: const Icon(Icons.receipt, color: Color(0xFF6D28D9)),
      ),
      title: Text(
        bill.billNo,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2733)),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${patient['fullName'] ?? 'Patient'}  •  ${doctor['fullName'] ?? 'Doctor'}',
            style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            dateDisplay(bill.createdAt),
            style: const TextStyle(color: Color(0xFF9FB0C0), fontSize: 12),
          ),
        ],
      ),
      trailing: Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              moneyDisplay(bill.totalAmount),
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B2733)),
            ),
            const SizedBox(height: 2),
            StatusPill(status: bill.paymentStatus),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
