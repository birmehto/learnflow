import 'package:get/get.dart';

class NavigationController extends GetxController {
  final RxInt _index = 0.obs;

  int get currentIndex => _index.value;

  void changeTab(int index) {
    if (index == _index.value) return;
    _index.value = index;
  }
}
