import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthNotifier extends ChangeNotifier {
  bool _onboardingComplete = false;
  bool _authComplete = false;
  bool _onboardingFormComplete = false;
  bool _tooltipsComplete = false;

  bool get onboardingComplete => _onboardingComplete;
  bool get authComplete => _authComplete;
  bool get onboardingFormComplete => _onboardingFormComplete;
  bool get tooltipsComplete => _tooltipsComplete;

  void completeOnboarding() {
    _onboardingComplete = true;
    notifyListeners();
  }

  void completeAuth() {
    _authComplete = true;
    notifyListeners();
  }

  void completeOnboardingForm() {
    _onboardingFormComplete = true;
    notifyListeners();
  }

  void completeTooltips() {
    _tooltipsComplete = true;
    notifyListeners();
  }
}

final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>(
  (ref) => AuthNotifier(),
);
