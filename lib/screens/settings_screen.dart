import 'package:flutter/material.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/viewmodels/settings_viewmodel.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();

    if (!viewModel.isAuthenticated) {
      return _buildLockScreen(context, viewModel);
    }
    return _buildAdminPanel();
  }

  Widget _buildLockScreen(BuildContext context, SettingsViewModel viewModel) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Color(0xff065f46)),
            const SizedBox(height: 24),
            const Text(
              'Admin Login',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter the passkey to access settings.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: viewModel.passkeyController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Passkey',
                errorText: viewModel.errorMessage,
                prefixIcon: const Icon(Icons.vpn_key),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xff065f46),
                    width: 2,
                  ),
                ),
              ),
              onSubmitted: (_) {
                viewModel.verifyPasskey();
                if (viewModel.isAuthenticated) FocusScope.of(context).unfocus();
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff065f46),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  viewModel.verifyPasskey();
                  if (viewModel.isAuthenticated) FocusScope.of(context).unfocus();
                },
                child: const Text(
                  'UNLOCK PANEL',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminPanel() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: const Color(0xff065f46),
            child: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              tabs: [
                Tab(
                  icon: Icon(Icons.volunteer_activism),
                  text: 'Donation Purposes',
                ),
                Tab(icon: Icon(Icons.money_off), text: 'Expense Categories'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [_DonationPurposesTab(), _ExpenseCategoriesTab()],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab 1: Donation Purposes ───────────────────────────────────────────────
class _DonationPurposesTab extends StatelessWidget {
  const _DonationPurposesTab();

  @override
  Widget build(BuildContext context) {
    final purposes = context.watch<AppState>().purposes;

    return Scaffold(
      body: purposes.isEmpty
          ? _buildEmptyState('No donation purposes yet')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 88),
              itemCount: purposes.length,
              itemBuilder: (ctx, index) {
                final purpose = purposes[index];
                return _AdminCard(
                  name: purpose.name,
                  icon: Icons.label,
                  baseColor: const Color(0xff065f46),
                  onDelete: () =>
                      _confirmDeletePurpose(context, purpose.id!, purpose.name),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_donation', // Prevent duplicate hero tag error
        backgroundColor: const Color(0xff065f46),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Purpose'),
        onPressed: () => _showAddPurposeDialog(context),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.category_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            msg,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add a new category.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
          ),
        ],
      ),
    );
  }

  void _showAddPurposeDialog(BuildContext context) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Donation Purpose'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Purpose name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.label_outline),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter a purpose name' : null,
            onFieldSubmitted: (_) =>
                _submitAddPurpose(ctx, context, formKey, controller),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xff065f46)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff065f46),
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                _submitAddPurpose(ctx, context, formKey, controller),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitAddPurpose(
    BuildContext dialogCtx,
    BuildContext screenCtx,
    GlobalKey<FormState> formKey,
    TextEditingController controller,
  ) async {
    if (!formKey.currentState!.validate()) return;
    await screenCtx.read<AppState>().addPurpose(controller.text);
    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
  }

  Future<void> _confirmDeletePurpose(
    BuildContext context,
    int id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Purpose'),
        content: Text('Remove "$name" from the list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xff065f46)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AppState>().deletePurpose(id);
    }
  }
}

// ─── Tab 2: Expense Categories ──────────────────────────────────────────────
class _ExpenseCategoriesTab extends StatelessWidget {
  const _ExpenseCategoriesTab();

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<AppState>().expenseCategories;

    return Scaffold(
      body: categories.isEmpty
          ? _buildEmptyState('No expense categories yet')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 88),
              itemCount: categories.length,
              itemBuilder: (ctx, index) {
                final cat = categories[index];
                return _AdminCard(
                  name: cat.name,
                  icon: Icons.money_off,
                  baseColor: Colors.red,
                  onDelete: () =>
                      _confirmDeleteCategory(context, cat.id!, cat.name),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_expense',
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
        onPressed: () => _showAddCategoryDialog(context),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.money_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            msg,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add a new category.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Expense Category'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Category name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter a category name'
                : null,
            onFieldSubmitted: (_) =>
                _submitAddCategory(ctx, context, formKey, controller),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                _submitAddCategory(ctx, context, formKey, controller),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitAddCategory(
    BuildContext dialogCtx,
    BuildContext screenCtx,
    GlobalKey<FormState> formKey,
    TextEditingController controller,
  ) async {
    if (!formKey.currentState!.validate()) return;
    await screenCtx.read<AppState>().addExpenseCategory(controller.text);
    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    int id,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Category'),
        content: Text('Remove "$name" from the list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AppState>().deleteExpenseCategory(id);
    }
  }
}

// ─── Custom UI Components ───────────────────────────────────────────────────
class _AdminCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color baseColor;
  final VoidCallback onDelete;

  const _AdminCard({
    required this.name,
    required this.icon,
    required this.baseColor,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: baseColor.withValues(alpha: 0.1),
            child: Icon(icon, color: baseColor, size: 24),
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            tooltip: 'Remove',
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
