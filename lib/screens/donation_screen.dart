import 'package:flutter/material.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/donation_viewmodel.dart';
import 'package:provider/provider.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const Color _primaryGreen = Color(0xff065f46);
  static const Color _accentGreen = Color(0xff0f766e);

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
      prefixIcon: Icon(
        icon,
        color: _primaryGreen.withValues(alpha: 0.6),
        size: 22,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _primaryGreen, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade600, width: 2),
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
        (p) => DropdownMenuItem<String>(
          value: p.name,
          child: Text(p.name, style: const TextStyle(fontSize: 15)),
        ),
      ),
      const DropdownMenuItem<String>(
        value: DonationViewModel.otherOption,
        child: Text('Other…', style: TextStyle(fontSize: 15)),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: viewModel.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ────────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      width: 72,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _primaryGreen.withValues(alpha: 0.15),
                            _accentGreen.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 34,
                        color: _primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Make a Donation',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your generous contribution helps sustain the community.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Main Content Card ──────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Amount ────────────────────────────────────────────────
                    TextFormField(
                      controller: viewModel.amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: _customInputDecoration(
                        'Amount (PKR)',
                        Icons.currency_rupee_rounded,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter amount';
                        if (double.tryParse(v) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // ── Purpose ───────────────────────────────────────────────
                    DropdownButtonFormField<String>(
                      initialValue: viewModel.selectedPurpose,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.grey.shade500,
                      ),
                      decoration: _customInputDecoration(
                        'Purpose',
                        Icons.category_rounded,
                      ),
                      items: purposeItems,
                      onChanged: (v) =>
                          context.read<DonationViewModel>().setPurpose(v),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Select a purpose' : null,
                    ),

                    if (viewModel.isOtherSelected) ...[
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: viewModel.otherPurposeController,
                        decoration: _customInputDecoration(
                          'Specify Purpose',
                          Icons.edit_note_rounded,
                        ),
                        validator: (v) {
                          if (viewModel.isOtherSelected &&
                              (v == null || v.trim().isEmpty)) {
                            return 'Please specify the purpose';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 18),

                    // ── Donor Name ────────────────────────────────────────────
                    TextFormField(
                      controller: viewModel.nameController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: _customInputDecoration(
                        'Donor Name (Optional)',
                        Icons.person_outline_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Payment Method ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'PAYMENT METHOD',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.4,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _MethodChip(
                      label: 'Cash',
                      icon: Icons.payments_rounded,
                      selected: viewModel.method == 'Cash',
                      onTap: () =>
                          context.read<DonationViewModel>().setMethod('Cash'),
                      color: _primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _MethodChip(
                      label: 'Online',
                      icon: Icons.account_balance_rounded,
                      selected: viewModel.method == 'Online',
                      onTap: () =>
                          context.read<DonationViewModel>().setMethod('Online'),
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // ── Submit Button ───────────────────────────────────────────────
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryGreen.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: viewModel.isLoading
                      ? null
                      : () => context.read<DonationViewModel>().submitDonation(
                          context,
                          context.read<AppState>(),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: viewModel.isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'SUBMIT DONATION',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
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
    return Container(
      decoration: BoxDecoration(
        boxShadow: selected
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: selected ? color.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(
                color: selected ? color : Colors.grey.shade200,
                width: selected ? 2 : 1.5,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: selected ? color : Colors.grey.shade500,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? color : Colors.grey.shade800,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
