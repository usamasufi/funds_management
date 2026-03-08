import 'package:flutter/material.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/expense_viewmodel.dart';
import 'package:provider/provider.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  InputDecoration _customInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.red.withValues(alpha: 0.7)),
      filled: true,
      fillColor: Colors.grey.shade50,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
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
    final viewModel = context.watch<ExpenseViewModel>();
    final appState = context.watch<AppState>();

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
                    backgroundColor: Color(0x15FF0000),
                    child: Icon(Icons.money_off, size: 36, color: Colors.red),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Record Expense',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Deduct funds for maintenance, utility, or events.',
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: _customInputDecoration(
                'Amount (PKR)',
                Icons.currency_rupee,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter amount';
                if (double.tryParse(v) == null) {
                  return 'Enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // ── Category Dropdown ─────────────────────────────────────
            Builder(
              builder: (ctx) {
                final categories = appState.expenseCategories
                    .map((c) => c.name)
                    .toList();
                if (!categories.contains(ExpenseViewModel.otherOption)) {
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
                      initialValue: categories.contains(viewModel.category)
                          ? viewModel.category
                          : null,
                      decoration: _customInputDecoration(
                        'Category',
                        Icons.category,
                      ),
                      items: categories
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          context.read<ExpenseViewModel>().setCategory(v),
                      validator: (v) => v == null ? 'Select category' : null,
                    ),
                    if (viewModel.isOtherSelected) ...[
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: viewModel.otherCategoryController,
                        decoration: _customInputDecoration(
                          'Specify Category',
                          Icons.edit,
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
            const SizedBox(height: 20),

            // ── Paid To ───────────────────────────────────────────────
            TextFormField(
              controller: viewModel.paidToController,
              decoration: _customInputDecoration(
                'Paid To',
                Icons.person_outline,
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 20),

            // ── Detail / Notes ────────────────────────────────────────
            TextFormField(
              controller: viewModel.detailController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Detail / Notes (Optional)',
                alignLabelWithHint: true,
                filled: true,
                fillColor: Colors.grey.shade50,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── Submit ────────────────────────────────────────────────
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                icon: viewModel.isLoading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.remove_circle_outline, size: 22),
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
                          letterSpacing: 1.1,
                        ),
                      ),
                onPressed: viewModel.isLoading
                    ? null
                    : () => context.read<ExpenseViewModel>().submitExpense(
                        context,
                        context.read<AppState>(),
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: Colors.red.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
