// Generate an itemized bill for an appointment — POST /api/bills.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme.dart';
import '../../../core/utils/validators.dart';
import '../../viewmodels/bill_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

class GenerateBillScreen extends ConsumerStatefulWidget {
  final int appointmentId;
  const GenerateBillScreen({super.key, required this.appointmentId});

  @override
  ConsumerState<GenerateBillScreen> createState() => _GenerateBillScreenState();
}

class _GenerateBillScreenState extends ConsumerState<GenerateBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _feeCtrl = TextEditingController(text: '');
  final _extraCtrl = TextEditingController(text: '0');

  String _paymentMode = 'Cash';
  String _paymentStatus = 'Paid';

  final _modes = ['Cash', 'Card', 'UPI', 'Insurance'];
  final _statuses = ['Paid', 'Pending'];

  double get total => (double.tryParse(_feeCtrl.text) ?? 0) + (double.tryParse(_extraCtrl.text) ?? 0);

  @override
  void dispose() {
    _feeCtrl.dispose();
    _extraCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = ref.read(billViewModelProvider.notifier);
    final ok = await vm.generate({
      'appointmentId': widget.appointmentId,
      'consultationFee': double.tryParse(_feeCtrl.text) ?? 0,
      'extraCharges': double.tryParse(_extraCtrl.text) ?? 0,
      'paymentMode': _paymentMode,
      'paymentStatus': _paymentStatus,
    });
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Bill generated successfully'),
          backgroundColor: context.teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      context.pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to generate bill'),
          backgroundColor: context.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final generating = ref.watch(billViewModelProvider).isGenerating;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Bill'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.queue),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Appointment', style: TextStyle(fontSize: 12, color: Color(0xFF6B7A8D))),
                    Text('#${widget.appointmentId}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    const SizedBox(height: 16),
                    const Text('Total', style: TextStyle(fontSize: 12, color: Color(0xFF6B7A8D))),
                    Text(
                      moneyDisplay(total),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 30, color: Color(0xFF0F7C7B)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _feeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Consultation Fee',
                prefixIcon: const Icon(Icons.attach_money),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              validator: (v) => Validators.positiveNumber(v, field: 'Consultation fee'),
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _extraCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Extra Charges',
                prefixIcon: const Icon(Icons.add_circle_outline),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              validator: (v) => Validators.positiveNumber(v, field: 'Extra charges'),
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentMode,
              decoration: InputDecoration(
                labelText: 'Payment Mode',
                prefixIcon: const Icon(Icons.payment),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              items: _modes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _paymentMode = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentStatus,
              decoration: InputDecoration(
                labelText: 'Payment Status',
                prefixIcon: const Icon(Icons.receipt_outlined),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              items: _statuses.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _paymentStatus = v!),
            ),
            const SizedBox(height: 24),
            ClinicButton(
              text: 'Generate Bill',
              onPressed: generating ? null : _submit,
              loading: generating,
              icon: Icons.receipt_long,
            ),
            const SizedBox(height: 12),
            ClinicOutlineButton(
              text: 'Cancel',
              onPressed: () => context.go(Routes.queue),
            ),
          ],
        ),
      ),
    );
  }
}
