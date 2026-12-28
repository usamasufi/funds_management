import 'package:material_ui/material_ui.dart';
import 'package:funds_management/providers/app_state.dart';
import 'package:funds_management/utils/utils.dart';

class DonationViewModel extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController otherPurposeController = TextEditingController();

  String? _selectedPurpose;
  String _method = 'Cash';
  bool _isLoading = false;

  String? get selectedPurpose => _selectedPurpose;
  String get method => _method;
  bool get isLoading => _isLoading;

  static const String otherOption = 'Other';

  bool get isOtherSelected => _selectedPurpose == otherOption;

  String get effectivePurpose => isOtherSelected
      ? otherPurposeController.text.trim()
      : (_selectedPurpose ?? '');

  void setPurpose(String? purpose) {
    if (_selectedPurpose != purpose) {
      _selectedPurpose = purpose;
      notifyListeners();
    }
  }

  void setMethod(String method) {
    if (_method != method) {
      _method = method;
      notifyListeners();
    }
  }

  Future<void> submitDonation(BuildContext context, AppState appState) async {
    if (!formKey.currentState!.validate()) return;

    _isLoading = true;
    notifyListeners();

    try {
      await appState.addDonation(
        amount: double.parse(amountController.text),
        purpose: effectivePurpose,
        method: _method,
        name: nameController.text.trim().isEmpty
            ? null
            : nameController.text.trim(),
      );

      amountController.clear();
      nameController.clear();
      otherPurposeController.clear();

      _isLoading = false;
      _selectedPurpose = null;
      notifyListeners();

      if (context.mounted) {
        AppUtils.showSnackBar(context, 'Donation Recorded Successfully ✓');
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
    nameController.dispose();
    otherPurposeController.dispose();
    super.dispose();
  }
}
