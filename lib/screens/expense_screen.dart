import 'package:flutter/material.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/expense_viewmodel.dart';
import 'package:provider/provider.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  static const Color _primaryRed = Color(0xffdc2626);
  static const Color _accentRed = Color(0xff991b1b);

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
      prefixIcon: Icon(
        icon,
        color: _primaryRed.withValues(alpha: 0.6),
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
        borderSide: const BorderSide(color: _primaryRed, width: 2),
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
    final viewModel = context.watch<ExpenseViewModel>();
    final appState = context.watch<AppState>();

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
                            _primaryRed.withValues(alpha: 0.15),
                            _accentRed.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.money_off_rounded,
                        size: 34,
                        color: _primaryRed,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Record Expense',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Deduct funds for maintenance, utility, or events.',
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

                    // ── Category Dropdown ─────────────────────────────────────
                    Builder(
                      builder: (ctx) {
                        final categories = appState.expenseCategories
                            .map((c) => c.name)
                            .toList();
                        if (!categories.contains(
                          ExpenseViewModel.otherOption,
                        )) {
                          categories.add(ExpenseViewModel.otherOption);
                        }

                        // Initial selection fix if category is invalid
                        final currCategory = viewModel.category;
                        if (currCategory == null ||
                            (!categories.contains(currCategory) &&
                                currCategory != ExpenseViewModel.otherOption)) {
                          if (categories.isNotEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              context.read<ExpenseViewModel>().setCategory(
                                categories.first,
                              );
                            });
                          }
                        }

                        return Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue:
                                  categories.contains(viewModel.category)
                                  ? viewModel.category
                                  : null,
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.grey.shade500,
                              ),
                              decoration: _customInputDecoration(
                                'Category',
                                Icons.category_rounded,
                              ),
                              items: categories
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(
                                        s,
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => context
                                  .read<ExpenseViewModel>()
                                  .setCategory(v),
                              validator: (v) =>
                                  v == null ? 'Select category' : null,
                            ),
                            if (viewModel.isOtherSelected) ...[
                              const SizedBox(height: 18),
                              TextFormField(
                                controller: viewModel.otherCategoryController,
                                decoration: _customInputDecoration(
                                  'Specify Category',
                                  Icons.edit_note_rounded,
                                ),
                                validator: (v) {
                                  if (viewModel.isOtherSelected &&
                                      (v == null || v.trim().isEmpty)) {
                                    return 'Please specify the category';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // ── Paid To ───────────────────────────────────────────────
                    TextFormField(
                      controller: viewModel.paidToController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: _customInputDecoration(
                        'Paid To',
                        Icons.person_outline_rounded,
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 18),

                    // ── Detail / Notes ────────────────────────────────────────
                    TextFormField(
                      controller: viewModel.detailController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Detail / Notes (Optional)',
                        labelStyle: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                        alignLabelWithHint: true,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: _primaryRed,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ── Submit Button ───────────────────────────────────────────────
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  icon: viewModel.isLoading
                      ? const SizedBox.shrink()
                      : const Icon(
                          Icons.remove_circle_outline_rounded,
                          size: 22,
                        ),
                  label: viewModel.isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'DEDUCT FUNDS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                  onPressed: viewModel.isLoading
                      ? null
                      : () => context.read<ExpenseViewModel>().submitExpense(
                          context,
                          context.read<AppState>(),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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
