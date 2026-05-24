import 'package:get/get.dart';

class NavigationController extends GetxController {
  final _currentIndex = 0.obs;
  int get currentIndex => _currentIndex.value;

  void changeTab(int index) {
    _currentIndex.value = index;
  }

  void goToLearn() => changeTab(1);
  void goToSettings() => changeTab(2);
}
