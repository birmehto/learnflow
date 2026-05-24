import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageService extends GetxService {
  late GetStorage _storage;

  Future<StorageService> init() async {
    _storage = GetStorage();
    return this;
  }

  T? read<T>(String key) {
    return _storage.read<T>(key);
  }

  Future<void> write(String key, dynamic value) async {
    await _storage.write(key, value);
  }

  Future<void> remove(String key) async {
    await _storage.remove(key);
  }

  bool hasData(String key) {
    return _storage.hasData(key);
  }
}
