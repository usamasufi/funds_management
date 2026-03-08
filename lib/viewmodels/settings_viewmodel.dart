import 'package:flutter/material.dart';

class SettingsViewModel extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _errorMessage;

  final TextEditingController passkeyController = TextEditingController();
  final String _correctPasskey = '123';

  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  void verifyPasskey() {
    if (passkeyController.text.trim() == _correctPasskey) {
      _isAuthenticated = true;
      _errorMessage = null;
      notifyListeners();
    } else {
      _errorMessage = 'Incorrect Passkey';
      notifyListeners();
    }
  }

  void logout() {
    _isAuthenticated = false;
    _errorMessage = null;
    passkeyController.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    passkeyController.dispose();
    super.dispose();
  }
}
