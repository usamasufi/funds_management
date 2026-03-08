import 'package:flutter/material.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/donation_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const Color _primaryGreen = Color(0xff065f46);

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _primaryGreen.withValues(alpha: 0.7)),
      filled: true,
      fillColor: Colors.grey.shade50,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final viewModel = context.watch<DonationViewModel>();
    final purposes = appState.purposes;

    // Reset selection if it no longer exists
    if (viewModel.selectedPurpose != null &&
        !viewModel.isOtherSelected &&
        !purposes.any((p) => p.name == viewModel.selectedPurpose)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<DonationViewModel>().setPurpose(null);
      });
    }

    final purposeItems = [
      ...purposes.map(
        (p) => DropdownMenuItem<String>(value: p.name, child: Text(p.name)),
      ),
      const DropdownMenuItem<String>(
        value: DonationViewModel.otherOption,
        child: Text('Other…'),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Form(
        key: viewModel.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ────────────────────────────────────────────────
            const Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0x20065f46),
                    child: Icon(
                      Icons.volunteer_activism,
                      size: 36,
                      color: _primaryGreen,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Make a Donation',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your generous contribution helps sustain the community.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Amount ────────────────────────────────────────────────
            TextFormField(
              controller: viewModel.amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: _customInputDecoration('Amount (PKR)', Icons.currency_rupee),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter amount';
                if (double.tryParse(v) == null) {
                  return 'Enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // ── Purpose ───────────────────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: viewModel.selectedPurpose,
              decoration: _customInputDecoration('Purpose', Icons.category),
              items: purposeItems,
              onChanged: (v) => context.read<DonationViewModel>().setPurpose(v),
              validator: (v) => (v == null || v.isEmpty) ? 'Select a purpose' : null,
            ),

            if (viewModel.isOtherSelected) ...[
              const SizedBox(height: 20),
              TextFormField(
                controller: viewModel.otherPurposeController,
                decoration: _customInputDecoration('Specify Purpose', Icons.edit),
                validator: (v) {
                  if (viewModel.isOtherSelected && (v == null || v.trim().isEmpty)) {
                    return 'Please specify the purpose';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 20),

            // ── Donor Name ────────────────────────────────────────────
            TextFormField(
              controller: viewModel.nameController,
              decoration: _customInputDecoration('Donor Name (Optional)', Icons.person),
            ),
            const SizedBox(height: 32),

            // ── Payment Method ──────────────────────────────────────────────
            const Text(
              'PAYMENT METHOD',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                letterSpacing: 1.2,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MethodChip(
                    label: 'Cash',
                    icon: Icons.payments,
                    selected: viewModel.method == 'Cash',
                    onTap: () => context.read<DonationViewModel>().setMethod('Cash'),
                    color: Colors.green.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MethodChip(
                    label: 'Online',
                    icon: Icons.account_balance,
                    selected: viewModel.method == 'Online',
                    onTap: () => context.read<DonationViewModel>().setMethod('Online'),
                    color: _primaryGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // QR Code button for online methods
            if (viewModel.method != 'Cash') ...[
              OutlinedButton.icon(
                icon: const Icon(Icons.qr_code, color: _primaryGreen),
                label: const Text(
                  'Show Donation QR Code',
                  style: TextStyle(color: _primaryGreen),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: _primaryGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _showQRDialog(context),
              ),
              const SizedBox(height: 24),
            ],

            // ── Submit ──────────────────────────────────────────────────────
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: viewModel.isLoading
                    ? null
                    : () => context.read<DonationViewModel>().submitDonation(context, context.read<AppState>()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: _primaryGreen.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: viewModel.isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('SUBMIT DONATION', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQRDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Scan to Donate', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: QrImageView(
                data: 'https://masjid-funds.example.com/pay', // Placeholder
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Online payments are simulated. Scan this QR with a banking app.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: _primaryGreen)),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _MethodChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : Colors.grey.shade50,
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? color : Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.grey.shade700,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
