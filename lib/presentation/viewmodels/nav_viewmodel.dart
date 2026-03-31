import 'package:flutter/foundation.dart';

class NavViewModel extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void setIndex(int value) {
    final next = value.clamp(0, 3);
    if (next == _index) {
      return;
    }
    _index = next;
    notifyListeners();
  }
}
