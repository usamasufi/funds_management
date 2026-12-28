import 'package:funds_management/backup/drive_backup.dart';
import 'package:funds_management/screens/drive_backup_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/res/app_colors.dart';
import 'package:funds_management/utils/utils.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.canvas,
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            if (supportsDriveBackup)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Material(
                  color: AppColors.primaryGreenDark,
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.white12,
                      child: Icon(Icons.cloud_outlined, color: Colors.white),
                    ),
                    title: const Text(
                      'Google Drive backup',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Back up or restore your ledger',
                      style: TextStyle(color: Color(0xffdaede2)),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DriveBackupScreen(),
                      ),
                    ),
                  ),
                ),
              ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xffe4eae5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TabBar(
                labelColor: AppColors.primaryGreen,
                unselectedLabelColor: AppColors.secondaryInk,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(height: 42, text: 'Donation purposes'),
                  Tab(height: 42, text: 'Expense categories'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ManageEntriesTab(
                    baseColor: AppColors.primaryGreen,
                    itemIcon: Icons.volunteer_activism,
                    emptyIcon: Icons.category_outlined,
                    emptyMessage: 'No donation purposes yet',
                    entityLabel: 'Purpose',
                    items: context
                        .watch<AppState>()
                        .purposes
                        .map((p) => _Entry(id: p.id!, name: p.name))
                        .toList(),
                    onAdd: (name) => context.read<AppState>().addPurpose(name),
                    onDeleteMany: (ids) =>
                        context.read<AppState>().deletePurposes(ids),
                  ),
                  _ManageEntriesTab(
                    baseColor: AppColors.expenseInk,
                    itemIcon: Icons.money_off,
                    emptyIcon: Icons.money_off,
                    emptyMessage: 'No expense categories yet',
                    entityLabel: 'Category',
                    items: context
                        .watch<AppState>()
                        .expenseCategories
                        .map((c) => _Entry(id: c.id!, name: c.name))
                        .toList(),
                    onAdd: (name) =>
                        context.read<AppState>().addExpenseCategory(name),
                    onDeleteMany: (ids) =>
                        context.read<AppState>().deleteExpenseCategories(ids),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small, screen-agnostic view of either a PurposeModel or an
/// ExpenseCategoryModel, so both tabs can share the exact same UI/logic
/// instead of the near-duplicate code the two tabs used to have.
class _Entry {
  final int id;
  final String name;
  const _Entry({required this.id, required this.name});
}

class _ManageEntriesTab extends StatefulWidget {
  final Color baseColor;
  final IconData itemIcon;
  final IconData emptyIcon;
  final String emptyMessage;
  final String entityLabel; // "Purpose" or "Category"
  final List<_Entry> items;
  final Future<void> Function(String name) onAdd;
  final Future<int> Function(List<int> ids) onDeleteMany;

  const _ManageEntriesTab({
    required this.baseColor,
    required this.itemIcon,
    required this.emptyIcon,
    required this.emptyMessage,
    required this.entityLabel,
    required this.items,
    required this.onAdd,
    required this.onDeleteMany,
  });

  @override
  State<_ManageEntriesTab> createState() => _ManageEntriesTabState();
}

class _ManageEntriesTabState extends State<_ManageEntriesTab> {
  final Set<int> _selectedIds = {};
  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  @override
  void didUpdateWidget(covariant _ManageEntriesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Drop any selected ids that no longer exist (e.g. deleted elsewhere).
    final validIds = widget.items.map((e) => e.id).toSet();
    _selectedIds.removeWhere((id) => !validIds.contains(id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          if (_isSelectionMode)
            _buildSelectionBar()
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.items.length} ${widget.entityLabel == 'Purpose' ? 'purposes' : 'categories'}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text('Add ${widget.entityLabel}'),
                    onPressed: () => _showAddDialog(context),
                    style: TextButton.styleFrom(
                      foregroundColor: widget.baseColor,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: widget.items.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: widget.items.length,
                    itemBuilder: (ctx, index) {
                      final entry = widget.items[index];
                      final selected = _selectedIds.contains(entry.id);
                      return _AdminCard(
                        name: entry.name,
                        icon: widget.itemIcon,
                        baseColor: widget.baseColor,
                        isSelectionMode: _isSelectionMode,
                        selected: selected,
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleSelection(entry.id);
                          }
                        },
                        onLongPress: () => _toggleSelection(entry.id),
                        onEdit: () =>
                            _showEntryDialog(context: context, entry: entry),
                        onDelete: () => _confirmDeleteSingle(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Widget _buildSelectionBar() {
    final allSelected =
        widget.items.isNotEmpty && _selectedIds.length == widget.items.length;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close_rounded, color: widget.baseColor),
            tooltip: 'Cancel',
            onPressed: () => setState(_selectedIds.clear),
            style: IconButton.styleFrom(
              backgroundColor: widget.baseColor.withValues(alpha: 0.08),
            ),
          ),
          Expanded(
            child: Text(
              '${_selectedIds.length} selected',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: widget.baseColor,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() {
              if (allSelected) {
                _selectedIds.clear();
              } else {
                _selectedIds
                  ..clear()
                  ..addAll(widget.items.map((e) => e.id));
              }
            }),
            icon: Icon(
              allSelected ? Icons.deselect_rounded : Icons.select_all_rounded,
              size: 18,
            ),
            label: Text(allSelected ? 'Clear' : 'Select All'),
            style: TextButton.styleFrom(foregroundColor: widget.baseColor),
          ),
          ElevatedButton.icon(
            onPressed: _selectedIds.isEmpty ? null : _confirmDeleteMany,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: widget.baseColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(widget.emptyIcon, size: 64, color: widget.baseColor),
            ),
            const SizedBox(height: 16),
            Text(
              widget.emptyMessage,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add a new ${widget.entityLabel.toLowerCase()}.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    _showEntryDialog(context: context);
  }

  void _showEntryDialog({required BuildContext context, _Entry? entry}) {
    final controller = TextEditingController(text: entry?.name ?? '');
    final formKey = GlobalKey<FormState>();
    final isEdit = entry != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: widget.baseColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                widget.entityLabel == 'Purpose'
                    ? Icons.volunteer_activism
                    : Icons.money_off,
                color: widget.baseColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text('${isEdit ? 'Edit' : 'Add'} ${widget.entityLabel}'),
            ),
          ],
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: '${widget.entityLabel} name',
              hintText: 'Enter a name',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.baseColor, width: 1.4),
              ),
              prefixIcon: Icon(
                widget.entityLabel == 'Purpose'
                    ? Icons.volunteer_activism
                    : Icons.money_off,
                color: widget.baseColor,
              ),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter a ${widget.entityLabel.toLowerCase()} name'
                : null,
            onFieldSubmitted: (_) =>
                _submitEntry(ctx, formKey, controller, entry),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: widget.baseColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.baseColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _submitEntry(ctx, formKey, controller, entry),
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEntry(
    BuildContext dialogCtx,
    GlobalKey<FormState> formKey,
    TextEditingController controller,
    _Entry? entry,
  ) async {
    if (!formKey.currentState!.validate()) return;
    final value = controller.text.trim();
    if (entry != null) {
      if (widget.entityLabel == 'Purpose') {
        await context.read<AppState>().updatePurpose(entry.id, value);
      } else {
        await context.read<AppState>().updateExpenseCategory(entry.id, value);
      }
    } else {
      await widget.onAdd(value);
    }
    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
  }

  Future<void> _confirmDeleteSingle(_Entry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Remove ${widget.entityLabel}'),
        content: Text('Remove "${entry.name}" from the list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: widget.baseColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.onDeleteMany([entry.id]);
    }
  }

  Future<void> _confirmDeleteMany() async {
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove $count ${widget.entityLabel}${count > 1 ? 's' : ''}?',
        ),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: widget.baseColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final ids = _selectedIds.toList();
      final removed = await widget.onDeleteMany(ids);
      setState(_selectedIds.clear);
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          '$removed ${widget.entityLabel.toLowerCase()}${removed == 1 ? '' : 's'} removed',
        );
      }
    }
  }
}

// ─── Shared list card ────────────────────────────────────────────────────
class _AdminCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color baseColor;
  final bool isSelectionMode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminCard({
    required this.name,
    required this.icon,
    required this.baseColor,
    required this.isSelectionMode,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? baseColor : Colors.grey.shade200,
          width: selected ? 1.5 : 1,
        ),
      ),
      color: selected ? baseColor.withValues(alpha: 0.05) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: isSelectionMode
                ? Checkbox(
                    value: selected,
                    activeColor: baseColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (_) => onTap(),
                  )
                : Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: baseColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: baseColor, size: 22),
                  ),
            title: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            trailing: isSelectionMode
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit_outlined, color: baseColor),
                        tooltip: 'Edit',
                        onPressed: onEdit,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey.shade50,
                          foregroundColor: baseColor,
                          minimumSize: const Size(40, 40),
                          padding: const EdgeInsets.all(8),
                          shape: const CircleBorder(),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.grey.shade600,
                        ),
                        tooltip: 'Remove',
                        onPressed: onDelete,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.grey.shade50,
                          minimumSize: const Size(40, 40),
                          padding: const EdgeInsets.all(8),
                          shape: const CircleBorder(),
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
