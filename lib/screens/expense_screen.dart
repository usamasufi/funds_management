import '../widgets/ledger_form.dart';
import '../res/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/expense_viewmodel.dart';
import 'package:provider/provider.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  static const _primaryRed = AppColors.expenseInk;

  InputDecoration _customInputDecoration(String label, IconData icon) =>
      ledgerFieldDecoration(label, icon, _primaryRed);

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseViewModel>();
    final appState = context.watch<AppState>();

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
                label: 'Outgoing expense',
                accent: _primaryRed,
                icon: Icons.north_east_rounded,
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
                      'Expense details',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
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
                              isExpanded: true,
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
                      decoration: _customInputDecoration(
                        'Detail / notes (optional)',
                        Icons.notes_rounded,
                      ).copyWith(alignLabelWithHint: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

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
                          'Record expense',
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
