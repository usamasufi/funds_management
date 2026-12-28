import 'package:material_ui/material_ui.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/utils/utils.dart';

class ExpenseViewModel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController paidToController = TextEditingController();
  final TextEditingController detailController = TextEditingController();
  final TextEditingController otherCategoryController = TextEditingController();

  String? _category;
  bool _isLoading = false;

  String? get category => _category;
  bool get isLoading => _isLoading;

  static const String otherOption = 'Other';

  bool get isOtherSelected => _category == otherOption;

  String get effectiveCategory =>
      isOtherSelected ? otherCategoryController.text.trim() : (_category ?? '');

  void setCategory(String? categoryStr) {
    if (_category != categoryStr) {
      _category = categoryStr;
      notifyListeners();
    }
  }

  Future<void> submitExpense(BuildContext context, AppState appState) async {
    if (!formKey.currentState!.validate()) return;

    _isLoading = true;
    notifyListeners();

    try {
      await appState.addExpense(
        amount: double.parse(amountController.text),
        category: effectiveCategory,
        paidTo: paidToController.text.trim(),
        detail: detailController.text.trim().isEmpty
            ? null
            : detailController.text.trim(),
      );

      amountController.clear();
      paidToController.clear();
      detailController.clear();
      otherCategoryController.clear();

      _isLoading = false;
      _category = 'Utilities';
      notifyListeners();

      if (context.mounted) {
        AppUtils.showSnackBar(context, 'Expense Recorded Successfully ✓');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      if (context.mounted) {
        AppUtils.showSnackBar(context, 'Error: $e', isError: true);
      }
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    paidToController.dispose();
    detailController.dispose();
    otherCategoryController.dispose();
    super.dispose();
  }
}
