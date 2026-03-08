import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:funds_management/models/transcation_model.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/history_viewmodel.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:funds_management/utils/utils.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allTransactions = context.watch<AppState>().transactions;
    final viewModel = context.watch<HistoryViewModel>();

    // Apply Filters
    final transactions = viewModel.getFilteredTransactions(allTransactions);

    return Column(
      children: [
        // ── Filter Bar ──────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
          ),
          child: Column(
            children: [
              // ── Search & Actions Row ──────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: viewModel.searchController,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search Transactions...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Colors.black45,
                            size: 20,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 12,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xff065f46),
                              width: 1,
                            ),
                          ),
                        ),
                        onChanged: (val) => context
                            .read<HistoryViewModel>()
                            .setSearchQuery(val),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    icon: CupertinoIcons.calendar_today,
                    tooltip: 'Filter by Date',
                    onPressed: () => _pickDateRange(context, viewModel),
                  ),
                  if (viewModel.dateRange != null ||
                      viewModel.selectedType != null ||
                      viewModel.selectedCategory != null ||
                      viewModel.searchQuery.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    _buildActionButton(
                      icon: Icons.filter_alt_off_rounded,
                      color: Colors.red.shade400,
                      tooltip: 'Clear All Filters',
                      onPressed: () => viewModel.clearFilters(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // ── Filters Row ───────────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All',
                      selected: viewModel.selectedType == null,
                      color: Colors.green,
                      onSelected: (s) => viewModel.setSelectedType(null),
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      label: 'Donations',
                      selected: viewModel.selectedType == 'donation',
                      color: const Color(0xff065f46),
                      onSelected: (s) => viewModel.setSelectedType('donation'),
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      label: 'Expenses',
                      selected: viewModel.selectedType == 'expense',
                      color: Colors.red.shade700,
                      onSelected: (s) => viewModel.setSelectedType('expense'),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 20,
                      width: 1.5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildCategoryDropdown(context, allTransactions, viewModel),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── List ────────────────────────────────────────────────────────
        Expanded(
          child: transactions.isEmpty
              ? const Center(
                  child: Text(
                    'No transactions found.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: transactions.length,
                  itemBuilder: (ctx, index) {
                    final t = transactions[index];
                    return _buildCard(context, t);
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    HistoryViewModel viewModel,
  ) async {
    final now = DateTime.now();
    final initial =
        viewModel.dateRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);

    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: initial,
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xff065f46),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (context.mounted) {
        context.read<HistoryViewModel>().setDateRange(picked);
      }
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: IconButton(
        icon: Icon(icon, color: color ?? const Color(0xff065f46), size: 20),
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Color color,
    required Function(bool) onSelected,
  }) {
    return SizedBox(
      height: 34,
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 13)),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false, // Remove the arrow/checkmark from start
        elevation: 0,
        pressElevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        selectedColor: color.withValues(alpha: 0.12),
        labelStyle: TextStyle(
          color: selected ? color : Colors.black54,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? color : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(
    BuildContext context,
    List<TransactionModel> allTransactions,
    HistoryViewModel viewModel,
  ) {
    final categories = allTransactions
        .where(
          (t) =>
              viewModel.selectedType == null ||
              t.type == viewModel.selectedType,
        )
        .map((e) => e.category)
        .toSet()
        .toList();
    categories.sort();

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: viewModel.selectedCategory != null
            ? const Color(0xff065f46).withValues(alpha: 0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: viewModel.selectedCategory != null
              ? const Color(0xff065f46)
              : Colors.grey.shade200,
          width: viewModel.selectedCategory != null ? 1.2 : 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: viewModel.selectedCategory,
          elevation: 2,
          borderRadius: BorderRadius.circular(12),
          hint: Text(
            'Category',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: viewModel.selectedCategory != null
                ? const Color(0xff065f46)
                : Colors.grey,
          ),
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('All Categories'),
            ),
            ...categories.map(
              (c) => DropdownMenuItem(value: c, child: Text(c)),
            ),
          ],
          onChanged: (val) => viewModel.setSelectedCategory(val),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, TransactionModel t) =>
      _TransactionCard(transaction: t, parentContext: context);
}

class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final BuildContext parentContext;

  const _TransactionCard({
    required this.transaction,
    required this.parentContext,
  });

  @override
  Widget build(BuildContext context) {
    final isDonation = transaction.type == 'donation';
    final appState = context.watch<AppState>();
    final Color accent = isDonation ? Colors.green : Colors.red;
    final icon = isDonation
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 0,
      child: ExpansionTile(
        key: Key(
          '${transaction.id}_${context.read<HistoryViewModel>().expandedId == transaction.id}',
        ),
        initiallyExpanded:
            context.read<HistoryViewModel>().expandedId == transaction.id,
        onExpansionChanged: (isExpanded) {
          if (isExpanded) {
            context.read<HistoryViewModel>().setExpandedId(transaction.id);
          } else {
            if (context.read<HistoryViewModel>().expandedId == transaction.id) {
              context.read<HistoryViewModel>().setExpandedId(null);
            }
          }
        },
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: const Border(), // Remove borders on expand
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        title: Text(
          transaction.category,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${transaction.method} • ${DateFormat('dd MMM, yyyy').format(transaction.date)}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: GestureDetector(
          onTap: () => appState.toggleCompactCurrency(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isDonation ? '+' : '-'}${appState.formatAmount(transaction.amount, forceCompact: true)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: accent,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                constraints: const BoxConstraints(maxWidth: 90),
                child: Text(
                  isDonation
                      ? (transaction.name ?? 'Anonymous')
                      : (transaction.paidTo ?? 'N/A'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        children: [
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDetailRow(
                  'Amount',
                  appState.formatAmount(transaction.amount, forceFull: true),
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  'Date & Time',
                  DateFormat('dd MMM yyyy, hh:mm a').format(transaction.date),
                ),
                const SizedBox(height: 8),
                _buildDetailRow('Method', transaction.method),
                const SizedBox(height: 8),
                if (!isDonation && transaction.paidTo != null) ...[
                  _buildDetailRow('Paid To', transaction.paidTo!),
                  const SizedBox(height: 8),
                ],
                if (isDonation && transaction.name != null) ...[
                  _buildDetailRow('Donor Name', transaction.name!),
                  const SizedBox(height: 8),
                ],
                if (!isDonation && transaction.name != null) ...[
                  _buildDetailRow('Notes', transaction.name!),
                  const SizedBox(height: 8),
                ],

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xff065f46),
                        side: const BorderSide(color: Color(0xff065f46)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () => _showEditDialog(context, transaction),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () => _confirmDelete(context, transaction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 8),
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xff065f46)),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<AppState>().deleteTransaction(transaction.id);
      AppUtils.showSnackBar(context, 'Transaction deleted');
    }
  }

  void _showEditDialog(BuildContext context, TransactionModel t) {
    final isDonation = t.type == 'donation';
    final amountController = TextEditingController(text: t.amount.toString());
    final nameOrPaidToController = TextEditingController(
      text: isDonation ? (t.name ?? '') : (t.paidTo ?? ''),
    );
    final notesController = TextEditingController(
      text: !isDonation ? (t.name ?? '') : '',
    );
    final categoryController = TextEditingController(text: t.category);
    String method = t.method;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit ${isDonation ? 'Donation' : 'Expense'}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildFieldLabel('Amount (PKR)'),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _editInputDecoration(
                    'Enter amount',
                    Icons.currency_rupee,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel('Category / Purpose'),
                TextField(
                  controller: categoryController,
                  decoration: _editInputDecoration(
                    'Enter category',
                    Icons.category_outlined,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFieldLabel(isDonation ? 'Donor Name' : 'Paid To'),
                TextField(
                  controller: nameOrPaidToController,
                  decoration: _editInputDecoration(
                    isDonation ? 'Donor name' : 'Recipient name',
                    isDonation ? Icons.person_outline : Icons.business_outlined,
                  ),
                ),
                if (!isDonation) ...[
                  const SizedBox(height: 16),
                  _buildFieldLabel('Expense Details / Notes'),
                  TextField(
                    controller: notesController,
                    maxLines: null,
                    decoration:
                        _editInputDecoration(
                          'Additional details',
                          Icons.notes,
                        ).copyWith(
                          alignLabelWithHint: true,
                          prefixIcon: const Icon(
                            Icons.notes,
                            color: Color(0xff065f46),
                            size: 20,
                          ),
                        ),
                  ),
                ],
                const SizedBox(height: 16),
                _buildFieldLabel('Payment Method'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: StatefulBuilder(
                      builder: (context, setDropdownState) =>
                          DropdownButton<String>(
                            value: method,
                            isExpanded: true,
                            items: ['Cash', 'Online']
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setDropdownState(() => method = v);
                              }
                            },
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () async {
                      final amt = double.tryParse(amountController.text);
                      if (amt == null || amt <= 0) {
                        AppUtils.showSnackBar(
                          ctx,
                          'Please enter a valid amount',
                          isError: true,
                        );
                        return;
                      }

                      final updated = t.copyWith(
                        amount: amt,
                        category: categoryController.text.trim(),
                        name: isDonation
                            ? nameOrPaidToController.text.trim()
                            : notesController.text.trim(),
                        paidTo: isDonation
                            ? t.paidTo
                            : nameOrPaidToController.text.trim(),
                        method: method,
                      );

                      await parentContext.read<AppState>().updateTransaction(
                        updated,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (parentContext.mounted) {
                        AppUtils.showSnackBar(
                          parentContext,
                          'Transaction Updated Successfully',
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff065f46),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _editInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xff065f46), size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xff065f46), width: 1.5),
      ),
    );
  }
}
