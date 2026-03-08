import 'package:flutter/material.dart';
import 'package:funds_management/models/transcation_model.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:funds_management/utils/utils.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isDonation = transaction.type == 'donation';
    final accent = isDonation ? const Color(0xff065f46) : Colors.red.shade700;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: InkWell(
        onTap: () => _showDetails(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isDonation
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      transaction.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${transaction.method} • ${DateFormat('dd MMM, yyyy').format(transaction.date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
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
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    final appState = context.read<AppState>();
    final isDonation = transaction.type == 'donation';
    final accent = isDonation ? const Color(0xff065f46) : Colors.red.shade700;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.1),
                  radius: 24,
                  child: Icon(
                    isDonation ? Icons.volunteer_activism : Icons.money_off,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDonation ? 'Donation Received' : 'Expense Recorded',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Text(
                        appState.formatAmount(
                          transaction.amount,
                          forceFull: true,
                        ),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 40),
            _detailRow(
              'Date',
              DateFormat('EEEE, dd MMMM yyyy').format(transaction.date),
            ),
            _detailRow('Method', transaction.method),
            if (isDonation) ...[
              _detailRow('Donor', transaction.name ?? 'Anonymous'),
              _detailRow('Purpose', transaction.category),
            ] else ...[
              _detailRow('Category', transaction.category),
              _detailRow('Paid To', transaction.paidTo ?? 'N/A'),
              if (transaction.name != null)
                _detailRow('Notes', transaction.name!),
            ],
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditDialog(context);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Transaction'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: IconButton(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final isDonation = transaction.type == 'donation';
    final amountController = TextEditingController(
      text: transaction.amount.toString(),
    );
    final nameOrPaidToController = TextEditingController(
      text: isDonation ? (transaction.name ?? '') : (transaction.paidTo ?? ''),
    );
    final notesController = TextEditingController(
      text: !isDonation ? (transaction.name ?? '') : '',
    );
    final categoryController = TextEditingController(
      text: transaction.category,
    );
    String method = transaction.method;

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
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 60),
                            child: Icon(
                              Icons.notes,
                              color: Color(0xff065f46),
                              size: 20,
                            ),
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
                    onPressed: () {
                      final amt = double.tryParse(amountController.text);
                      if (amt == null || amt <= 0) {
                        AppUtils.showSnackBar(
                          ctx,
                          'Please enter a valid amount',
                          isError: true,
                        );
                        return;
                      }

                      final updated = transaction.copyWith(
                        amount: amt,
                        category: categoryController.text.trim(),
                        name: isDonation
                            ? nameOrPaidToController.text.trim()
                            : notesController.text.trim(),
                        paidTo: isDonation
                            ? transaction.paidTo
                            : nameOrPaidToController.text.trim(),
                        method: method,
                      );

                      context.read<AppState>().updateTransaction(updated);
                      Navigator.pop(ctx);
                      AppUtils.showSnackBar(
                        context,
                        'Transaction Updated Successfully',
                      );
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AppState>().deleteTransaction(transaction.id);
              Navigator.pop(ctx);
              Navigator.pop(context); // Close bottom sheet
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
