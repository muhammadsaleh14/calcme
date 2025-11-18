// A simple delegate that will be implemented by the keyboard's state.
abstract class CustomKeyboardStateDelegate {
  void showNumericView();
  void showAlphabeticalView();
}

class CustomKeyboardController {
  CustomKeyboardStateDelegate? _delegate;

  // Called by the keyboard's state to link itself to the controller.
  void attach(CustomKeyboardStateDelegate delegate) {
    _delegate = delegate;
  }

  // Called by the page to command the keyboard to show the numeric view.
  void showNumericView() {
    _delegate?.showNumericView();
  }

  // Called by the page to command the keyboard to show the alphabetical view.
  void showAlphabeticalView() {
    _delegate?.showAlphabeticalView();
  }
}
