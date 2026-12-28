import '../widgets/ledger_form.dart';
import '../res/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/donation_viewmodel.dart';
import 'package:provider/provider.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const _primaryGreen = AppColors.primaryGreenDark;

  InputDecoration _customInputDecoration(String label, IconData icon) =>
      ledgerFieldDecoration(label, icon, _primaryGreen);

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
      backgroundColor: AppColors.canvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          20 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Form(
          key: viewModel.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LedgerAmountField(
                label: 'Donation received',
                accent: _primaryGreen,
                icon: Icons.south_west_rounded,
                controller: viewModel.amountController,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter amount';
                  if (double.tryParse(v) == null) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.rule),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Donation details',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Purpose ───────────────────────────────────────────────
                    DropdownButtonFormField<String>(
                      isExpanded: true,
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
              const SizedBox(height: 18),

              // ── Payment Method ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'Payment method',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0,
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
              const SizedBox(height: 18),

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
                          'Save donation',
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
