import 'package:flutter/foundation.dart';

class HomePageProvider extends ChangeNotifier {
  bool _liveStreamEnabled = false;
  bool get liveStreamEnabled => _liveStreamEnabled;

  void toggleLiveStream() {
    _liveStreamEnabled = !_liveStreamEnabled;
    notifyListeners();
  }
}
